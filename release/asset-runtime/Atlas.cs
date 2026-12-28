// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright Invi
using System;
using System.IO;
using System.Web.Script.Serialization;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Linq;

public static class PalCraftAtlas339 {
    const string catalog = "pakchunk29985-palcraft-catalog-atlas_P.pak";
    const string native = "pakchunk29988-palcraft-native-atlas_P.pak";
    const string codecHash = "f907799fffb4334baaac9fdf9afc15b3c783f4cb8dfb30c2e3a5c842f4bc8d88";
    static readonly JavaScriptSerializer js = new JavaScriptSerializer {MaxJsonLength = 4000000};
    static void Check(bool b,string reason) { if(!b) throw new InvalidDataException(reason); }
    static string Hash(byte[] b) { using(var h=SHA256.Create()) return BitConverter.ToString(h.ComputeHash(b)).Replace("-","").ToLowerInvariant(); }
    static string Under(string root,string rel) {
        string prefix=Path.GetFullPath(root).TrimEnd('\\')+"\\";
        string resolved=Path.GetFullPath(Path.Combine(prefix,rel));
        Check(resolved.StartsWith(prefix,StringComparison.OrdinalIgnoreCase)&&!rel.Contains(":"),"Invalid source path");
        return resolved;
    }
    static byte[] Read(FileStream fp,long offset,int n) {
        Check(offset>=0 && n>0 && n<=8388608 && offset<=fp.Length-n,"Invalid asset range");
        byte[] b=new byte[n];fp.Position=offset;
        for(int at=0;at<n;){int s=fp.Read(b,at,n-at);if(s==0)throw new EndOfStreamException();at+=s;}
        return b;
    }
    static void WritePak(string lib,string output,bool mc,byte[] sheet) {
        int at=mc?22065:22052;
        byte[] frame=File.ReadAllBytes(Under(lib,mc?"catalog.frame":"native.frame"));
        Check(frame.Length==(mc?22692:22674) && sheet.Length==(mc?67108864:33554432),"Atlas dimensions");
        Check(BitConverter.ToInt64(frame,at-181)==sheet.Length+164 && BitConverter.ToInt32(frame,at-16)==sheet.Length,"Texture layout");
        // The uncompressed UE5.1 v11 export has one SHA1 in its local header.
        using(var h=SHA1.Create()) {
            h.TransformBlock(frame,at-136,136,frame,at-136);
            h.TransformBlock(sheet,0,sheet.Length,sheet,0);
            h.TransformFinalBlock(frame,at,28);
            Buffer.BlockCopy(h.Hash,0,frame,at-161,20);
        }
        string path=Under(output,mc?catalog:native);
        string tmp=path+"."+Guid.NewGuid().ToString("N")+".palcraft-tmp";
        using(var f=new FileStream(tmp,FileMode.CreateNew,FileAccess.Write,FileShare.None)) {
            f.Write(frame,0,at);f.Write(sheet,0,sheet.Length);f.Write(frame,at,frame.Length-at);f.Flush(true);
        }
        File.Move(tmp,path);
    }
    public static int Catalog(string lib,string output,string assets) {
        var files=js.Deserialize<string[]>(File.ReadAllText(Under(lib,"catalog.json")));
        Check(files.Length==830,"Catalog mapping");
        byte[] sheet=new byte[4096*4096*4];
        for(int i=0;i<files.Length;i++) {
            string path=files[i].StartsWith("@")?Under(lib,files[i].Substring(1)):Under(assets,files[i]);
            using(var bmp=new Bitmap(path)) {
                int w=bmp.Width,h=bmp.Height;
                Check(w>0&&h>0&&w<=2048&&h<=2048,"Icon dimensions");
                var data=bmp.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb);
                try {
                    int[] row=new int[w];
                    for(int y=0;y<128;y++){
                        int sy=(2*y+1)*h/256;
                        Marshal.Copy(IntPtr.Add(data.Scan0,sy*data.Stride),row,0,w);
                        int dst=((i/32*128+y)*4096+i%32*128)*4;
                        for(int x=0;x<128;x++){
                            int c=row[(2*x+1)*w/256];
                            sheet[dst++]=(byte)c;sheet[dst++]=(byte)(c>>8);sheet[dst++]=(byte)(c>>16);sheet[dst++]=(byte)(c>>24);
                        }
                    }
                } finally {bmp.UnlockBits(data);}
            }
        }
        WritePak(lib,output,true,sheet);return files.Length;
    }

    [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]
    static extern IntPtr LoadLibraryEx(string file,IntPtr reserved,uint flags);
    [DllImport("kernel32.dll",CharSet=CharSet.Ansi,ExactSpelling=true)]
    static extern IntPtr GetProcAddress(IntPtr module,string name);
    [DllImport("kernel32.dll")] static extern bool FreeLibrary(IntPtr module);
    [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
    delegate int Decode([In]byte[] src,int n,[Out]byte[] dest,int size);
    static byte[] Expand(byte[] raw,Decode decode) {
        long total=BitConverter.ToInt64(raw,16);
        int method=BitConverter.ToInt32(raw,24);
        Check(total>0 && total<=8388608 && (method==0||method==1),"Archive method");
        if(method==0)return raw.Skip(53).ToArray();
        int blocks=BitConverter.ToInt32(raw,48);
        Check(blocks>0 && blocks<=256 && 57+16*blocks<raw.Length && (raw[52+16*blocks]&1)==0,"Unsupported record");
        int step=BitConverter.ToInt32(raw,53+16*blocks);
        Check(step>0 && step<=8388608 && (total+step-1)/step==blocks,"Block count");
        byte[] result=new byte[total];
        int done=0;
        for(int j=0;j<blocks;j++){
            long a=BitConverter.ToInt64(raw,52+16*j),b=BitConverter.ToInt64(raw,60+16*j);
            Check(a>=57+16*blocks && a<b && b<=raw.Length,"Block bounds");
            int len=(int)Math.Min(step,total-done);
            byte[] src=new byte[b-a+64],dest=new byte[len+128];
            Buffer.BlockCopy(raw,(int)a,src,0,(int)(b-a));
            Check(decode(src,(int)(b-a),dest,len)==len,"Decode length");
            Buffer.BlockCopy(dest,0,result,done,len);done+=len;
        }
        return result;
    }
    static int C5(int v){return ((v&31)*255+15)/31;}
    static void Paint(byte[] sheet,int i,byte[] b,string format,int w,int offset,int size) {
        Check((w==128||w==256||w==512)&&offset>=0&&size>0&&offset<=b.Length-size,"Image range");
        bool rgba=format=="PF_B8G8R8A8",bc3=format=="PF_DXT5";
        Check((rgba||bc3||format=="PF_DXT1")&&size==(rgba?w*w*4:bc3?w*w:w*w/2),"Pixel format");
        int k=w/64;
        int[] pixels=new int[64*64*4],c=new int[16],alpha=new int[8];
        int p=offset;
        for(int by=0;by<w;by+=4)for(int bx=0;bx<w;bx+=4){
            ulong bits=0;uint ci=0;
            if(!rgba) {
                if(bc3){
                    bits=BitConverter.ToUInt64(b,p)>>16;alpha[0]=b[p];alpha[1]=b[p+1];p+=8;
                    int m=alpha[0]>alpha[1]?7:5;
                    for(int j=1;j<m;j++)alpha[j+1]=((m-j)*alpha[0]+j*alpha[1])/m;
                    if(m==5){alpha[6]=0;alpha[7]=255;}
                }
                bool four=bc3||BitConverter.ToUInt16(b,p)>BitConverter.ToUInt16(b,p+2);
                for(int j=0;j<8;j+=4){
                    int v=BitConverter.ToUInt16(b,p);p+=2;c[j]=C5(v);c[j+1]=(((v>>5)&63)*255+31)/63;c[j+2]=C5(v>>11);c[j+3]=255;
                }
                for(int j=0;j<4;j++){
                    c[j+8]=four?(2*c[j]+c[j+4])/3:(c[j]+c[j+4])/2;
                    c[j+12]=four?(c[j]+2*c[j+4])/3:0;
                }
                ci=BitConverter.ToUInt32(b,p);p+=4;
            }
            for(int q=0;q<16;q++){
                int x=bx+q%4,y=by+q/4,t=(y/k*64+x/k)*4;
                int j=rgba?offset+(y*w+x)*4:4*(int)(ci&3);
                int a=rgba?b[j+3]:bc3?alpha[(int)(bits&7)]:c[j+3];
                for(int l=0;l<3;l++)pixels[t+l]+=a*(rgba?b[j+l]:c[j+l]);
                pixels[t+3]+=a;bits>>=3;ci>>=2;
            }
        }
        for(int y=0;y<64;y++)for(int x=0;x<64;x++){
            int d=((i/32*64+y)*2048+i%32*64+x)*4,t=(y*64+x)*4,a=pixels[t+3];
            if(a==0)continue;
            for(int j=0;j<3;j++)sheet[d+j]=(byte)((pixels[t+j]+a/2)/a);
            sheet[d+3]=(byte)((a+k*k/2)/(k*k));
        }
    }
    public static string Native(string lib,string output,string pak) {
        string codec=Under(lib,"PalCraftDecode.dll");
        if(!File.Exists(pak))return "no-game-archive";
        byte[] spec=File.ReadAllBytes(Under(lib,"native.json"));
        Check(Hash(spec)=="1ecf482e51382ede5a9ef9f62990acff32bc3cc71a5ce6ac845168e8ce722a0d","Native index changed");
        var data=js.Deserialize<Dictionary<string,object>>(System.Text.Encoding.UTF8.GetString(spec));
        object[] rows=((System.Collections.IEnumerable)data["entries"]).Cast<object>().ToArray();
        Check(rows.Length==1825,"Native atlas mapping");
        using(var f=new FileStream(pak,FileMode.Open,FileAccess.Read,FileShare.Read)){
            if(f.Length!=Convert.ToInt64(data["size"])||Hash(Read(f,f.Length-205,205))!=(string)data["footer"])return "other-game-build";
            Check(IntPtr.Size==8 && File.Exists(codec),"Use the 64-bit PalCraft installer with its bundled decoder");
            using(var guard=new FileStream(codec,FileMode.Open,FileAccess.Read,FileShare.Read)){
                Check(guard.Length<=8388608 && Hash(Read(guard,0,(int)guard.Length))==codecHash,"Unexpected decoder hash");
                var mod=LoadLibraryEx(Path.GetFullPath(codec),IntPtr.Zero,0x800);
                Check(mod!=IntPtr.Zero,"Local decoder unavailable");
                try {
                    var decode=(Decode)Marshal.GetDelegateForFunctionPointer(GetProcAddress(mod,"PalCraftDecode"),typeof(Decode));
                    byte[] sheet=new byte[2048*4096*4];
                    for(int i=0;i<rows.Length;i++) {
                        object[] r=((System.Collections.IEnumerable)rows[i]).Cast<object>().ToArray();
                        byte[] raw=Read(f,Convert.ToInt64(r[0]),(int)r[1]);
                        Check(Hash(raw)==(string)r[2],"Game texture mismatch "+i);
                        Check((int)r[4]==(int)r[5],"Non-square icon");
                        Paint(sheet,i,Expand(raw,decode),(string)r[3],(int)r[4],(int)r[6],(int)r[7]);
                    }
                    WritePak(lib,output,false,sheet);return "1825";
                }finally{FreeLibrary(mod);}
            }
        }
    }
}
