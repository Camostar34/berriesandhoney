-- tags.lua
SMSN_honey_seal_reservations = SMSN_honey_seal_reservations or setmetatable({}, { __mode = "k" })
SMSN_foil_reservations = SMSN_foil_reservations or setmetatable({}, { __mode = "k" })

SMODS.Tag {
    key = "prize_bubble",
    atlas = "tags",
    pos = { x = 3, y = 0 },
    config = { type = "shop_start" },
    discovered = true,
    no_collection = true,
    in_pool = function() return false end,

    apply = function(self, tag, context)
        if context.type ~= "shop_start" then return end

        local lock = tag.ID
        G.CONTROLLER.locks[lock] = true
        tag:yep(localize("k_smsn_prize_bubble_ex"), G.C.DARK_EDITION, function()
            local pack = Card(
                G.play.T.x + G.play.T.w / 2 - G.CARD_W * 1.27 / 2,
                G.play.T.y + G.play.T.h / 2 - G.CARD_H * 1.27 / 2,
                G.CARD_W * 1.27,
                G.CARD_H * 1.27,
                G.P_CARDS.empty,
                G.P_CENTERS.p_smsn_prize_bubble,
                { bypass_discovery_center = true, bypass_discovery_ui = true }
            )
            SMSN_prepare_prize_bubble(pack)
            pack.cost = 0
            pack.from_tag = true
            G.FUNCS.use_card({ config = { ref_table = pack } })
            pack:start_materialize()
            G.CONTROLLER.locks[lock] = nil
            return true
        end)
        tag.triggered = true
        return true
    end,
}

SMODS.Tag {
    key = "recipe_pack",
    atlas = "tags",
    pos = { x = 3, y = 0 },
    config = { type = "shop_start" },
    discovered = true,
    no_collection = true,
    in_pool = function() return false end,

    apply = function(self, tag, context)
        if context.type ~= "shop_start" then return end

        local lock = tag.ID
        G.CONTROLLER.locks[lock] = true
        tag:yep(localize("k_smsn_recipe_pack"), G.C.SECONDARY_SET.Recipe, function()
            local pack = Card(
                G.play.T.x + G.play.T.w / 2 - G.CARD_W * 1.27 / 2,
                G.play.T.y + G.play.T.h / 2 - G.CARD_H * 1.27 / 2,
                G.CARD_W * 1.27,
                G.CARD_H * 1.27,
                G.P_CARDS.empty,
                G.P_CENTERS.p_smsn_recipe_normal_1,
                { bypass_discovery_center = true, bypass_discovery_ui = true }
            )
            pack.cost = 0
            pack.from_tag = true
            G.FUNCS.use_card({ config = { ref_table = pack } })
            pack:start_materialize()
            G.CONTROLLER.locks[lock] = nil
            return true
        end)
        tag.triggered = true
        return true
    end,
}

SMODS.Tag {
    key = "honey_seal",
    atlas = "tags",
    pos = { x = 0, y = 0 },
    discovered = true,
    in_pool = function() return false end,

    apply = function(self, tag, context)
        if context.type ~= "smsn_cards_drawn" or not G.hand then return end

        G.smsn_tag_eligible = {}
        for _, playing_card in ipairs(G.hand.cards) do
            if not playing_card.seal and not SMSN_honey_seal_reservations[playing_card] then
                G.smsn_tag_eligible[#G.smsn_tag_eligible + 1] = playing_card
            end
        end
        if #G.smsn_tag_eligible == 0 then return end

        local target = pseudorandom_element(
            G.smsn_tag_eligible,
            pseudoseed("smsn_honey_seal_" .. tostring(tag.tally or tag.ID))
        )
        SMSN_honey_seal_reservations[target] = true

        tag:yep(localize("gold_seal", "labels"), G.C.GOLD, function()
            SMSN_honey_seal_reservations[target] = nil
            target:set_seal("Gold", nil, true)
            target:juice_up(0.3, 0.5)
            return true
        end)
        tag.triggered = true
        return true
    end,
}

SMODS.Tag {
    key = "souvenir",
    atlas = "tags",
    pos = { x = 2, y = 0 },
    pools = { rambley = true },
    discovered = true,

    in_pool = function()
        if not (G and G.GAME and G.smsn_tray) then return false end
        return G.smsn_tray.config.card_limit - (#G.smsn_tray.cards + (G.GAME.smsn_berry_buffer or 0)) >= 3
    end,

    apply = function(self, tag, context)
        if context.type ~= "immediate" or not (G and G.GAME and G.smsn_tray) then return end
        if G.smsn_tray.config.card_limit - (#G.smsn_tray.cards + (G.GAME.smsn_berry_buffer or 0)) < 3 then return end

        tag:yep(localize("k_smsn_souvenir_ex"), G.C.DARK_EDITION, function()
            SMSN_create_rambleberries(3, "smsn_souvenir_tag")
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("souvenir", true)
            end
            return true
        end)
        tag.triggered = true
        return true
    end,
}

SMODS.Tag {
    key = "foil",
    atlas = "tags",
    pos = { x = 1, y = 0 },
    discovered = true,
    no_collection = true,
    in_pool = function() return false end,

    apply = function(self, tag, context)
        if context.type ~= "smsn_cards_drawn" or not G.hand then return end

        G.smsn_tag_eligible = {}
        for _, playing_card in ipairs(G.hand.cards) do
            if not playing_card.edition and not SMSN_foil_reservations[playing_card] then
                G.smsn_tag_eligible[#G.smsn_tag_eligible + 1] = playing_card
            end
        end
        if #G.smsn_tag_eligible == 0 then return end

        local target = pseudorandom_element(
            G.smsn_tag_eligible,
            pseudoseed("smsn_foil_" .. tostring(tag.tally or tag.ID))
        )
        SMSN_foil_reservations[target] = true

        tag:yep(localize("k_smsn_foil_ex"), G.C.DARK_EDITION, function()
            SMSN_foil_reservations[target] = nil
            target:set_edition({ foil = true }, true, true)
            target:juice_up(0.3, 0.5)
            return true
        end)
        tag.triggered = true
        return true
    end,
}