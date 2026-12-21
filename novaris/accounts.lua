-- Novaris account database and sign-in manager for CC:Tweaked
local M = {}
local DB = "/etc/novaris/accounts"
local function fingerprint(value)
  local hash = 5381
  for i = 1, #value do hash = (hash * 33 + value:byte(i)) % 2147483647 end
  return tostring(hash)
end
local function load()
  if not fs.exists(DB) then return {} end
  local h = fs.open(DB, "r")
  if not h then return {} end
  local raw = h.readAll(); h.close()
  local ok, data = pcall(textutils.unserialize, raw)
  if ok and type(data) == "table" then return data end
  return {}
end
local function save(data)
  fs.makeDir("/etc/novaris")
  local h = fs.open(DB .. ".tmp", "w")
  if not h then return false, "cannot write account database" end
  h.write(textutils.serialize(data)); h.close()
  if fs.exists(DB) then fs.delete(DB) end
  fs.move(DB .. ".tmp", DB)
  return true
end
local function validName(name)
  return type(name) == "string" and #name > 0 and #name <= 32
    and name:match("^[%w._%-]+$") and name ~= "root" and name ~= "nobody"
end
function M.list()
  local data, out = load(), {}
  for _, account in pairs(data) do
    if type(account) == "table" and type(account.username) == "string" then
      out[#out + 1] = { username = account.username, type = account.type or "User" }
    end
  end
  table.sort(out, function(a,b) return a.username:lower() < b.username:lower() end)
  return out
end
function M.get(name)
  for _, account in pairs(load()) do
    if type(account) == "table" and account.username == name then return account end
  end
end
function M.create(name, kind, password)
  if not validName(name) then return false, "invalid username" end
  if kind ~= "Admin" and kind ~= "User" then return false, "account type must be Admin or User" end
  if type(password) ~= "string" or password == "" then return false, "password cannot be empty" end
  local data = load()
  for _, account in pairs(data) do
    if account.username and account.username:lower() == name:lower() then return false, "that username already exists" end
  end
  data[#data + 1] = { username = name, type = kind, passwordFingerprint = fingerprint(password) }
  return save(data)
end
function M.remove(name)
  local data, found, admins = load(), false, 0
  for _, account in pairs(data) do
    if account.type == "Admin" then admins = admins + 1 end
  end
  local kept = {}
  for _, account in pairs(data) do
    if account.username == name then
      found = true
      if account.type == "Admin" and admins <= 1 then return false, "cannot delete the last Admin account" end
    else kept[#kept + 1] = account end
  end
  if not found then return false, "account not found" end
  return save(kept)
end
function M.setPassword(name, password)
  if type(password) ~= "string" or password == "" then return false, "password cannot be empty" end
  local data, found = load(), false
  for _, account in pairs(data) do
    if account.username == name then account.passwordFingerprint = fingerprint(password); found = true end
  end
  if not found then return false, "account not found" end
  return save(data)
end
function M.verify(name, password)
  local account = M.get(name)
  return account ~= nil and account.passwordFingerprint == fingerprint(password)
end
function M.login()
  local users = M.list()
  if #users == 0 then error("No accounts are configured. Re-run first-time setup.") end
  local selected = 1
  local function draw()
    term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
    term.clear(); term.setCursorPos(1,1)
    print("Novaris 0.1.0-alpha — Sign in")
    print("")
    print("Please select a user.")
    print("")
    for i, account in ipairs(users) do
      local line = account.username .. " (" .. (account.type == "Admin" and "SU/Admin" or "User") .. ")"
      if i == selected then print(">>> " .. line .. " <<<") else print("    " .. line) end
    end
    print("")
    print("Use up/down keys to move selection, enter to select.")
  end
  while true do
    draw()
    local _, key = os.pullEvent("key")
    if key == keys.up then selected = ((selected - 2) % #users) + 1
    elseif key == keys.down then selected = (selected % #users) + 1
    elseif key == keys.enter then
      local chosen = users[selected]
      term.setBackgroundColor(colors.black); term.setTextColor(colors.white)
      term.clear(); term.setCursorPos(1,1)
      print("Novaris 0.1.0-alpha — Sign in")
      print("")
      write("Enter password (hidden for protection): ")
      local password = read("*")
      if M.verify(chosen.username, password) then
        return M.get(chosen.username)
      end
      print("")
      term.setTextColor(colors.red); print("Incorrect password.")
      term.setTextColor(colors.white); sleep(1)
    end
  end
end
return M
