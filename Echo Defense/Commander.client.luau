local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local config = require(Storage:WaitForChild("Defenders"))
local match = Storage:WaitForChild("Defense")
local action = Storage:WaitForChild("DefenseAction")
local mounts = workspace:WaitForChild("Ossuary Causeway"):WaitForChild("Mounts")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "EchoDefense", false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local rgb, offset, scale = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local ink, panel, edge = rgb(19,24,37), rgb(32,41,56), rgb(82,91,104)
local ivory, pale, gold = rgb(249,241,221), rgb(182,197,203), rgb(242,195,126)
local titleFont, uiFont, bold = Enum.Font.Garamond, Enum.Font.Gotham, Enum.Font.GothamBold
local function box(parent,name,color)
    local f=Instance.new("Frame")
    f.Name,f.BackgroundColor3,f.BorderSizePixel,f.Parent=name,color,0,parent
    return f
end
local function outline(obj,color)
    local stroke=Instance.new("UIStroke")
    stroke.Color,stroke.Thickness,stroke.ApplyStrokeMode,stroke.Parent=color,1,Enum.ApplyStrokeMode.Border,obj
    return stroke
end
local function label(parent,name,content,size,font,color,x,y,w,h)
    local t=Instance.new("TextLabel")
    t.Name,t.BackgroundTransparency,t.Text,t.TextSize,t.Font,t.TextColor3=name,1,content,size,font,color
    t.TextXAlignment,t.Position,t.Size,t.Parent=Enum.TextXAlignment.Left,offset(x,y),offset(w,h),parent
    return t
end
local function button(parent,name,content,w,h,bg,fg,handler)
    local b=Instance.new("TextButton")
    b.Name,b.Text,b.Size,b.BackgroundColor3,b.TextColor3=name,content,offset(w,h),bg,fg
    b.BorderSizePixel,b.Font,b.TextSize,b.Parent=0,bold,15,parent
    b.Activated:Connect(handler)
    return b
end

local deployed, selected, detail = false,1,nil
local refresh
local hud=box(gui,"Command",ink)
hud.Size,hud.BackgroundTransparency=scale(1,1),1
local header=box(hud,"Status",ink)
header.AnchorPoint,header.Position,header.Size=Vector2.new(.5,0),UDim2.new(.5,0,0,6),offset(732,46)
outline(header,edge)
label(header,"Map","Ossuary Causeway",24,titleFont,ivory,16,1,208,42)
local waveText=label(header,"Wave","",16,bold,ivory,235,1,156,42)
local hpText=label(header,"Gate","",16,bold,config.roster[1].color,409,1,141,42)
local cashText=label(header,"Essence","",16,bold,gold,577,1,150,42)
local dock=box(hud,"Orders",ink)
dock.AnchorPoint,dock.Position,dock.Size=Vector2.new(.5,1),UDim2.new(.5,0,1,-8),offset(732,118)
outline(dock,edge)
local hint=label(dock,"Hint","",14,uiFont,pale,14,1,702,28)
local cards={}
for i,def in config.roster do
    local card=button(dock,def.name,"",143,75,panel,ivory,function()
        selected,detail=i,nil
        refresh()
    end)
    card.Position=offset(12+(i-1)*151,33)
    local stripe=box(card,"Accent",def.color)
    stripe.Size=UDim2.new(0,3,1,0)
    label(card,"Unit",def.name,23,titleFont,ivory,10,4,80,29)
    label(card,"Price",tostring(def.cost),14,bold,def.color,98,7,44,24)
    label(card,"Role",def.role,13,uiFont,pale,10,38,131,25)
    cards[i]=outline(card,edge)
end
local start=button(dock,"Start","Start wave",248,36,gold,ink,function() action:FireServer("Start") end)
start.Position=offset(471,33)
local pulse=button(dock,"Pulse","Commander pulse",248,32,panel,pale,function() action:FireServer("Pulse") end)
pulse.Position=offset(471,76)
local inspect=box(hud,"Inspect",ink)
inspect.AnchorPoint,inspect.Position,inspect.Size=Vector2.new(.5,1),UDim2.new(.5,0,1,-132),offset(438,52)
outline(inspect,edge)
local unitText=label(inspect,"Unit","",16,bold,ivory,10,0,158,50)
local upgrade=button(inspect,"Upgrade","",151,36,gold,ink,function()
    if detail then action:FireServer("Upgrade",detail) end
end)
upgrade.Position=offset(163,8)
local sell=button(inspect,"Sell","Sell",70,36,panel,ivory,function()
    if detail then action:FireServer("Sell",detail) end
    detail=nil
    refresh()
end)
sell.Position=offset(322,8)
local close=button(inspect,"Close","×",32,36,panel,pale,function() detail=nil refresh() end)
close.Position=offset(398,8)

