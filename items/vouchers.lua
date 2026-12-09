-- vouchers.lua
SMSN_GOLD_BASE_H_DOLLARS = G.P_CENTERS.m_gold.config.h_dollars or 0

local function smsn_set_rambleberry_shop_rate(rate)
    G.E_MANAGER:add_event(Event({
        func = function()
            G.GAME.rambleberryshop_rate = rate
            return true
        end,
    }))
end

local function smsn_actual_gold_card(playing_card)
    return playing_card and playing_card.config and playing_card.config.center == G.P_CENTERS.m_gold
end

function SMSN_gold_voucher_value()
    return (SMODS.find_card and next(SMODS.find_card("j_smsn_meadbarrel")) ~= nil) and 2 or 1
end

local function smsn_sync_gold_center_value()
    G.P_CENTERS.m_gold.config.h_dollars = SMSN_GOLD_BASE_H_DOLLARS +
        ((G.GAME and G.GAME.smsn_gold_voucher_h_dollars) or 0)
end

local function smsn_redeem_gold_value_voucher()
    G.smsn_gv_amt = SMSN_gold_voucher_value()
    G.GAME.smsn_gold_voucher_h_dollars = (G.GAME.smsn_gold_voucher_h_dollars or 0) + G.smsn_gv_amt
    smsn_sync_gold_center_value()

    for _, playing_card in ipairs(G.playing_cards or {}) do
        if smsn_actual_gold_card(playing_card) then
            playing_card.ability.h_dollars = (playing_card.ability.h_dollars or 0) + G.smsn_gv_amt
        end
    end
end

local function smsn_gold_card_in_deck()
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if smsn_actual_gold_card(playing_card) then return true end
    end
    return false
end

function SMSN_apply_starting_voucher(key)
    if G.GAME.used_vouchers[key] then return end
    G.GAME.used_vouchers[key] = true
    G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
    G.E_MANAGER:add_event(Event({
        func = function()
            Card.apply_to_run(nil, G.P_CENTERS[key])
            return true
        end,
    }))
end

if not SMSN_voucher_hooks_installed then
    SMSN_voucher_hooks_installed = true

    local smsn_gold_voucher_reset_ref = SMODS.current_mod.reset_game_globals
    function SMODS.current_mod.reset_game_globals(run_start)
        if smsn_gold_voucher_reset_ref then smsn_gold_voucher_reset_ref(run_start) end
        if run_start then smsn_sync_gold_center_value() end
    end

    local smsn_gold_voucher_start_run_ref = Game.start_run
    function Game:start_run(args)
        args = args or {}
        if not args.savetext then
            G.P_CENTERS.m_gold.config.h_dollars = SMSN_GOLD_BASE_H_DOLLARS
        end
        local result = smsn_gold_voucher_start_run_ref(self, args)
        smsn_sync_gold_center_value()
        return result
    end
end

SMODS.Voucher {
    key = "park_ticket",
    atlas = "item",
    pos = { x = 0, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    config = { extra = { shop_slots = 1, shop_weight = 1, picnic_weight = 0.5 } },
    loc_vars = function(self, info_queue, card)
        return {
            key = not (SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled())
                and "v_smsn_park_ticket_informative" or nil,
            vars = {
                (card and card.ability and card.ability.extra or self.config.extra).shop_slots,
                (card and card.ability and card.ability.extra or self.config.extra).shop_weight,
                (card and card.ability and card.ability.extra or self.config.extra).picnic_weight,
            },
        }
    end,
    redeem = function(self, card)
        G.smsn_pt_extra = card and card.ability and card.ability.extra or self.config.extra
        G.smsn_pt_has_rambley = SMODS.find_card and next(SMODS.find_card("j_smsn_legendaryrambley")) ~= nil
        if SMSN_enable_rambley_background then SMSN_enable_rambley_background() end
        if G.smsn_pt_has_rambley then
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    if SMSN_rambley_companion_event then
                        SMSN_rambley_companion_event("ticket_legendary", true)
                    end
                    return true
                end,
            }))
        elseif SMSN_rambley_companion_introduction then
            SMSN_rambley_companion_introduction()
        end
        local slots = G.smsn_pt_extra.shop_slots
        G.E_MANAGER:add_event(Event({
            func = function()
                change_shop_size(slots)
                return true
            end,
        }))
        smsn_set_rambleberry_shop_rate(G.smsn_pt_extra.shop_weight)
    end,
}

