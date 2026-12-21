-- Novaris CC:Tweaked Edition installer
-- Run: wget run https://raw.githubusercontent.com/CubeHub-studio/Novaris-common/cctweaked-edition/install.lua
local BASE = "https://raw.githubusercontent.com/CubeHub-studio/Novaris-common/cctweaked-edition/"
local ROOT = "/novaris"
local files = {
  "startup.lua",
  "novaris/kernel.lua",
  "novaris/firstboot.lua",
  "novaris/accounts.lua",
  "novaris/ui.lua",
  "novaris/desktops/builtin.lua",
  "novaris/desktops/example.lua",
  "novaris/shell.lua",
  "novaris/commands.lua",
  "novaris/os-release"
}
local function say(s) print("[Novaris Installer] " .. s) end
if not http or not http.get then
  printError("HTTP API unavailable. Enable HTTP in the CC:Tweaked server config.")
  return
end
say("Novaris CC:Tweaked Edition")
say("Checking network connection...")
local staged = {}
for i, path in ipairs(files) do
  write(("Downloading %s (%d/%d)... "):format(path, i, #files))
  local response, err = http.get(BASE .. path, nil, false)
  if not response then
    printError("FAILED")
    printError(tostring(err or "HTTP request failed"))
    printError("No installed files were changed.")
    return
  end
  local body = response.readAll()
  local code = response.getResponseCode and response.getResponseCode() or 200
  response.close()
  if code < 200 or code >= 300 or not body or #body == 0 then
    printError("FAILED: invalid response for " .. path)
    return
  end
  staged[path] = body
  print("OK")
end
say("Preparing installation...")
if fs.exists(ROOT) then fs.delete(ROOT) end
fs.makeDir(ROOT)
fs.makeDir(ROOT .. "/.install")
for path, body in pairs(staged) do
  local target = ROOT .. "/.install/" .. path
  local dir = fs.getDir(target)
  if dir ~= "" then fs.makeDir(dir) end
  local h = fs.open(target, "w")
  if not h then printError("Cannot write " .. target); return end
  h.write(body)
  h.close()
end
for path in pairs(staged) do
  local source = ROOT .. "/.install/" .. path
  local target = "/" .. path
  local dir = fs.getDir(target)
  if dir ~= "" then fs.makeDir(dir) end
  if path == "startup.lua" and fs.exists(target) then
    if fs.exists("/startup.lua.novaris-backup") then fs.delete("/startup.lua.novaris-backup") end
    fs.move(target, "/startup.lua.novaris-backup")
  end
  if fs.exists(target) then fs.delete(target) end
  fs.move(source, target)
end
fs.delete(ROOT .. "/.install")
say("Installation complete.")
say("Rebooting into Novaris...")
sleep(2)
os.reboot()
