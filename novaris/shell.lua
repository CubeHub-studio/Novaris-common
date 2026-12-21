-- Novaris command interpreter
local commands=dofile("/novaris/commands.lua")
local accounts=dofile("/novaris/accounts.lua")
local cwd="/"
local running=true
local account=(_G.NOVARIS and _G.NOVARIS.account) or {username="admin",type="Admin"}
local function normalize(path)
  if not path or path=="" then return cwd end
  if path:sub(1,1)~="/" then path=cwd.."/"..path end
  local parts={}
  for part in path:gmatch("[^/]+") do
    if part==".." then if #parts>0 then table.remove(parts) end
    elseif part~="." then parts[#parts+1]=part end
  end
  return "/"..table.concat(parts,"/")
end
local function tokenize(line)
  local out,current,quote={},"",nil
  for i=1,#line do
    local c=line:sub(i,i)
    if quote then if c==quote then quote=nil else current=current..c end
    elseif c=="'" or c=='"' then quote=c
    elseif c:match("%s") then if #current>0 then out[#out+1]=current; current="" end
    else current=current..c end
  end
  if #current>0 then out[#out+1]=current end
  return out
end
local function prompt()
  term.setTextColor(colors.lime); write(account.username)
  term.setTextColor(colors.white); write("@")
  term.setTextColor(colors.yellow); write(account.type)
  term.setTextColor(colors.white); write("-$ ")
end
while running do
  prompt()
  local args=tokenize(read() or "")
  local name=table.remove(args,1)
  if name then
    if name=="exit" or name=="logout" then
      running=false
    elseif name=="clear" then term.clear(); term.setCursorPos(1,1)
    elseif name=="cd" then
      local dest=normalize(args[1] or "/")
      if fs.isDir(dest) then cwd=dest else print("cd: no such directory: "..dest) end
    elseif name=="pwd" then print(cwd)
    elseif name=="help" then
      print("Novaris commands:")
      local names={}; for k in pairs(commands) do if k~="adminOnly" and k~="_sudo" then names[#names+1]=k end end
      table.sort(names); print(table.concat(names,"  "))
      print("Built-ins: cd, clear, exit, help, pwd")
    elseif commands[name] then
      if commands.adminOnly[name] and not commands._sudo then
        print(name..": permission denied. Run it with sudo.")
      else
        local ok,err=pcall(commands[name],args,cwd,normalize)
        if not ok then print(name..": "..tostring(err)) end
      end
    else print(name..": command not found") end
  end
end