SMODS.Voucher {
    key = "wax_cells",
    atlas = "item",
    pos = { x = 2, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    config = { extra = { h_dollars = 1 } },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { SMSN_gold_voucher_value() } }
    end,
    in_pool = function(self, args) return smsn_gold_card_in_deck() end,
    redeem = smsn_redeem_gold_value_voucher,
}

SMODS.Voucher {
    key = "royal_honeycomb",
    atlas = "item",
    pos = { x = 2, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    requires = { "v_smsn_wax_cells" },
    config = { extra = { h_dollars = 1 } },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { SMSN_gold_voucher_value() } }
    end,
    in_pool = function(self, args) return smsn_gold_card_in_deck() end,
    redeem = smsn_redeem_gold_value_voucher,
}

SMODS.Voucher {
    key = "season_pass",
    atlas = "item",
    pos = { x = 1, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    requires = { "v_smsn_park_ticket" },
    config = { extra = { shop_weight = 2, picnic_choices = 1, picnic_weight = 0.5 } },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                (card and card.ability and card.ability.extra or self.config.extra).shop_weight,
                (card and card.ability and card.ability.extra or self.config.extra).picnic_choices,
                (card and card.ability and card.ability.extra or self.config.extra).picnic_weight,
            },
        }
    end,
    redeem = function(self, card)
        smsn_set_rambleberry_shop_rate((card and card.ability and card.ability.extra or self.config.extra).shop_weight)
        if SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("season_pass", true)
        end
    end,
}

SMODS.Voucher {
    key = "seed_packet",
    atlas = "jokers",
    pos = { x = 2, y = 1 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    config = { extra = { hands = 4, hands_played = 0 } },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                (card and card.ability and card.ability.extra or self.config.extra).hands,
                (card and card.ability and card.ability.extra or self.config.extra).hands_played,
            },
        }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            card.ability.extra.hands_played = card.ability.extra.hands_played + 1
            if card.ability.extra.hands_played < card.ability.extra.hands then return end
            card.ability.extra.hands_played = 0

            if SMSN_has_berry_space() then
                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        SMSN_create_random_berry("seed_packet", nil, true)
                        G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                        play_sound("polychrome1", 1.2 + math.random() * 0.1, 0.8)
                        card:juice_up(0.3, 0.4)
                        return true
                    end,
                }))
                return { message = localize("k_plus_berry") }
            end
        end
    end,
}

SMODS.Voucher {
    key = "twisted_garden",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    requires = { "v_smsn_seed_packet" },
    config = { extra = { odds = 2 } },
    loc_vars = function(self, info_queue, card)
        G.smsn_tg_num, G.smsn_tg_den = SMODS.get_probability_vars(
            card or self,
            1,
            (card and card.ability and card.ability.extra or self.config.extra).odds,
            "smsn_twisted_garden"
        )
        info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        return { vars = { G.smsn_tg_num, G.smsn_tg_den } }
    end,
}

SMODS.Voucher {
    key = "sugar_coating",
    atlas = "jokers",
    pos = { x = 6, y = 10 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    calculate = function(self, card, context)
        if context.setting_blind then
            G.GAME.current_round.smsn_sugar_coating_used = false
        elseif context.individual and context.cardarea == G.play and context.other_card
            and not context.other_card.debuff and not context.other_card.edition
            and not G.GAME.current_round.smsn_sugar_coating_used then
            local coated_card = context.other_card
            G.GAME.current_round.smsn_sugar_coating_used = true
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    if not coated_card.edition then
                        smsn_apply_random_glaze(coated_card)
                        coated_card:juice_up(0.3, 0.3)
                        card_eval_status_text(coated_card, "extra", nil, nil, nil, {
                            message = localize("k_m_smsn_glazed_ex"),
                            colour = G.C.DARK_EDITION,
                        })
                    end
                    return true
                end,
            }))
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Voucher {
    key = "lay_it_on_thick",
    atlas = "jokers",
    pos = { x = 0, y = 11 },
    cost = 10,
    unlocked = true,
    discovered = true,
    available = true,
    requires = { "v_smsn_sugar_coating" },
    config = { extra = { odds = 4 } },
    loc_vars = function(self, info_queue, card)
        G.smsn_lt_num, G.smsn_lt_den = SMODS.get_probability_vars(
            card or self,
            1,
            (card and card.ability and card.ability.extra or self.config.extra).odds,
            "smsn_lay_it_on_thick"
        )
        return { vars = { G.smsn_lt_num, G.smsn_lt_den } }
    end,
    credits = { code = "ghost" },
}