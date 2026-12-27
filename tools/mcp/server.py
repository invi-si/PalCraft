# SPDX-License-Identifier: GPL-3.0-or-later
"""PalCraft offline MCP. Python 3.10+, newline-delimited stdio."""
from pathlib import Path
import hashlib, json, sys, re, os
from collections import Counter

ROOT = Path(__file__).resolve().parents[2]
SPECS = {
    'palcraft_status': ('Summarize local install receipt, packs and missing assets.', {}),
    'palcraft_verify': ('Check installed PalCraft code and schema against receipt hashes. No personal files.', {}),
    'palcraft_search': ('Literal search of public Lua, schema and developer notes. Up to 20 lines.', {'term': 'literal substring'}),
    'palcraft_log': ('Count recent PalCraft and loader diagnostics. Does not return raw lines.', {}),
    'palcraft_catalog': ('List schema modules and count Lua files in this checkout.', {})
}

def checked(root, name):
    p=(root/name).resolve()
    if not p.is_relative_to(root):
        raise ValueError('Outside configured folder')
    return p

def installed():
    if not os.getenv('PALCRAFT_GAME'):
        raise ValueError('Set PALCRAFT_GAME to your Palworld directory')
    game=Path(os.environ['PALCRAFT_GAME']).resolve()
    for rel in ('Mods/NativeMods/UE4SS/Mods','Pal/Binaries/Win64/ue4ss/Mods','Pal/Binaries/Win64/Mods'):
        path=checked(game,rel+'/PalCraft/install-manifest.json')
        if path.is_file():
            return game,rel,json.loads(path.read_text(encoding='utf-8-sig'))
    raise ValueError('No PalCraft receipt found')

def files():
    for folder,ext in [('runtime/PalCraft','lua'),('schema','json'),('docs','md')]:
        for p in sorted((ROOT/folder).rglob('*.'+ext)):
            if p.resolve().is_relative_to(ROOT/folder) and p.is_file() and p.stat().st_size<4_000_000:
                yield p

def run(name,args):
    if name not in SPECS or set(args)!=set(SPECS[name][1]):
        raise ValueError('Unknown tool or invalid arguments')
    if name=='palcraft_catalog':
        return dict(modules=sorted(p.name for p in (ROOT/'schema').glob('PalCraft_*') if p.is_dir()),
                    lua=sum(p.suffix=='.lua' for p in files()))
    if name=='palcraft_search':
        q=args['term']
        if not isinstance(q,str) or not 2<=len(q.strip())<=100:
            raise ValueError('Use 2 to 100 characters')
        hits=[]
        for p in files():
            for i,line in enumerate(p.read_text(encoding='utf-8-sig',errors='replace').splitlines(),1):
                j=line.casefold().find(q.casefold())
                if j>=0:
                    hits.append(dict(file=p.relative_to(ROOT).as_posix(),line=i,text=line[max(0,j-60):j+150]))
                    if len(hits)>=20:return hits
        return hits
    if name=='palcraft_log':
        if not os.getenv('PALCRAFT_LOG'): raise ValueError('Set PALCRAFT_LOG to UE4SS.log')
        p=Path(os.environ['PALCRAFT_LOG']).resolve()
        if p.name.lower()!='ue4ss.log':raise ValueError('Expected UE4SS.log')
        counts=Counter()
        with p.open('rb') as f:
            f.seek(max(0,p.stat().st_size-2097152))
            for raw in f:
                s=raw.decode(errors='ignore').lower()
                if any(k in s for k in ['palcraft','palschema','minecraftblocks']):
                    counts['matching_lines']+=1
                    for k in ['error','warn','failed','missing','timeout']:
                        if k in s:counts[k]+=1
        return dict(counts)
    game,rel,m=installed()
    if name=='palcraft_status':
        return dict(version=m.get('installer_version'),minecraft=m.get('mc_version'),complete=m.get('complete'),
                    packs=m.get('packs'),missing=len(m.get('missing_assets',[])),files=len(m['files']))
    bad=[]; total=0
    for row in m['files']:
        f=row['path'].replace('\\','/')
        if not f.startswith(rel+'/'):continue
        part=f[len(rel)+1:]
        if not re.fullmatch(r'PalCraft/(?:Scripts/)?[\w.-]+\.lua|PalSchema/mods/PalCraft_[\w-]+/(?:[\w-]+/)*[\w.-]+\.json',part):continue
        p=checked(game,f);total+=1
        if not p.is_file() or p.stat().st_size>32_000_000 or hashlib.sha256(p.read_bytes()).hexdigest()!=row['sha256'].lower():
            bad.append(part)
    return dict(checked=total,mismatch_count=len(bad),examples=bad[:20],verified=total>0 and not bad)

def dispatch(method,p):
    if method=='initialize':
        versions=['2025-11-25','2025-06-18','2025-03-26','2024-11-05']
        v=p.get('protocolVersion')
        return dict(protocolVersion=v if v in versions else versions[1],capabilities={'tools':{}},
                    serverInfo=dict(name='palcraft-local',version='1.0.0'))
    if method=='ping':return {}
    if method=='tools/list':
        return dict(tools=[dict(name=k,description=d,inputSchema=dict(type='object',
            properties={a:dict(type='string',description=b) for a,b in args.items()},required=list(args),additionalProperties=False),
            annotations=dict(readOnlyHint=True)) for k,(d,args) in SPECS.items()])
    if method!='tools/call':raise KeyError
    try: value=run(p['name'],p.get('arguments',{})); failed=False
    except Exception as e:
        value=str(e) if type(e)==ValueError else 'Check input and local configuration'
        failed=True
    return dict(content=[dict(type='text',text=json.dumps(value,ensure_ascii=False))],isError=failed)

if __name__=='__main__':
    for line in sys.stdin.buffer:
        out=dict(jsonrpc='2.0',id=None)
        try:
            msg=json.loads(line)
            if 'id' not in msg:continue
            out['id']=msg['id']
            out['result']=dispatch(msg['method'],msg.get('params',{}))
        except KeyError:out['error']=dict(code=-32601,message='Unknown method')
        except Exception:out['error']=dict(code=-32600,message='Invalid request')
        print(json.dumps(out),flush=True)

