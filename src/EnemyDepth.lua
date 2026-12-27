Initialize.add_hotloadable(function()
    local enemies = {}
    local batchCreateIndex = 1
    local maxBatches = 10
    local outlineImageCache = {}
    local outlineEnemies = {}

    for i=1, maxBatches do
        enemies[i] = {}
    end

    local enemyIndex = 1
    Hook.add_post(gm.constants.instance_create_depth, function(self, other, result, args)
        if result.value.maxhp ~= nil and result.value.team ~= 1 then
            Alarm.add(1, function(inst)
                if Params.sortEnemies then
                    inst.depth = inst.depth - (Util.mixed_hyperbolic(inst.maxhp, 0.001) * 5)
                end
                enemies[batchCreateIndex][enemyIndex] = {
                    inst = inst,
                    batchIndex = batchCreateIndex
                }
                enemyIndex = enemyIndex + 1
                batchCreateIndex = (batchCreateIndex % maxBatches) + 1
            end, result.value)
        end
    end)

    Callback.add(Callback.ON_STAGE_START, function()
        for _, sprite in pairs(outlineImageCache) do
            for _, subimage in pairs(sprite) do
                if gm.sprite_exists(subimage) then
                    gm.sprite_delete(subimage)
                end
            end
        end
        outlineImageCache = {}
        for i=1, maxBatches do
            enemies[i] = {}
        end
        outlineEnemies = {}
    end)

    local currentBatchIndex = 1
    local enemyCollisionList = List.new()
    local function checkObstructed(actorWrapper)
        if Params.alwaysOutline then return true end
        local result = false
        local actor = actorWrapper.inst
        
        local width = gm.sprite_get_width(actor.sprite_index) / 4
        local height = gm.sprite_get_height(actor.sprite_index) / 4
        actor:collision_rectangle_list(actor.x - width, actor.y - height, actor.x + width, actor.y + height, gm.constants.pEnemyClassic, false, true, enemyCollisionList, false)
        for _, v in ipairs(enemyCollisionList) do
            if v.depth < actor.depth and v.team ~= 1 then
                result = true
                break
            end
        end
        enemyCollisionList:clear()
        return result
    end

    local spriteGenSurface = -1
    local function cache_outline(actor)
        local spriteIndex = actor.sprite_index
        local imageIndex = actor.image_index

        outlineImageCache[spriteIndex] = outlineImageCache[spriteIndex] or {}
        if outlineImageCache[spriteIndex][imageIndex] ~= nil then return outlineImageCache[spriteIndex][imageIndex] end

        local spriteWidth = gm.sprite_get_width(spriteIndex)
        local spriteHeight = gm.sprite_get_height(spriteIndex)
        local xOffset = gm.sprite_get_xoffset(spriteIndex)
        local yOffset = gm.sprite_get_yoffset(spriteIndex)

        if not Util.bool(gm.surface_exists(spriteGenSurface)) then
            spriteGenSurface = gm.surface_create(500, 500)
        end
        gm.surface_set_target(spriteGenSurface)
        gm.draw_clear_alpha(Color.BLACK, 0)
        gm.gpu_set_blendmode(0)

        gm.draw_sprite_ext(spriteIndex, imageIndex, xOffset, yOffset + 1, 1, 1, 0, Color.WHITE, 1);
        gm.draw_sprite_ext(spriteIndex, imageIndex, xOffset + 2, yOffset + 1, 1, 1, 0, Color.WHITE, 1);
        gm.draw_sprite_ext(spriteIndex, imageIndex, xOffset + 1, yOffset, 1, 1, 0, Color.WHITE, 1);
        gm.draw_sprite_ext(spriteIndex, imageIndex, xOffset + 1, yOffset + 2, 1, 1, 0, Color.WHITE, 1);

        gm.gpu_set_blendmode(3)
        gm.draw_sprite_ext(spriteIndex, imageIndex, xOffset + 1, yOffset + 1, 1, 1, 0, Color.WHITE, 1);

        gm.gpu_set_blendmode_ext(7, 8);
        gm.gpu_set_colorwriteenable(1, 1, 1, 0);
        gm.gpu_set_fog(1, Color.WHITE, 0, 0);
        gm.draw_rectangle(0, 0, 500, 500, false)

        gm.gpu_set_blendmode(0)
        gm.gpu_set_colorwriteenable(1, 1, 1, 1);
        gm.gpu_set_fog(0, Color.BLACK, 0, 0);

        outlineImageCache[spriteIndex][imageIndex] = gm.sprite_create_from_surface(spriteGenSurface, 0, 0, spriteWidth + 100, spriteHeight + 100, false, false, gm.sprite_get_xoffset(spriteIndex) + 1, gm.sprite_get_yoffset(spriteIndex) + 1)
        gm.surface_reset_target()
        return outlineImageCache[spriteIndex][imageIndex]
    end

    
    Callback.add(Callback.POST_HUD_DRAW, function()
        if Global.pause then return end
        if not Params.enemyOutlines then return end

        currentBatchIndex = (currentBatchIndex % maxBatches) + 1
        if enemies[currentBatchIndex] then
            for k, actorWrapper in pairs(enemies[currentBatchIndex]) do
                local actor = actorWrapper.inst
                local rectx1 = Global.___view_l_x - 32;
                local recty1 = Global.___view_l_y - 32;
                local rectx2 = Global.___view_l_x2 + 32;
                local recty2 = Global.___view_l_y2 + 32;
                
                if actor and Instance.exists(actor) and actor.name then --literally idk, ghost instances can appear on some profiles I guess
                    if Util.bool(actor.visible) and gm.point_in_rectangle(actor.ghost_x, actor.ghost_y, rectx1, recty1, rectx2, recty2) and checkObstructed(actorWrapper) then
                        outlineEnemies[k] = actor
                    else
                        outlineEnemies[k] = nil
                    end
                else
                    outlineEnemies[k] = nil
                    enemies[currentBatchIndex][k] = nil
                end
            end
        end
        
        for _, actor in pairs(outlineEnemies) do
            gm.draw_sprite_ext(cache_outline(actor), 0, actor.ghost_x, actor.ghost_y, actor.image_xscale, actor.image_yscale, actor.image_angle, Color.WHITE, 1);
        end
    end)
end)