local overlay=box(gui,"Briefing",ink)
overlay.Size,overlay.BackgroundTransparency,overlay.Active=scale(1,1),.18,true
local sheet=box(overlay,"Stage",ink)
sheet.AnchorPoint,sheet.Position,sheet.Size=Vector2.new(.5,.5),scale(.5,.5),offset(726,310)
outline(sheet,gold)
local art=box(sheet,"ForgeGUI artwork",panel)
art.ClipsDescendants,art.Position,art.Size=true,offset(9,9),offset(353,292)
-- Paint the bundled ForgeGUI illustration with gradient strips so the local
-- place can display its art before the creator publishes any Roblox assets.
local bytes=game:GetService("EncodingService"):Base64Decode(buffer.fromstring(Storage:WaitForChild("ForgeCover").Value))
for y=0,99 do
    for segment=0,8 do
        local strip=box(art,"Pigment",Color3.new(1,1,1))
        strip.Size=UDim2.new(1/9,1,.01,1)
        strip.Position=scale(segment/9,y/100)
        local points={}
        for i=0,19 do
            local n=(y*180+segment*20+i)*3
            points[i+1]=ColorSequenceKeypoint.new(i/19,rgb(buffer.readu8(bytes,n),buffer.readu8(bytes,n+1),buffer.readu8(bytes,n+2)))
        end
        local gradient=Instance.new("UIGradient")
        gradient.Color,gradient.Parent=ColorSequence.new(points),strip
    end
end
label(sheet,"Brand","E C H O   D E F E N S E",14,bold,gold,385,25,320,30)
local title=label(sheet,"Title","Ossuary\nCauseway",43,titleFont,ivory,385,62,326,98)
local description=label(sheet,"Mission","Bind defenders to brass mounts. Hold the gate through six waves and defeat Gaunt.",16,uiFont,pale,387,164,304,65)
description.TextWrapped=true
local enter=button(sheet,"Enter","Defend the causeway",304,43,gold,ink,function()
    local phase=match:GetAttribute("Phase")
    if phase=="Victory" or phase=="Defeat" then
        action:FireServer("Retry")
    else
        deployed=true
    end
    refresh()
end)
enter.Position=offset(387,247)

local markers={}
for _,pad in mounts:GetChildren() do
    local id=tonumber(pad.Name)
    local marker=button(hud,"Mount"..id,"+",32,32,panel,gold,function()
        if (pad:GetAttribute("Kind") or 0)>0 then
            detail=if detail==id then nil else id
        else
            detail=nil
            action:FireServer("Place",id,selected)
        end
        refresh()
    end)
    marker.AnchorPoint=Vector2.new(.5,.5)
    local corner=Instance.new("UICorner")
    corner.CornerRadius,corner.Parent=UDim.new(1,0),marker
    outline(marker,gold)
    markers[id]={pad=pad,button=marker}
    pad.AttributeChanged:Connect(function() if refresh then refresh() end end)
