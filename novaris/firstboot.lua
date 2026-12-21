-- Novaris first-boot region and initial Admin setup
local CONFIG = "/etc/novaris/system"
local regions = {
  { name = "United States (US/USA)", locale = "en_US.UTF-8" },
  { name = "Canada", locale = "en_CA.UTF-8" },
  { name = "United Kingdom (UK)", locale = "en_GB.UTF-8" }
}
local function clear()
  term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
  term.clear(); term.setCursorPos(1,1)
end
local function readConfig()
  if not fs.exists(CONFIG) then return nil end
  local h = fs.open(CONFIG,"r"); if not h then return nil end
  local raw=h.readAll(); h.close()
  local ok,data=pcall(textutils.unserialize,raw)
  if ok and type(data)=="table" and data.setupComplete then return data end
end
local old = readConfig()
local accounts = dofile("/novaris/accounts.lua")
if old then
  -- Migrate the single Admin account created by earlier Novaris builds.
  if #accounts.list() == 0 and type(old.account)=="table" and old.account.username then
    fs.makeDir("/etc/novaris")
    local h=fs.open("/etc/novaris/accounts","w")
    h.write(textutils.serialize({old.account})); h.close()
  end
  return { region = old.region }
end
local function drawMenu(selected)
  clear()
  print("Novaris 0.1.0-alpha — First-time setup")
  print("")
  print("language:")
  print("Region?")
  for i,region in ipairs(regions) do
    if i==selected then print(">>"..region.name.."<<") else print("  "..region.name) end
  end
  print("")
  print("Use up/down arrows to move selection, and enter to select.")
end
local selected=2
while true do
  drawMenu(selected)
  local _,key=os.pullEvent("key")
  if key==keys.up then selected=((selected-2)%#regions)+1
  elseif key==keys.down then selected=(selected%#regions)+1
  elseif key==keys.enter then break end
end
local region=regions[selected]
clear()
print("Account creation:")
print("")
local username
while true do
  write("Create the username for your Admin/SuperUser account (abc/123 is allowed, no @[]{}()#<>+= symbols): ")
  username=read()
  if #username>0 and #username<=32 and username:match("^[%w._%-]+$") and username~="root" and username~="nobody" then break end
  print("Invalid username. Use letters, numbers, dots, underscores, or hyphens (maximum 32 characters).")
end
local password
while true do
  write("Create password (typing will be hidden for protection): ")
  password=read("*"); print("")
  write("Confirm password (typing will be hidden for protection): ")
  local confirm=read("*"); print("")
  if password=="" then print("Password cannot be empty.")
  elseif password~=confirm then print("Passwords do not match.")
  else break end
end
local ok,err=accounts.create(username,"Admin",password)
password=nil
if not ok then error("Unable to create initial Admin account: "..tostring(err)) end
local data={setupComplete=true,region=region.name,locale=region.locale}
fs.makeDir("/etc/novaris")
local h=fs.open(CONFIG,"w")
if not h then error("Unable to save first-time setup configuration.") end
h.write(textutils.serialize(data)); h.close()
clear()
print("Novaris first-time setup is complete.")
print("Administrator account: "..username)
print("Region: "..region.name)
print("")
print("You can now sign in.")
sleep(2)
return {region=region.name}
