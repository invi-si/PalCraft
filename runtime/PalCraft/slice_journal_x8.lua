-- SPDX-License-Identifier: GPL-3.0-or-later
-- Copyright Invi
return function(J,path,scope)
 local M={}
 function M.load()
  local state=scope:readRecord(J,path)
  if not state then return nil end
  local base=debug.getinfo(1,'S').source:sub(2):gsub('slice_journal_x8.lua$','')
  return dofile(base..'npc_legacy.lua').journal(state)
 end
 function M.save(state)
  return scope:writeRecord(J,path,state)
 end
 return M
end
