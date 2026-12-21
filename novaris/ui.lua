-- Novaris graphical interface for CC: Graphics (with text fallback).
local UI = {}
local gfx = false
local W, H = 0, 0
local C = colors

local FONT = {
A={"010","101","111","101","101"},B={"110","101","110","101","110"},
C={"011","100","100","100","011"},D={"110","101","101","101","110"},
E={"111","100","110","100","111"},F={"111","100","110","100","100"},
G={"011","100","101","101","011"},H={"101","101","111","101","101"},
I={"111","010","010","010","111"},J={"001","001","001","101","010"},
K={"101","101","110","101","101"},L={"100","100","100","100","111"},
M={"101","111","111","101","101"},N={"101","111","111","111","101"},
O={"010","101","101","101","010"},P={"110","101","110","100","100"},Q={"010","101","101","111","011"},R={"110","101","110","101","101"},
S={"011","100","010","001","110"},T={"111","010","010","010","010"},
U={"101","101","101","101","111"},V={"101","101","101","101","010"},
W={"101","101","111","111","101"},X={"101","101","010","101","101"},
Y={"101","101","010","010","010"},Z={"111","001","010","100","111"},
["0"]={"111","101","101","101","111"},["1"]={"010","110","010","010","111"},
["2"]={"110","001","010","100","111"},["3"]={"110","001","010","001","110"},
["4"]={"101","101","111","001","001"},["5"]={"111","100","110","001","110"},
["6"]={"011","100","110","101","010"},["7"]={"111","001","010","010","010"},
["8"]={"010","101","010","101","010"},["9"]={"010","101","011","001","110"},
["-"]={"000","000","111","000","000"},["_"]={"000","000","000","000","111"},
["."]={"000","000","000","000","010"},[":"]={"000","010","000","010","000"},
["/"]={"001","001","010","100","100"},["("]={"001","010","010","010","001"},
[")"]={"100","010","010","010","100"},["?"]={"110","001","010","000","010"},
["!"]={"010","010","010","000","010"},[" "]={"000","000","000","000","000"},
["<"]={"001","010","100","010","001"},[">"]={"100","010","001","010","100"},
["="]={"000","111","000","111","000"},["+"]={"000","010","111","010","000"},
["'"]={"010","010","000","000","000"},["@"]={"111","101","111","100","011"}
}

local function pixel(x,y,color)
  if x>=0 and y>=0 and x<W and y<H then term.setPixel(x,y,color) end
end
local function fill(x,y,w,h,color)
  x=math.max(0,math.floor(x)); y=math.max(0,math.floor(y))
  w=math.max(0,math.min(W-x,math.floor(w))); h=math.max(0,math.min(H-y,math.floor(h)))
  if w>0 and h>0 then term.drawPixels(x,y,color,w,h) end
end
local function text(x,y,s,color,scale)
  scale=scale or 1
  s=tostring(s):upper()
  for i=1,#s do
    local glyph=FONT[s:sub(i,i)] or FONT["?"]
    for gy=1,5 do
      local row=glyph[gy]
      for gx=1,3 do
        if row:sub(gx,gx)=="1" then fill(x+(i-1)*4*scale+(gx-1)*scale,y+(gy-1)*scale,scale,scale,color) end
      end
    end
  end
end
local function centered(y,s,color,scale)
  scale=scale or 1
  local width=#tostring(s)*4*scale-scale
  text(math.floor((W-width)/2),y,s,color,scale)
end

-- CC:Tweaked mouse events use terminal-cell coordinates. Convert the cell
-- centre into the active CC: Graphics pixel coordinate space.
local function mouseToPixel(x,y)
  local tw,th=term.getSize()
  if tw and th and tw>0 and th>0 then
    return math.floor((x-0.5)*W/tw),math.floor((y-0.5)*H/th)
  end
  return x,y
end
local function pullInput()
  local event,a,b=os.pullEvent()
  if event=="key" then return "key",a end
  if event=="mouse_click" and a==1 then
    if gfx then b,a=mouseToPixel(b,a) end
    return "mouse",a,b
  end
  return event
end

