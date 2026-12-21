-- Novaris lightweight Lua system core
local VERSION = "0.1.0-alpha"
_G.NOVARIS = { name="Novaris", version=VERSION, platform="CC:Tweaked", root="/novaris" }
term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
term.clear(); term.setCursorPos(1,1)
print("Novaris CC "..VERSION)
print("Lua-based computer environment")
print("")
local ok,setup=pcall(dofile,"/novaris/firstboot.lua")
if not ok then
  term.setTextColor(colors.red); print("First-time setup failed: "..tostring(setup))
  term.setTextColor(colors.white); return
end
_G.NOVARIS.region=setup.region
local accounts=dofile("/novaris/accounts.lua")
while true do
  local loggedIn,account=pcall(accounts.login)
  if not loggedIn then
    term.setTextColor(colors.red); print("Sign-in error: "..tostring(account))
    term.setTextColor(colors.white); print("Reboot to retry."); return
  end
  _G.NOVARIS.account=account
  local ran,err=pcall(function() dofile("/novaris/shell.lua") end)
  if not ran then
    term.setTextColor(colors.red); print("Novaris encountered an error: "..tostring(err))
    term.setTextColor(colors.white); print("Returning to sign-in...")
    sleep(2)
  end
end