end
local notice,noticeUntil="",0
local lastPhase
refresh=function()
    local phase=match:GetAttribute("Phase")
    local wave=match:GetAttribute("Wave") or 0
    local finished=phase=="Victory" or phase=="Defeat"
    if lastPhase=="Victory" or lastPhase=="Defeat" then
        if phase=="Build" then deployed,detail=true,nil end
    end
    lastPhase=phase
    hud.Visible=deployed and not finished
    overlay.Visible=not hud.Visible
    if finished then
        title.Text=if phase=="Victory" then "The gate\nendures" else "The gate\nhas fallen"
        description.Text=string.format("Wave %d of %d   •   %d Echoes defeated\nGate integrity   %d / 20",wave,config.waves,match:GetAttribute("Kills") or 0,match:GetAttribute("Health") or 0)
        enter.Text="Play again"
    end
    waveText.Text=string.format("WAVE   %d / %d",wave,config.waves)
    hpText.Text=string.format("GATE   %d / 20",match:GetAttribute("Health") or 0)
    cashText.Text="ESSENCE   "..tostring(match:GetAttribute("Essence") or 0)
    start.Text=if phase=="Build" then "Start wave "..(wave+1) elseif wave==6 then "Gaunt approaches" else "Wave in progress"
    start.BackgroundColor3=if phase=="Build" then gold else panel
    start.TextColor3=if phase=="Build" then ink else pale
    local remain=math.max(0,math.ceil((match:GetAttribute("PulseReady") or 0)-workspace:GetServerTimeNow()))
    pulse.Text=if remain>0 then "Pulse ready in "..remain.."s" else "Commander pulse"
    pulse.TextColor3=if phase=="Wave" and remain==0 then config.roster[3].color else pale
    for i,stroke in cards do
        stroke.Color=if i==selected then config.roster[i].color else edge
        stroke.Thickness=if i==selected then 2 else 1
    end
    hint.Text=if os.clock()<noticeUntil then notice else "Select a mount to deploy "..config.roster[selected].name..".  Nearby different defenders form a Bond."
    if detail and (markers[detail].pad:GetAttribute("Kind") or 0)==0 then detail=nil end
    inspect.Visible=detail~=nil
    if detail then
        local pad=markers[detail].pad
        local kind,level=pad:GetAttribute("Kind"),pad:GetAttribute("Level")
        unitText.Text=config.roster[kind].name.."  ·  Lv "..level
        upgrade.Text=if level<3 then "Upgrade   "..config.upgradeCost(kind,level) else "Max level"
        hint.Text=if pad:GetAttribute("Bond") then "Bond active · 25% faster attacks" else "Deploy a different defender nearby to form a Bond."
    end
    for _,entry in markers do
        local kind=entry.pad:GetAttribute("Kind") or 0
        entry.button.Text=if kind==0 then "+" else tostring(entry.pad:GetAttribute("Level") or 1)
        entry.button.BackgroundColor3=if kind==0 then panel else config.roster[kind].color
        entry.button.TextColor3=if kind==0 then gold else ink
    end
end
match.AttributeChanged:Connect(refresh)
local function shot(origin,dest,kind)
    local delta=dest-origin
    if delta.Magnitude<.01 then return end
    local beam=Instance.new("Part")
    beam.Name,beam.Material,beam.Color="Echo strike",Enum.Material.Neon,config.roster[kind].color
    beam.Anchored,beam.CanCollide,beam.CanTouch,beam.CanQuery=true,false,false,false
    beam.Size=Vector3.new(.18,.18,delta.Magnitude)
    beam.CFrame=CFrame.lookAt((origin+dest)/2,dest)
    beam.Parent=workspace
    TweenService:Create(beam,TweenInfo.new(.18),{Transparency=1}):Play()
    game:GetService("Debris"):AddItem(beam,.2)
end
action.OnClientEvent:Connect(function(event,a,b,c)
    if event=="Shot" then shot(a,b,c) return end
    notice=if event=="Pulse" then "Commander pulse struck every Echo on the causeway." else tostring(a)
    noticeUntil=os.clock()+2.7
    refresh()
end)
local scales={}
for _,element in {sheet,header,dock,inspect} do
    local s=Instance.new("UIScale")
    s.Parent=element
    scales[element]=s
end
local refreshAt=0
RunService:BindToRenderStep("CausewayCommand",Enum.RenderPriority.Camera.Value+1,function()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local size=camera.ViewportSize
    local usable=overlay.AbsoluteSize
    local zoom=math.clamp(math.min(usable.X/760,usable.Y/375),.32,1.12)
    for _,s in scales do s.Scale=zoom end
    inspect.Position=UDim2.new(.5,0,1,-(18+118*zoom))
    camera.CameraType=Enum.CameraType.Scriptable
    camera.FieldOfView=46
    local inset=GuiService:GetGuiInset()
    local boardTop=inset.Y+6+46*zoom
    local boardBottom=inset.Y+usable.Y-8-118*zoom
    local boardHeight=math.max(80,boardBottom-boardTop)
    local distance=math.max(86,150/math.max(.3,size.X/math.max(1,size.Y)),54*size.Y/boardHeight)
    local eye=Vector3.new(0,.86,.51).Unit
    local up=Vector3.new(0,eye.Z,-eye.Y)
    local pixelShift=(boardTop+boardBottom-size.Y)/2+8*zoom
    local focus=Vector3.new(0,0,-1)+up*(pixelShift*distance*.849/math.max(1,size.Y))
    camera.CFrame=CFrame.lookAt(focus+eye*distance,focus)
    camera.Focus=CFrame.new(focus)
    if hud.Visible then
        for _,entry in markers do
            local p=camera:WorldToViewportPoint(entry.pad.Position+Vector3.new(0,1,1.5))
            entry.button.Position=offset(p.X-inset.X,p.Y-inset.Y)
            local width=math.clamp(32*zoom,22,34)
            entry.button.Size=offset(width,width)
        end
    end
    if os.clock()>=refreshAt then refreshAt=os.clock()+.35 refresh() end
end)
refresh()
