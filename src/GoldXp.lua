
Initialize.add_hotloadable(function()
    if not Params.disableGold then return end
    local blocklist =   {gm.constants.sEfGold1, gm.constants.sEfGold2, gm.constants.sEfGold3, gm.constants.sEfGold4, gm.constants.sEfGold5, gm.constants.sEfGold6, gm.constants.sEfGold7, gm.constants.sEfGold2,
                        gm.constants.sEfExp, gm.constants.sEfExp2, gm.constants.sEfExp3, gm.constants.sEfExp4}

    local empty = Sprite.new("empty", path.combine("~", "Assets", "empty.png"))
    for _, v in ipairs(blocklist) do
        GM.sprite_assign(v, empty)
    end
end)

