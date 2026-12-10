local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local config = require(Storage.Defenders)
local action = Storage.DefenseAction
local arena = workspace:WaitForChild("Ossuary Causeway")
local mounts = arena.Mounts
Players.CharacterAutoLoads = false

local match = Instance.new("Folder")
match.Name = "Defense"
local actors = Instance.new("Folder")
actors.Name = "Combatants"
actors.Parent = arena
local route, lengths = {}, {}
local length = 0
for i = 1, #arena.Route:GetChildren() do
    route[i] = arena.Route[tostring(i)].Position
    if i > 1 then
        length += (route[i] - route[i-1]).Magnitude
        lengths[i-1] = length
    end
end
local function positionAt(distance)
    for i, finish in ipairs(lengths) do
        if distance <= finish then
            local direction = (route[i+1] - route[i]).Unit
            return route[i+1] - direction * (finish - distance), direction
        end
    end
    return route[#route], Vector3.xAxis
end

local function piece(model, name, size, offset, color, material, roll)
    local part = Instance.new("Part")
    part.Name, part.Size, part.Color = name, size, color
    part.CFrame = CFrame.new(offset) * CFrame.Angles(0, 0, roll or 0)
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
    part.Parent = model
    return part
end
local v, rgb = Vector3.new, Color3.fromRGB
local neon, metal = Enum.Material.Neon, Enum.Material.Metal
local function figure(kind, enemy, scale)
    local model = Instance.new("Model")
    local outfit = if enemy then rgb(75,54,62) else rgb(51,57,75)
    local skin = if enemy then rgb(123,141,89) else rgb(203,161,128)
    local accent = if enemy then (if kind==3 then rgb(241,181,75) else rgb(192,122,255)) else config.roster[kind].color
    local function add(name, size, position, color, material, roll)
        return piece(model, name, size, position, color, material, roll)
    end
    add("Coat",v(1.7,1.9,.92),v(0,2.25,0),outfit)
    add("Sash",v(1.8,.3,.99),v(0,1.87,0),accent,metal)
    add("Face",v(1.16,1.13,1.03),v(0,3.75,0),skin)
    add("Crown",v(1.28,.44,1.15),v(0,4.24,.02),outfit)
    for _, side in {-1,1} do
        add("Boot",v(.66,1.34,.76),v(side*.43,.69,0),rgb(43,44,57))
        add("Arm",v(.56,1.42,.66),v(side*1.06,2.32,0),skin)
        add("Pauldron",v(.84,.67,1.05),v(side*1.08,2.95,0),outfit,metal,side*.13)
        add("Eye",v(.27,.13,.07),v(side*.28,3.81,-.53),accent,neon)
    end
    if enemy then
        add("Crystal",v(.44,1.22,.48),v(1.16,3.54,0),accent,neon,-.32)
        if kind == 3 then
            for _, side in {-1,1} do
                add("Crown spike",v(.3,1.06,.45),v(side*.51,4.73,0),accent,metal,-side*.28)
            end
        end
    elseif kind == 1 then
        add("Spirit blade",v(.23,2.5,.22),v(1.52,2.42,-.42),accent,neon,-.38)
        add("Veil",v(1.2,.4,1.1),v(0,3.52,0),outfit)
    elseif kind == 2 then
        for _, side in {-1,1} do
            add("Solar fist",v(.91,.95,.91),v(side*1.13,1.85,-.14),accent,neon)
        end
    else
        add("Crozier",v(.16,4.5,.18),v(1.54,2.35,-.26),rgb(166,125,86),metal)
        add("Ward",v(.78,.78,.78),v(1.54,4.7,-.26),accent,neon,.78)
    end
    model.WorldPivot = CFrame.identity
    model:ScaleTo(scale)
    model.Parent = actors
    return model
end

local enemies, towers, throttles = {}, {}, {}
local wave, health, cash, phase, queue, spawned, nextSpawn, pulseReady, kills
local clock = 0
local function sync()
    for key, value in {Wave=wave, Health=health, Essence=cash, Phase=phase, Kills=kills, PulseReady=pulseReady} do
        match:SetAttribute(key, value)
    end
end
local function reset()
    actors:ClearAllChildren()
    table.clear(enemies)
    table.clear(towers)
    for _,pad in mounts:GetChildren() do
        pad:SetAttribute("Kind",0)
        pad:SetAttribute("Level",0)
        pad:SetAttribute("Bond",false)
    end
    wave, health, cash, phase, queue, spawned, nextSpawn, pulseReady, kills = 0,20,185,"Build",0,0,0,0,0
    sync()
end
reset()
match.Parent = Storage

local function updateBonds()
    for _,tower in towers do
        local bonded = false
        for _,ally in towers do
            if ally.kind ~= tower.kind and (ally.pad.Position-tower.pad.Position).Magnitude <= 23 then
                bonded = true
                break
            end
        end
        tower.pad:SetAttribute("Bond",bonded)
    end
end
local function spawnEnemy()
    spawned += 1
    local boss = wave == config.waves and spawned == queue
    local brute = wave >= 2 and spawned % 4 == 0
    local swift = not brute and wave >= 2 and spawned % 3 == 0
    local kind = if boss then 3 elseif brute then 2 else 1
    local hp = (16 + wave*10) * (if boss then 13 elseif brute then 2.35 elseif swift then .78 else 1)
    local model = figure(kind,true,if boss then 1.85 elseif brute then 1.18 elseif swift then .7 else .86)
    model.Name = if boss then "Gaunt, Ossuary King" elseif brute then "Graveguard" elseif swift then "Hollow Runner" else "Hollow"
    local bar = Instance.new("BillboardGui")
    bar.Name, bar.Size, bar.AlwaysOnTop = "Vitality", UDim2.fromOffset(if boss then 68 else 32,5), true
    bar.Adornee = model.Face
    bar.StudsOffsetWorldSpace = v(0,if boss then 3.8 else 1.35,0)
    bar.Parent = model
    local bg = Instance.new("Frame")
    bg.BorderSizePixel, bg.BackgroundColor3, bg.Size, bg.Parent = 0,rgb(45,34,53),UDim2.fromScale(1,1),bar
    local fill = bg:Clone()
    fill.BackgroundColor3,fill.Parent = if boss then rgb(249,179,88) else rgb(201,139,209), bg
    local enemy = {model=model,hp=hp,maxHP=hp,bar=fill,distance=0,slow=0,
        speed=if boss then 4.2 elseif swift then 10 elseif brute then 5 else 6.7,
        leak=if boss then 20 elseif brute then 3 else 1, reward=if brute then 12 else 7}
    table.insert(enemies,enemy)
    local position, direction = positionAt(0)
    model:PivotTo(CFrame.lookAt(position,position+direction))
end
local function damage(enemy, amount)
    if enemy.hp <= 0 then return end
    enemy.hp = math.max(0,enemy.hp-amount)
    enemy.bar.Size = UDim2.fromScale(enemy.hp/enemy.maxHP,1)
    if enemy.hp == 0 then
        enemy.model:Destroy()
        cash += enemy.reward
        kills += 1
        sync()
    end
end
local function fire(tower)
    local def = config.roster[tower.kind]
    local target
    for _,enemy in enemies do
        if enemy.hp > 0 and (tower.pad.Position-enemy.model:GetPivot().Position).Magnitude <= def.range + (tower.level-1)*2 then
            if not target or enemy.distance > target.distance then target=enemy end
        end
    end
    if not target then return end
    local origin = tower.pad.Position + v(0,.21,0)
    local dest = target.model:GetPivot().Position
    tower.model:PivotTo(CFrame.lookAt(origin,v(dest.X,origin.Y,dest.Z)))
    local power = def.damage * (1 + .75*(tower.level-1))
    tower.ready = clock + def.period * (if tower.pad:GetAttribute("Bond") then .8 else 1)
    action:FireAllClients("Shot",origin+v(0,3,0),dest+v(0,2,0),tower.kind)
    if tower.kind == 2 then
        for _,enemy in enemies do
            if enemy.hp > 0 and (enemy.model:GetPivot().Position-dest).Magnitude <= 7 then damage(enemy,power) end
        end
    else
        if tower.kind == 3 then target.slow = clock+1.7 end
        damage(target,power)
    end
end
local function notify(player, message)
    action:FireClient(player,"Note",message)
end
action.OnServerEvent:Connect(function(player, verb, padId, kind)
    if clock < (throttles[player] or -1) then return end
    throttles[player] = clock+.12
    if verb == "Retry" and (phase == "Victory" or phase == "Defeat") then reset() return end
    if phase ~= "Build" and phase ~= "Wave" then return end
    if verb == "Start" and phase == "Build" then
        if not next(towers) then notify(player,"Deploy a defender on a brass mount first.") return end
        wave += 1
        phase, queue, spawned, nextSpawn = "Wave", 4 + wave*2, 0, clock
        sync()
        return
    end
    if verb == "Pulse" and phase == "Wave" and workspace:GetServerTimeNow() >= pulseReady then
        if not next(enemies) then return end
        pulseReady = workspace:GetServerTimeNow()+16
        for _,enemy in enemies do damage(enemy,16+4*wave) end
        action:FireAllClients("Pulse")
        sync()
        return
    end
    if typeof(padId) ~= "number" or padId%1 ~= 0 then return end
    local pad = mounts:FindFirstChild(tostring(padId))
    if not pad then return end
    local tower = towers[padId]
    if verb == "Place" and not tower and typeof(kind)=="number" and config.roster[kind] then
        local def = config.roster[kind]
        if cash < def.cost then notify(player,"More essence needed.") return end
        local model = figure(kind,false,1.12)
        model.Name = def.name
        model:PivotTo(CFrame.new(pad.Position+v(0,.21,0)))
        cash -= def.cost
        towers[padId] = {pad=pad,model=model,kind=kind,level=1,ready=clock,spent=def.cost}
        pad:SetAttribute("Kind",kind)
        pad:SetAttribute("Level",1)
        updateBonds()
    elseif verb == "Upgrade" and tower and tower.level < 3 then
        local price = config.upgradeCost(tower.kind,tower.level)
        if cash < price then notify(player,"More essence needed.") return end
        cash -= price
        tower.level += 1
        tower.spent += price
        tower.model:ScaleTo(1.12+.12*(tower.level-1))
        pad:SetAttribute("Level",tower.level)
    elseif verb == "Sell" and tower then
        cash += math.floor(tower.spent*.7)
        tower.model:Destroy()
        towers[padId] = nil
        pad:SetAttribute("Kind",0)
        pad:SetAttribute("Level",0)
        pad:SetAttribute("Bond",false)
        updateBonds()
    end
    sync()
end)
Players.PlayerRemoving:Connect(function(player) throttles[player]=nil end)
local accumulator = 0
RunService.Heartbeat:Connect(function(dt)
    accumulator += dt
    if accumulator < .05 then return end
    dt, accumulator = math.min(accumulator,.25), 0
    clock += dt
    if phase ~= "Wave" then return end
    if spawned < queue and clock >= nextSpawn then
        spawnEnemy()
        nextSpawn = clock + math.max(.60,1.22-.075*wave)
    end
    for i=#enemies,1,-1 do
        local enemy = enemies[i]
        if enemy.hp <= 0 then table.remove(enemies,i) continue end
        enemy.distance += enemy.speed * dt * (if enemy.slow>clock then .58 else 1)
        if enemy.distance >= length then
            health = math.max(0,health-enemy.leak)
            enemy.model:Destroy()
            table.remove(enemies,i)
            if health == 0 then phase="Defeat" end
            sync()
            if phase=="Defeat" then return end
        else
            local p,d = positionAt(enemy.distance)
            enemy.model:PivotTo(CFrame.lookAt(p,p+d))
        end
    end
    for _,tower in towers do
        if clock >= tower.ready then fire(tower) end
    end
    if spawned == queue and #enemies == 0 then
        cash += 35+wave*8
        phase = if wave == config.waves then "Victory" else "Build"
        sync()
    end
end)
