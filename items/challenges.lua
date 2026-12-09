SMODS.Challenge {
    key = "half_full",
    rules = {
        custom = {
            { id = "smsn_half_full_berry_shop" },
            { id = "smsn_half_full_berry_price", value = 2 },
        },
    },
    jokers = {
        { id = "j_smsn_dieting", eternal = true },
        { id = "j_smsn_bountifuljoker", eternal = true },
    },
    apply = function(self)
        G.GAME.berry_rate = 1
    end,
}

SMODS.Challenge {
    key = "glazed_and_confused",
    jokers = {
        { id = "j_smsn_cassknows", eternal = true },
    },
    vouchers = {
        { id = "v_smsn_sugar_coating" },
    },
}

SMODS.Challenge {
    key = "blend_or_bust",
    rules = {
        custom = {
            { id = "smsn_blend_shop_rate", value = 3 },
            { id = "smsn_picnic_pack_rate", value = 3 },
            { id = "smsn_blend_auto_use" },
            { id = "smsn_blend_empty_loss" },
            { id = "smsn_blend_or_bust_pool" },
        },
    },
    consumeables = {
        { id = "c_smsn_fruitsalad" },
    },
    apply = function(self)
        G.GAME.berry_rate = 3
    end,
}

SMODS.Challenge {
    key = "liquid_assets",
    rules = {
        custom = {
            { id = "smsn_liquid_assets_gold_cards", value = 8 },
            { id = "smsn_no_gold_held_money" },
        },
    },
    jokers = {
        { id = "j_smsn_mouse" },
        { id = "j_smsn_hothoney" },
    },
    apply = function(self)
        G.E_MANAGER:add_event(Event({
            func = function()
                if not G.playing_cards or #G.playing_cards < 8 then return false end

                G.smsn_liquid_candidates = {}
                for _, playing_card in ipairs(G.playing_cards) do
                    G.smsn_liquid_candidates[#G.smsn_liquid_candidates + 1] = playing_card
                end

                for i = 1, 8 do
                    G.smsn_liquid_chosen = pseudorandom_element(
                        G.smsn_liquid_candidates,
                        pseudoseed("smsn_liquid_assets_gold_" .. i)
                    )
                    G.smsn_liquid_chosen:set_ability(G.P_CENTERS.m_gold, nil, true)
                    for j, candidate in ipairs(G.smsn_liquid_candidates) do
                        if candidate == G.smsn_liquid_chosen then
                            table.remove(G.smsn_liquid_candidates, j)
                            break
                        end
                    end
                end
                return true
            end,
        }))
    end,
}

if not SMSN_challenge_hooks_installed then
    SMSN_challenge_hooks_installed = true

    local set_cost_ref = Card.set_cost
    function Card:set_cost(...)
        local original_base_cost = self.base_cost
        if G and G.GAME and G.GAME.modifiers and
            G.GAME.modifiers.smsn_half_full_berry_price and
            self.ability and self.ability.set == "berry" then
            self.base_cost = G.GAME.modifiers.smsn_half_full_berry_price
        end

        local result = set_cost_ref(self, ...)
        self.base_cost = original_base_cost
        return result
    end

    local end_of_round_ref = Card.get_end_of_round_effect
    function Card:get_end_of_round_effect(...)
        local suppress_gold_money = G and G.GAME and G.GAME.modifiers and
            G.GAME.modifiers.smsn_no_gold_held_money and
            self.ability and SMODS.has_enhancement(self, "m_gold")
        local held_dollars = suppress_gold_money and self.ability.h_dollars
        if suppress_gold_money then self.ability.h_dollars = 0 end

        local result = end_of_round_ref(self, ...)
        if suppress_gold_money then self.ability.h_dollars = held_dollars end
        return result
    end

    local play_hand_ref = G.FUNCS.play_cards_from_highlighted
    G.FUNCS.play_cards_from_highlighted = function(e)
        if not (G and G.GAME and G.GAME.modifiers and G.GAME.modifiers.smsn_blend_auto_use) then
            return play_hand_ref(e)
        end

        local usable_berry
        for _, berry in ipairs(G.smsn_tray and G.smsn_tray.cards or {}) do
            if berry:can_use_consumeable() then
                usable_berry = berry
                break
            end
        end

        if not usable_berry and G.GAME.modifiers.smsn_blend_empty_loss then
            stop_use()
            G.CONTROLLER.interrupt.focus = true
            G.STATE = G.STATES.GAME_OVER
            G:save_settings()
            G.FILE_HANDLER.force = true
            G.STATE_COMPLETE = false
            return
        end

        if usable_berry then
            G.FUNCS.use_card({ config = { ref_table = usable_berry, button = "use_card" } })
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.2,
                func = function()
                    if G.CONTROLLER.locks.use then return false end
                    play_hand_ref(e)
                    return true
                end,
            }))
            return
        end

        return play_hand_ref(e)
    end
end