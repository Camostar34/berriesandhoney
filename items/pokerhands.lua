SMODS.PokerHand {
    key = "honeypot",
    chips = 120,
    mult = 12,
    l_chips = 35,
    l_mult = 3,
    visible = false,
    above_hand = "Four of a Kind",
    example = {
        { 'S_A', true, enhancement = 'm_gold' },
        { 'H_Q', true, enhancement = 'm_gold' },
        { 'D_2', true, enhancement = 'm_gold' },
        { 'C_7', true, enhancement = 'm_gold' },
        { 'H_J', true, enhancement = 'm_gold' },
    },

    evaluate = function(parts, hand)
        G.smsn_honeypot_cards = {}
        for _, card in ipairs(hand) do
            if SMODS.has_enhancement(card, 'm_gold') then
                G.smsn_honeypot_cards[#G.smsn_honeypot_cards + 1] = card
            end
        end
        return #G.smsn_honeypot_cards >= (next(SMODS.find_card('j_four_fingers')) and 4 or 5)
            and { G.smsn_honeypot_cards } or {}
    end,
}

SMODS.Consumable {
    set = "Planet",
    key = "honeyhive",
    attributes = { "space", "hand_type", "hand_level" },
    config = { hand_type = "smsn_honeypot", softlock = true },
    pos = { x = 0, y = 0 },
    atlas = "item",
    pools = { mario = true },

    set_card_type_badge = function(self, card, badges)
        badges[#badges + 1] = create_badge(
            localize("k_galaxy"),
            get_type_colour(card.config.center or card.config, card),
            nil,
            1.2
        )
    end,

    process_loc_text = function(self)
        G.localization.descriptions[self.set][self.key] = {
            text = G.localization.descriptions[self.set].c_mercury.text,
        }
    end,

    generate_ui = 0,
    credits = { art = "vega" },
}

local function smsn_indigo_orbit_hand()
    G.smsn_io_best_hand = "High Card"
    G.smsn_io_best_played = -1
    G.smsn_io_best_order = math.huge

    for hand_name, hand in pairs(G.GAME and G.GAME.hands or {}) do
        if (hand.played or 0) > G.smsn_io_best_played
            or ((hand.played or 0) == G.smsn_io_best_played and (hand.order or math.huge) < G.smsn_io_best_order) then
            G.smsn_io_best_hand = hand_name
            G.smsn_io_best_played = hand.played or 0
            G.smsn_io_best_order = hand.order or math.huge
        end
    end

    return G.smsn_io_best_hand
end

local function smsn_indigo_orbit_levels()
    return math.min(4, math.floor(((G.GAME and G.GAME.smsn_berries_used) or 0) / 5))
end

SMODS.Consumable {
    key = "indigo_orbit",
    attributes = { "space", "hand_type", "hand_level", "consumable" },
    set = "Planet",
    atlas = "item",
    pos = { x = 1, y = 0 },
    pools = { rambley = true },
    config = { extra = { berries_per_level = 5, max_levels = 4 } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.berries_per_level,
                card.ability.extra.max_levels,
                smsn_indigo_orbit_levels(),
                localize(G.GAME and smsn_indigo_orbit_hand() or "High Card", "poker_hands"),
                colours = { G.C.SECONDARY_SET.Planet },
            },
        }
    end,

    can_use = function(self, card)
        return G.GAME and smsn_indigo_orbit_levels() > 0
    end,

    use = function(self, card, area, copier)
        SMODS.smart_level_up_hand(copier or card, smsn_indigo_orbit_hand(), false, smsn_indigo_orbit_levels())
        if SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("indigo_orbit", true)
        end
    end,
}

if not SMSN_four_fingers_loc_hooked then
    SMSN_four_fingers_loc_hooked = true
    local prev_process_loc_text = SMODS.current_mod.process_loc_text
    SMODS.current_mod.process_loc_text = function()
        if prev_process_loc_text then prev_process_loc_text() end
        G.localization.descriptions.Joker.j_four_fingers.text[#G.localization.descriptions.Joker.j_four_fingers.text + 1] = ""
        G.localization.descriptions.Joker.j_four_fingers.text[#G.localization.descriptions.Joker.j_four_fingers.text + 1] = "Allows {C:attention}Honeypots{} to be"
        G.localization.descriptions.Joker.j_four_fingers.text[#G.localization.descriptions.Joker.j_four_fingers.text + 1] = "made with {C:attention}4{} Gold cards"
    end
end
