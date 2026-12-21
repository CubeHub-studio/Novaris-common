-- Novaris Unix-inspired command set for CC:Tweaked
local C = {}
local function path(p, cwd, norm) return norm(p or cwd) end
C.ls = function(a, cwd, norm)
  local p = path(a[1], cwd, norm)
  if not fs.exists(p) then print("ls: cannot access '" .. p .. "'"); return end
  if not fs.isDir(p) then print(fs.getName(p)); return end
  local list = fs.list(p); table.sort(list)
  for _, name in ipairs(list) do
    local full = fs.combine(p, name)
    if fs.isDir(full) then term.setTextColor(colors.cyan) else term.setTextColor(colors.white) end
    print(name .. (fs.isDir(full) and "/" or ""))
  end
  term.setTextColor(colors.white)
end
C.cat = function(a, cwd, norm)
  if not a[1] then print("Usage: cat FILE"); return end
  local p = norm(a[1]); if not fs.exists(p) or fs.isDir(p) then print("cat: cannot read " .. p); return end
  local h = fs.open(p, "r"); print(h.readAll()); h.close()
end
C.mkdir = function(a, cwd, norm)
  if not a[1] then print("Usage: mkdir DIRECTORY"); return end
  local p = norm(a[1]); if fs.exists(p) then print("mkdir: already exists: " .. p) else fs.makeDir(p) end
end
C.touch = function(a, cwd, norm)
  if not a[1] then print("Usage: touch FILE"); return end
  local p = norm(a[1]); if not fs.exists(p) then local h = fs.open(p, "w"); h.close() end
end
C.rm = function(a, cwd, norm)
  if not a[1] then print("Usage: rm PATH"); return end
  local p = norm(a[1]); if p == "/" or p == "/startup.lua" or p == "/novaris" then print("rm: refusing protected path"); return end
  if not fs.exists(p) then print("rm: no such file: " .. p); return end
  fs.delete(p)
end
C.cp = function(a, cwd, norm)
  if not a[2] then print("Usage: cp SOURCE DEST"); return end
  local src, dst = norm(a[1]), norm(a[2])
  if not fs.exists(src) or fs.isDir(src) then print("cp: source must be a file"); return end
  if fs.exists(dst) and fs.isDir(dst) then dst = fs.combine(dst, fs.getName(src)) end
  local input, output = fs.open(src, "r"), fs.open(dst, "w")
  if not input or not output then print("cp: unable to open file"); if input then input.close() end; if output then output.close() end; return end
  output.write(input.readAll()); input.close(); output.close()
end
C.mv = function(a, cwd, norm)
  if not a[2] then print("Usage: mv SOURCE DEST"); return end
  local src, dst = norm(a[1]), norm(a[2])
  if not fs.exists(src) then print("mv: source not found"); return end
  if fs.exists(dst) and fs.isDir(dst) then dst = fs.combine(dst, fs.getName(src)) end
  fs.move(src, dst)
end
C.echo = function(a) print(table.concat(a, " ")) end
C.whoami = function() print((_G.NOVARIS.account and _G.NOVARIS.account.username) or "admin") end
C.id = function() local a = _G.NOVARIS.account or {}; print("uid=0(" .. (a.username or "admin") .. ") gid=0(Admin) groups=0(Admin)") end
C.uname = function(a)
  if a[1] == "-a" then print("Novaris novaris 0.1.0-alpha CC:Tweaked Lua") else print("Novaris") end
end
C.hostname = function() print("novaris") end
C.date = function() print(os.date("%c")) end
C.free = function()
  print("Computer ID: " .. tostring(os.getComputerID()))
  print("Computer label: " .. tostring(os.getComputerLabel() or "novaris"))
  print("Free memory: " .. tostring(math.floor(collectgarbage("count") * 1024)) .. " bytes (Lua heap estimate)")
end
C.df = function()
  print("Filesystem   Capacity   Free")
  print("CC:Tweaked   " .. tostring(fs.getCapacity("/") or "unknown") .. "   " .. tostring(fs.getFreeSpace("/") or "unlimited"))
end
C.rmdir = function(a, cwd, norm)
  if not a[1] then print("Usage: rmdir DIRECTORY"); return end
  local p = norm(a[1])
  if not fs.isDir(p) then print("rmdir: not a directory"); return end
  if #fs.list(p) > 0 then print("rmdir: directory not empty"); return end
  fs.delete(p)
end
C.reboot = function() os.reboot() end
C.shutdown = function() os.shutdown() end
C.label = function(a)
  if not a[1] then print(os.getComputerLabel() or "novaris") else os.setComputerLabel(table.concat(a, " ")) end
end
C.man = function(a)
  if not a[1] then print("Usage: man COMMAND"); return end
  local descriptions = {
    ls="List files and directories", cd="Change directory", pwd="Print working directory",
    cat="Display a text file", mkdir="Create a directory", touch="Create an empty file",
    rm="Delete a file or directory", cp="Copy a file", mv="Move or rename a path",
    echo="Print text", uname="Show Novaris system information", free="Show computer information",
    df="Show filesystem capacity", reboot="Restart the computer", shutdown="Shut down the computer",
    whoami="Display the current account", id="Display account identity"
  }
  print(descriptions[a[1]] or "No manual entry for " .. a[1])
end
return C
