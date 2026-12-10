local roster = {
    {name = "Yoru", role = "Swift blade", cost = 70, damage = 8, period = 0.48, range = 18, color = Color3.fromRGB(132, 219, 202)},
    {name = "Solen", role = "Solar splash", cost = 110, damage = 20, period = 1.7, range = 21, color = Color3.fromRGB(255, 180, 105)},
    {name = "Marrow", role = "Slowing ward", cost = 85, damage = 8, period = 0.95, range = 22, color = Color3.fromRGB(195, 160, 255)},
}

local function upgradeCost(kind, level)
    return math.floor(roster[kind].cost * (0.55 + level * 0.3))
end

return {roster = roster, upgradeCost = upgradeCost, waves = 6}