local function menuHit(items,x,y)
  local boxW=math.min(W-24,220)
  local boxX=math.floor((W-boxW)/2)
  local boxY=math.floor(H/2)-math.floor(#items*24/2)
  if x<boxX or x>=boxX+boxW then return nil end
  for i=1,#items do
    local top=boxY+5+(i-1)*24
    if y>=top and y<top+20 then return i end
  end
end
local function startGraphics()
  if not (term and term.setGraphicsMode and term.setPixel and term.drawPixels and term.getSize) then return false end
  local ok=pcall(function()
    term.setGraphicsMode(1)
    W,H=term.getSize(1)
    if not W or not H or W<40 or H<30 then error("graphics surface too small") end
    term.clear()
  end)
  gfx=ok
  return ok
end
local function stopGraphics()
  if gfx then pcall(term.setGraphicsMode,0) end
  gfx=false
  term.setBackgroundColor(C.black); term.setTextColor(C.white)
  term.clear(); term.setCursorPos(1,1)
end
local function frame(title,accent)
  fill(0,0,W,H,C.black)
  fill(0,0,W,13,C.gray)
  text(7,4,"NOVARIS",C.white,1)
  text(W-#title*4-8,4,title,C.white,1)
  fill(0,H-10,W,10,C.gray)
  fill(0,H-10,3,10,accent or C.cyan)
  text(7,H-8,"NOVARIS CC 0.1.0-ALPHA",C.white,1)
end
local function graphicalMenu(title,items,selected,subtitle)
  frame(title,C.cyan)
  centered(29,subtitle or "SELECT AN OPTION",C.lightGray,1)
  local boxW=math.min(W-24,220)
  local boxX=math.floor((W-boxW)/2)
  local boxY=math.floor(H/2)-math.floor(#items*24/2)
  fill(boxX,boxY,boxW,#items*24+10,C.gray)
  for i,item in ipairs(items) do
    local y=boxY+5+(i-1)*24
    if i==selected then
      fill(boxX+4,y,boxW-8,20,C.blue)
      text(boxX+12,y+7,">",C.white,1)
      text(boxX+24,y+7,item,C.white,1)
    else
      text(boxX+12,y+7,item,C.lightGray,1)
    end
  end
  centered(H-29,"UP/DOWN: MOVE    ENTER: SELECT",C.white,1)
end
local function readPasswordGraphical(username)
  local value=""
  while true do
    frame("SIGN IN",C.cyan)
    centered(35,"WELCOME BACK",C.white,2)
    centered(66,username,C.yellow,2)
    centered(96,"ENTER PASSWORD",C.lightGray,1)
    local bw=math.min(W-40,180); local bx=math.floor((W-bw)/2)
    fill(bx,111,bw,20,C.gray)
    text(bx+8,118,string.rep("*",math.min(#value,35)),C.white,1)
    centered(145,"ENTER: CONTINUE   BACKSPACE: DELETE",C.lightGray,1)
    local e,k=os.pullEvent()
    if e=="char" then value=value..k
    elseif e=="key" then
      if k==keys.enter then return value
      elseif k==keys.backspace then value=value:sub(1,-2)
      elseif k==keys.escape then return nil end
    end
  end
end
local function readPasswordText(username)
  write("Password for "..username..": ")
  return read("*")
end

function UI.chooseBoot()
  local items={"GRAPHICAL BOOT","TEXT ONLY BOOT","CRAFTOS SHELL"}
  local selected=1
  if startGraphics() then
    while true do
      graphicalMenu("BOOT OPTIONS",items,selected,"NOVARIS BOOT MANAGER")
      local event,a,b=pullInput()
      if event=="key" then
        if a==keys.up then selected=((selected-2)%#items)+1
        elseif a==keys.down then selected=(selected%#items)+1
        elseif a==keys.enter then
          if selected==1 then return "graphical" end
          stopGraphics()
          if selected==3 then return "craftos" end
          return "text"
        end
      elseif event=="mouse" then
        local hit=menuHit(items,a,b)
        if hit then
          selected=hit
          if hit==1 then return "graphical" end
          stopGraphics()
          if hit==3 then return "craftos" end
          return "text"
        end
      end
    end
  end
  stopGraphics()
  while true do
    term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
    print("Novaris boot screen")
    print("")
    print((selected==1 and ">" or " ").."Graphical boot"..(selected==1 and "<" or ""))
    print((selected==2 and ">" or " ").."Text only boot"..(selected==2 and "<" or ""))
    print((selected==3 and ">" or " ").."CraftOS shell"..(selected==3 and "<" or ""))
    print("")
    print("Use up/down arrow keys to move selection, enter to select.")
    local _,key=os.pullEvent("key")
    if key==keys.up then selected=((selected-2)%#items)+1
    elseif key==keys.down then selected=(selected%#items)+1
    elseif key==keys.enter then
      if selected==1 then
        printError("CC: Graphics is not available. Install the CC: Graphics add-on to use graphical boot.")
        sleep(2)
      elseif selected==3 then
        return "craftos"
      else
        return "text"
      end
    end
  end
end

function UI.login(accounts)
  local users=accounts.list()
  if #users==0 then error("No accounts are configured.") end
  local selected=#users
  while true do
    if gfx then
      frame("SIGN IN",C.cyan)
      centered(27,"SELECT YOUR ACCOUNT",C.white,2)
      local y0=math.floor(H/2)-math.floor(#users*23/2)
      for i,u in ipairs(users) do
        local y=y0+(i-1)*23
        if i==selected then fill(35,y-3,W-70,19,C.blue); text(43,y+3,">",C.white); text(57,y+3,u.username.." ("..(u.type=="Admin" and "ADMIN" or "USER")..")",C.white)
        else text(43,y+3,u.username.." ("..(u.type=="Admin" and "ADMIN" or "USER")..")",C.lightGray) end
      end
      centered(H-27,"UP/DOWN: SELECT    ENTER: SIGN IN",C.white)
    else
      term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
      print("Novaris 0.1.0-alpha — Sign in"); print("")
      for i,u in ipairs(users) do print((i==selected and ">>> " or "    ")..u.username.." ("..(u.type=="Admin" and "SU/Admin" or "User")..")"..(i==selected and " <<<" or "")) end
      print(""); print("Use up/down keys to move selection, enter to select.")
    end
    local event,a,b=pullInput()
    local key=event=="key" and a or nil
    if event=="mouse" and gfx then
      local y0=math.floor(H/2)-math.floor(#users*23/2)
      if a>=35 and a<=W-35 then
        for i=1,#users do local y=y0+(i-1)*23; if b>=y-3 and b<y+16 then selected=i; break end end
      end
    end
    if key==keys.up then selected=((selected-2)%#users)+1
    elseif key==keys.down then selected=(selected%#users)+1
    elseif key==keys.enter then
      local chosen=users[selected]
      local password=gfx and readPasswordGraphical(chosen.username) or readPasswordText(chosen.username)
      if password and accounts.verify(chosen.username,password) then return accounts.get(chosen.username) end
      if gfx then
        frame("SIGN IN",C.red); centered(H/2,"INCORRECT PASSWORD",C.red,2); sleep(1)
      else printError("Incorrect password."); sleep(1) end
    end
  end
end

function UI.chooseSession(sessions)
  local selected=1
  while true do
    local names={}
    for _,s in ipairs(sessions) do names[#names+1]=s.name end
    if gfx then graphicalMenu("SESSION SELECTOR",names,selected,"CHOOSE YOUR DESKTOP SESSION")
    else
      term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
      print("Novaris — Select a desktop session"); print("")
      for i,s in ipairs(sessions) do print((i==selected and ">" or " ")..s.name) end
      print(""); print("Use up/down arrow keys to move selection, enter to select.")
    end
    local event,a,b=pullInput()
    local key=event=="key" and a or nil
    if event=="mouse" and gfx then local hit=menuHit(names,a,b); if hit then return sessions[hit] end end
    if key==keys.up then selected=((selected-2)%#sessions)+1
    elseif key==keys.down then selected=(selected%#sessions)+1
    elseif key==keys.enter then return sessions[selected] end
  end
end

local function fileBrowser()
  local path="/"
  local selected=1
  while true do
    local entries={}
    if fs.exists(path) and fs.isDir(path) then entries=fs.list(path); table.sort(entries) end
    if gfx then
      frame("FILE BROWSER",C.cyan)
      text(12,23,"PATH: "..path,C.yellow)
      local visible=math.max(1,math.floor((H-58)/12))
      local first=math.max(1,math.min(selected-math.floor(visible/2),#entries-visible+1))
      for row=1,visible do
        local index=first+row-1
        local name=entries[index]
        if name then
          local y=38+(row-1)*12
          local full=fs.combine(path,name)
          if index==selected then fill(8,y-2,W-16,10,C.blue) end
          text(14,y,name..(fs.isDir(full) and "/" or ""),index==selected and C.white or C.lightGray)
        end
      end
      centered(H-24,"UP/DOWN: MOVE  ENTER: OPEN  BACKSPACE: UP  Q: CLOSE",C.white)
    else
      term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
      print("File Browser — "..path); print("")
      for i,name in ipairs(entries) do print((i==selected and "> " or "  ")..name..(fs.isDir(fs.combine(path,name)) and "/" or "")) end
      print(""); print("Up/down: move | Enter: open | Backspace: up | Q: close")
    end
    local event,a,b=pullInput()
    local key=event=="key" and a or nil
    if event=="mouse" and gfx then
      local visible=math.max(1,math.floor((H-58)/12))
      local first=math.max(1,math.min(selected-math.floor(visible/2),#entries-visible+1))
      if a>=8 and a<=W-8 and b>=38 and b<38+visible*12 then
        local index=first+math.floor((b-38)/12)
        if entries[index] then selected=index; key=keys.enter end
      end
    end
    if key==keys.up and #entries>0 then selected=((selected-2)%#entries)+1
    elseif key==keys.down and #entries>0 then selected=(selected%#entries)+1
    elseif key==keys.backspace then
      if path~="/" then path=fs.getDir(path); if path=="" then path="/" end; selected=1 end
    elseif key==keys.q or key==keys.escape then return
    elseif key==keys.enter and entries[selected] then
      local full=fs.combine(path,entries[selected])
      if fs.isDir(full) then path=full; selected=1
      else
        local h=fs.open(full,"r")
        local data=h and h.readAll() or "[Unable to read file]"
        if h then h.close() end
        local lines={}
        for line in (data.."\n"):gmatch("(.-)\n") do lines[#lines+1]=line end
        local offset=1
        while true do
          if gfx then
            frame("FILE VIEWER",C.cyan)
            text(10,22,full,C.yellow)
            local visible=math.max(1,math.floor((H-54)/9))
            for row=1,visible do
              local line=lines[offset+row-1]
              if line then text(10,34+(row-1)*9,line:sub(1,math.floor((W-20)/4)),C.white) end
            end
            centered(H-22,"UP/DOWN: SCROLL  Q: CLOSE",C.white)
          else
            term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
            print(full); print("")
            for row=offset,math.min(#lines,offset+14) do print(lines[row]) end
            print(""); print("Up/down: scroll | Q: close")
          end
          local _,vk=os.pullEvent("key")
          if vk==keys.q or vk==keys.escape or vk==keys.enter then break
          elseif vk==keys.down then offset=math.min(math.max(1,#lines-1),offset+1)
          elseif vk==keys.up then offset=math.max(1,offset-1) end
        end
      end
    end
  end
end

local function settingsScreen(account,session)
  while true do
    if gfx then
      frame("SYSTEM SETTINGS",C.cyan)
      centered(27,"SYSTEM INFORMATION",C.white,2)
      text(22,58,"USER: "..account.username,C.white)
      text(22,72,"TYPE: "..account.type,C.white)
      text(22,86,"DESKTOP: "..session.name,C.white)
      text(22,100,"COMPUTER ID: "..tostring(os.getComputerID()),C.white)
      text(22,114,"REGION: "..tostring(_G.NOVARIS.region or "UNKNOWN"),C.white)
      text(22,128,"FREE MEMORY: "..tostring(math.floor(collectgarbage("count")*1024)).." BYTES",C.white)
      centered(H-23,"PRESS Q OR ENTER TO RETURN",C.lightGray)
    else
      term.setBackgroundColor(C.black); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
      print("Novaris System Settings"); print("")
      print("User: "..account.username)
      print("Account type: "..account.type)
      print("Desktop: "..session.name)
      print("Computer ID: "..tostring(os.getComputerID()))
      print("Region: "..tostring(_G.NOVARIS.region or "Unknown"))
      print("Lua heap estimate: "..tostring(math.floor(collectgarbage("count")*1024)).." bytes")
      print(""); print("Press Q or Enter to return.")
    end
    local event,key=pullInput()
    if event=="key" and (key==keys.q or key==keys.enter or key==keys.escape) then return
    elseif event=="mouse" and gfx then return end
  end
end

function UI.desktopLoop(account,session)
  local selected=1
  local apps={"FILES","TERMINAL","SETTINGS","LOG OUT"}
  local function appAt(x,y)
    local boxW=math.min(72,math.floor((W-30)/4))
    local gap=10
    local total=boxW*4+gap*3
    local x0=math.floor((W-total)/2)
    for i=1,#apps do
      local left=x0+(i-1)*(boxW+gap)
      -- Use the complete visible tile as the click target, including its
      -- icon, label, and padding.
      if x>=left and x<left+boxW and y>=76 and y<143 then return i end
    end
    return nil
  end
  while true do
    if gfx then
      frame(session.name,C.cyan)
      fill(0,14,W,H-24,C.blue)
      centered(29,"WELCOME TO NOVARIS",C.white,2)
      centered(48,account.username.."  /  "..account.type,C.lightBlue,1)
      local boxW=math.min(72,math.floor((W-30)/4))
      local gap=10
      local total=boxW*4+gap*3
      local x0=math.floor((W-total)/2)
      for i,label in ipairs(apps) do
        local x=x0+(i-1)*(boxW+gap)
        fill(x,82,boxW,55,i==selected and C.lightBlue or C.gray)
        fill(x+math.floor(boxW/2)-7,91,14,14,i==selected and C.white or C.cyan)
        text(x+5,117,label,i==selected and C.white or C.lightGray)
      end
      centered(H-30,"CLICK AN APP OR USE LEFT/RIGHT + ENTER",C.white)
    else
      term.setBackgroundColor(C.blue); term.setTextColor(C.white); term.clear(); term.setCursorPos(1,1)
      print("Novaris Desktop — "..session.name)
      print("Welcome, "..account.username.." ("..account.type..")")
      print("")
      for i,label in ipairs(apps) do print((i==selected and "> " or "  ")..label) end
      print(""); print("Left/right: select | Enter: open | Q: log out")
    end
    local event,a,b=pullInput()
    local key=event=="key" and a or nil
    local clickedApp=nil
    if event=="mouse" and gfx then
      clickedApp=appAt(a,b)
      if clickedApp then selected=clickedApp end
    end
    if key==keys.left then selected=((selected-2)%#apps)+1
    elseif key==keys.right then selected=(selected%#apps)+1
    elseif key==keys.q then return "logout"
    elseif key==keys.enter or clickedApp then
      if selected==4 then return "logout"
      elseif selected==2 then
        local restoreGraphics=gfx
        if restoreGraphics then stopGraphics() end
        local terminalOK,terminalError=pcall(dofile,"/novaris/shell.lua")
        if restoreGraphics then startGraphics() end
        if not terminalOK then
          term.setTextColor(colors.red)
          print("Terminal error: "..tostring(terminalError))
          term.setTextColor(colors.white)
          print("Press any key to return to the desktop.")
          os.pullEvent("key")
          if restoreGraphics then startGraphics() end
        end
      elseif selected==1 then
        fileBrowser()
      elseif selected==3 then
        settingsScreen(account,session)
      end
    end
  end
end

function UI.isGraphical() return gfx end
function UI.enableGraphics() return startGraphics() end
function UI.disableGraphics() stopGraphics() end
return UI
