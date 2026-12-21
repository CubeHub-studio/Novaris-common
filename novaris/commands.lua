-- Novaris Unix-inspired commands for CC:Tweaked
local C={adminOnly={useradd=true,userdel=true},_sudo=false}
local function path(p,cwd,norm) return norm(p or cwd) end
local function newPassword()
  local password
  while true do
    write("New password (hidden): "); password=read("*"); print("")
    write("Confirm password: "); local confirm=read("*"); print("")
    if password=="" then print("Password cannot be empty.")
    elseif password~=confirm then print("Passwords do not match.")
    else return password end
  end
end
C.ls=function(a,cwd,norm)
  local p=path(a[1],cwd,norm)
  if not fs.exists(p) then print("ls: cannot access '"..p.."'"); return end
  if not fs.isDir(p) then print(fs.getName(p)); return end
  local list=fs.list(p); table.sort(list)
  for _,name in ipairs(list) do local full=fs.combine(p,name)
    if fs.isDir(full) then term.setTextColor(colors.cyan) else term.setTextColor(colors.white) end
    print(name..(fs.isDir(full) and "/" or ""))
  end
  term.setTextColor(colors.white)
end
C.cat=function(a,cwd,norm)
  if not a[1] then print("Usage: cat FILE"); return end
  local p=norm(a[1]); if not fs.exists(p) or fs.isDir(p) then print("cat: cannot read "..p); return end
  local h=fs.open(p,"r"); print(h.readAll()); h.close()
end
C.mkdir=function(a,cwd,norm)
  if not a[1] then print("Usage: mkdir DIRECTORY"); return end
  local p=norm(a[1]); if fs.exists(p) then print("mkdir: already exists: "..p) else fs.makeDir(p) end
end
C.touch=function(a,cwd,norm)
  if not a[1] then print("Usage: touch FILE"); return end
  local p=norm(a[1]); if not fs.exists(p) then local h=fs.open(p,"w"); h.close() end
end
C.rm=function(a,cwd,norm)
  if not a[1] then print("Usage: rm PATH"); return end
  local p=norm(a[1]); if p=="/" or p=="/startup.lua" or p=="/novaris" then print("rm: refusing protected path"); return end
  if not fs.exists(p) then print("rm: no such file: "..p); return end
  fs.delete(p)
end
C.cp=function(a,cwd,norm)
  if not a[2] then print("Usage: cp SOURCE DEST"); return end
  local src,dst=norm(a[1]),norm(a[2])
  if not fs.exists(src) or fs.isDir(src) then print("cp: source must be a file"); return end
  if fs.exists(dst) and fs.isDir(dst) then dst=fs.combine(dst,fs.getName(src)) end
  local input,output=fs.open(src,"r"),fs.open(dst,"w")
  if not input or not output then print("cp: unable to open file"); if input then input.close() end; if output then output.close() end; return end
  output.write(input.readAll()); input.close(); output.close()
end
C.mv=function(a,cwd,norm)
  if not a[2] then print("Usage: mv SOURCE DEST"); return end
  local src,dst=norm(a[1]),norm(a[2]); if not fs.exists(src) then print("mv: source not found"); return end
  if fs.exists(dst) and fs.isDir(dst) then dst=fs.combine(dst,fs.getName(src)) end
  fs.move(src,dst)
end
C.echo=function(a) print(table.concat(a," ")) end
C.whoami=function() print(_G.NOVARIS.account.username) end
C.id=function() local a=_G.NOVARIS.account; print("uid="..(a.type=="Admin" and "0" or "1000").."("..a.username..") gid="..(a.type=="Admin" and "0(Admin)" or "1000(User)")) end
C.uname=function(a) if a[1]=="-a" then print("Novaris novaris 0.1.0-alpha CC:Tweaked Lua") else print("Novaris") end end
C.hostname=function() print("novaris") end
C.date=function() print(os.date("%c")) end
C.free=function()
  print("Computer ID: "..tostring(os.getComputerID()))
  print("Computer label: "..tostring(os.getComputerLabel() or "novaris"))
  print("Free memory: "..tostring(math.floor(collectgarbage("count")*1024)).." bytes (Lua heap estimate)")
end
C.df=function() print("Filesystem   Capacity   Free"); print("CC:Tweaked   "..tostring(fs.getCapacity("/") or "unknown").."   "..tostring(fs.getFreeSpace("/") or "unlimited")) end
C.rmdir=function(a,cwd,norm)
  if not a[1] then print("Usage: rmdir DIRECTORY"); return end
  local p=norm(a[1]); if not fs.isDir(p) then print("rmdir: not a directory"); return end
  if #fs.list(p)>0 then print("rmdir: directory not empty"); return end
  fs.delete(p)
end
C.reboot=function() os.reboot() end
C.shutdown=function() os.shutdown() end
C.label=function(a) if not a[1] then print(os.getComputerLabel() or "novaris") else os.setComputerLabel(table.concat(a," ")) end end
C.users=function()
  for _,u in ipairs(dofile("/novaris/accounts.lua").list()) do
    print(u.username.." ("..(u.type=="Admin" and "SU/Admin" or "User")..")")
  end
