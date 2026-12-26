local toml = TOML.new()
Params = toml:read()
if not Params then
    Params = {
        disableGold = true,
        sortEnemies = true,
        enemyOutlines = true,
        alwaysOutline = false
    }
    toml:write(Params)
end

local Config = ModOptions.new()

local disableGold = Config:add_checkbox("disableGold")
disableGold:add_getter(function()
    return Params.disableGold
end)
disableGold:add_setter(function(value)
    Params.disableGold = value
    toml:write(Params)
end)

local sortEnemies = Config:add_checkbox("sortEnemies")
sortEnemies:add_getter(function()
    return Params.sortEnemies
end)
sortEnemies:add_setter(function(value)
    Params.sortEnemies = value
    toml:write(Params)
end)

local enemyOutlines = Config:add_checkbox("enemyOutlines")
enemyOutlines:add_getter(function()
    return Params.enemyOutlines
end)
enemyOutlines:add_setter(function(value)
    Params.enemyOutlines = value
    toml:write(Params)
end)

local alwaysOutline = Config:add_checkbox("alwaysOutline")
alwaysOutline:add_getter(function()
    return Params.alwaysOutline
end)
alwaysOutline:add_setter(function(value)
    Params.alwaysOutline = value
    toml:write(Params)
end)
