-- Novaris CC:Tweaked system core
local VERSION = "0.1.0-alpha"
_G.NOVARIS = { name="Novaris", version=VERSION, platform="CC:Tweaked", root="/novaris" }
local ui=dofile("/novaris/ui.lua")

-- Select the interface before loading the operating environment.
local bootMode=ui.chooseBoot()
if bootMode=="craftos" then
  ui.disableGraphics()
  term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
  term.clear(); term.setCursorPos(1,1)
  print("Returning to CraftOS...")
  return
end
local graphical=(bootMode=="graphical")
if graphical then ui.disableGraphics() end

term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
term.clear(); term.setCursorPos(1,1)
print("Novaris CC "..VERSION)
print("Preparing system...")
local ok,setup=pcall(dofile,"/novaris/firstboot.lua")
if not ok then
  term.setTextColor(colors.red); print("First-time setup failed: "..tostring(setup))
  term.setTextColor(colors.white); return
end
_G.NOVARIS.region=setup.region
if graphical and not ui.enableGraphics() then
  graphical=false
  print("CC: Graphics could not be enabled. Continuing in text mode.")
  sleep(2)
end

local accounts=dofile("/novaris/accounts.lua")
local sessions={}
local desktopDir="/novaris/desktops"
if fs.exists(desktopDir) and fs.isDir(desktopDir) then
  local files=fs.list(desktopDir); table.sort(files)
  for _,file in ipairs(files) do
    if file:match("%.lua$") then
      local loaded,session=pcall(dofile,fs.combine(desktopDir,file))
      if loaded and type(session)=="table" and type(session.run)=="function" and type(session.name)=="string" then
        sessions[#sessions+1]=session
      end
    end
  end
end
if #sessions==0 then
  ui.disableGraphics()
  term.setTextColor(colors.red); print("No desktop sessions are installed.")
  term.setTextColor(colors.white); return
end

while true do
  local loggedIn,account=pcall(ui.login,accounts)
  if not loggedIn then
    ui.disableGraphics()
    term.setTextColor(colors.red); print("Sign-in error: "..tostring(account))
    term.setTextColor(colors.white); print("Reboot to retry."); return
  end
  _G.NOVARIS.account=account
  local session=ui.chooseSession(sessions)
  local ran,result=pcall(session.run,account,ui)
  if not ran then
    ui.disableGraphics()
    term.setTextColor(colors.red); print("Desktop error: "..tostring(result))
    term.setTextColor(colors.white); print("Returning to sign-in...")
    sleep(2)
    if graphical then ui.enableGraphics() end
  end
end