end
C.sudo=function(a,cwd,norm)
  if #a==0 then print("Usage: sudo COMMAND [ARGUMENTS...]"); return end
  local current=_G.NOVARIS.account
  if current.type~="Admin" then print("sudo: this account is not permitted to elevate privileges"); return end
  write("[sudo] password for "..current.username..": ")
  local password=read("*"); print("")
  if not dofile("/novaris/accounts.lua").verify(current.username,password) then
    print("sudo: authentication failed"); return
  end
  local command=table.remove(a,1)
  if command=="sudo" then print("sudo: nested sudo is not supported"); return end
  if not C[command] then print("sudo: "..tostring(command)..": command not found"); return end
  local previous=C._sudo
  C._sudo=true
  local ok,err=pcall(C[command],a,cwd,norm)
  C._sudo=previous
  if not ok then print("sudo: "..tostring(err)) end
end
C.nova=function(a)
  local sub=a[1]
  if sub=="help" or not sub then
    print("Nova system commands:")
    print("  nova version       Show Novaris version")
    print("  sudo nova systemupdate  Update Novaris")
  elseif sub=="version" then
    print("Novaris "..tostring(_G.NOVARIS.version).." ("..tostring(_G.NOVARIS.platform)..")")
  elseif sub=="systemupdate" then
    if not C._sudo then print("nova: systemupdate requires sudo"); return end
    print("Checking for Novaris updates...")
    print("Launching the official Novaris installer...")
    if not http or not http.get then
      print("nova: HTTP API unavailable. Enable HTTP in the CC:Tweaked server config.")
      return
    end
    local url="https://raw.githubusercontent.com/CubeHub-studio/Novaris-common/cctweaked-edition/install.lua"
    local response,requestError=http.get(url)
    if not response then
      print("nova: unable to download installer: "..tostring(requestError))
      return
    end
    local body=response.readAll()
    local code=response.getResponseCode and response.getResponseCode() or 200
    response.close()
    if code<200 or code>=300 or not body or #body==0 then
      print("nova: installer download failed (HTTP "..tostring(code)..")")
      return
    end
    local installerPath="/novaris-update.lua"
    local handle=fs.open(installerPath,"w")
    if not handle then print("nova: cannot save installer"); return end
    handle.write(body)
    handle.close()
    print("Installer downloaded. Starting update...")
    local ran,err=pcall(dofile,installerPath)
    if not ran then print("nova: installer error: "..tostring(err)) end
  else
    print("nova: unknown system command: "..tostring(sub))
    print("Use 'nova help' for available commands.")
  end
end
C.useradd=function(a)
  if not a[1] then print("Usage: useradd USERNAME [User|Admin]"); return end
  local kind=a[2] or "User"
  if kind:lower()=="admin" then kind="Admin" elseif kind:lower()=="user" then kind="User" else print("useradd: type must be User or Admin"); return end
  write("Create password for "..a[1]..": "); local password=newPassword()
  local ok,err=dofile("/novaris/accounts.lua").create(a[1],kind,password); password=nil
  if ok then print("Account created: "..a[1].." ("..kind..")") else print("useradd: "..tostring(err)) end
end
C.userdel=function(a)
  if not a[1] then print("Usage: userdel USERNAME"); return end
  if a[1]==_G.NOVARIS.account.username then print("userdel: cannot delete the currently signed-in account"); return end
  local ok,err=dofile("/novaris/accounts.lua").remove(a[1])
  if ok then print("Account deleted: "..a[1]) else print("userdel: "..tostring(err)) end
end
C.passwd=function(a)
  local current=_G.NOVARIS.account
  local target=a[1] or current.username
  if target~=current.username and (current.type~="Admin" or not C._sudo) then print("passwd: changing another account password requires sudo"); return end
  if not dofile("/novaris/accounts.lua").get(target) then print("passwd: account not found"); return end
  local password=newPassword()
  local ok,err=dofile("/novaris/accounts.lua").setPassword(target,password); password=nil
  if ok then print("Password updated for "..target) else print("passwd: "..tostring(err)) end
end
C.man=function(a)
  if not a[1] then print("Usage: man COMMAND"); return end
  local descriptions={ls="List files and directories",cd="Change directory",pwd="Print working directory",cat="Display a text file",mkdir="Create a directory",touch="Create an empty file",rm="Delete a path",cp="Copy a file",mv="Move or rename a path",echo="Print text",uname="Show system information",free="Show computer information",df="Show filesystem capacity",reboot="Restart the computer",shutdown="Shut down the computer",whoami="Display the current account",id="Display account identity",users="List accounts",sudo="Run a command with Admin privileges",nova="Novaris system management",useradd="Create an account (requires sudo)",userdel="Delete an account (requires sudo)",passwd="Change an account password"}
  print(descriptions[a[1]] or "No manual entry for "..a[1])
end
return C
