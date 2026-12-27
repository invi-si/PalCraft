# SPDX-License-Identifier: GPL-3.0-or-later
import server
assert len(server.dispatch('tools/list',{})['tools'])==5
assert server.run('palcraft_search',{'term':'Wither'})
assert 'PalCraft_Wither' in server.run('palcraft_catalog',{})['modules']
assert server.dispatch('tools/call',{'name':'palcraft_log','arguments':{'path':'example'}})['isError']
assert server.dispatch('tools/call',{'name':'unknown'})['isError']
print('MCP checks passed')
