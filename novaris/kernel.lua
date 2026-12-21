-- Novaris lightweight Lua system core
local VERSION = "0.1.0-alpha"
_G.NOVARIS = {
  name = "Novaris",
  version = VERSION,
  platform = "CC:Tweaked",
  root = "/novaris"
}
term.setBackgroundColor(colors.black)
term.setTextColor(colors.white)
term.clear()
term.setCursorPos(1, 1)
print("Novaris CC " .. VERSION)
print("Lua-based computer environment")
print("")
local ok, err = pcall(function()
  dofile("/novaris/shell.lua")
end)
if not ok then
  term.setTextColor(colors.red)
  print("Novaris encountered an error:")
  print(tostring(err))
  term.setTextColor(colors.gray)
  print("Type reboot to restart the computer.")
end
