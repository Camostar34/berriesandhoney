-- Guest Jokers

SMODS.Joker {
    key = "gordon",
    attributes = { "xmult", "suit", "diamonds", "spades" },
    name = "Gordon",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 4, y = 0 },
    pools = { guest = true, smsn_sticky = true },
    config = { extra = { multbonus = 2 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.multbonus } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            local hearts, spades, diamonds, clubs = 0, 0, 0, 0
            for _, scoring_card in ipairs(context.scoring_hand) do
                if scoring_card.ability.name ~= 'Wild Card' then
                    if scoring_card:is_suit('Hearts') then hearts = hearts + 1 end
                    if scoring_card:is_suit('Diamonds') then diamonds = diamonds + 1 end
                    if scoring_card:is_suit('Spades') then spades = spades + 1 end
                    if scoring_card:is_suit('Clubs') then clubs = clubs + 1 end
                end
            end
            for _, scoring_card in ipairs(context.scoring_hand) do
                if scoring_card.ability.name == 'Wild Card' then
                    if diamonds == 0 then
                        diamonds = diamonds + 1
                    else
                        spades = spades + 1
                    end
                end
            end

            if hearts == 0 and clubs == 0 and diamonds > 0 and spades > 0 then
                return {
                    card = card,
                    xmult = card.ability.extra.multbonus,
                }
            end
        end
    end,
    credits = { character = "Kidma64 / Shinysilversins" },
}

SMODS.Joker {
    key = "puddinhg",
    attributes = { "economy", "consumable", "scaling" },
    name = "Puddinhg",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 7, y = 1 },
    pools = { guest = true, smsn_berry_themed = true },
    config = { extra = { payout = 3 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.payout, card.ability.extra.payout * (G.GAME.strawberries_used or 0) } }
    end,

    calc_dollar_bonus = function(self, card)
        if G.GAME.strawberries_used and G.GAME.strawberries_used > 0 then
            return G.GAME.strawberries_used * card.ability.extra.payout
        end
    end,
    credits = { character = "puddinhgexists" },
}

SMODS.Joker {
    key = "sappy",
    attributes = { "suit", "diamonds", "seals", "hand_size" },
    name = "Sappy",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 2, y = 4 },
    pools = { guest = true, smsn_sticky = true },
    config = { extra = { draw_bonus = 0 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local rare_vars = SMSN_rare_joker_loc_vars(card)
        if rare_vars then return rare_vars end
        info_queue[#info_queue + 1] = G.P_SEALS.Gold
        return {}
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play
            and (context.other_card:is_suit("Diamonds") or context.other_card.seal == "Gold")
            and not context.blueprint then
            card.ability.extra.draw_bonus = card.ability.extra.draw_bonus + 1
        end

        if context.hand_drawn and card.ability.extra.draw_bonus > 0 then
            local juicer = context.blueprint_card or card
            local count = card.ability.extra.draw_bonus
            card.ability.extra.draw_bonus = 0
            G.E_MANAGER:add_event(Event({
                func = function()
                    juicer:juice_up()
                    for i = 1, count do
                        draw_card(G.deck, G.hand, i * 100 / count, 'up', true)
                    end
                    return true
                end,
            }))
        end
    end,
    credits = { character = "sappy", idea = "sappy", code = "ghost" },
}

SMODS.Joker {
    key = "ghost",
    attributes = { "generation", "consumable", "hands" },
    name = "Ghost",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 7, y = 11 },
    pools = { guest = true, smsn_berry_themed = true },
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_booberry
        info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_frankenberry
        return {}
    end,

    calculate = function(self, card, context)
        if context.first_hand_drawn then
            juice_card_until(card, function()
                return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES
            end, true)
        end

        if context.before and not context.blueprint and G.GAME.current_round.hands_played == 0
            and #context.scoring_hand < #context.full_hand and SMSN_has_berry_space() then
            G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
            local chosen_key = pseudorandom_element({ "c_smsn_booberry", "c_smsn_frankenberry" }, pseudoseed("smsnghost"))
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card {
                        key = chosen_key,
                        area = G.smsn_tray,
                        key_append = "smsnghost",
                    }
                    G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                    return true
                end,
            }))

            return {
                message = localize("k_plus_berry"),
                colour = G.C.DARK_EDITION,
            }
        end
    end,
    credits = { character = "ghost", code = "ghost" },
}

function smsn_multiply_glaze_values(glaze_extra, mult)
    if not glaze_extra then return glaze_extra end
    for k, v in pairs(glaze_extra) do
        if type(v) == "number" then glaze_extra[k] = v * mult end
    end
    return glaze_extra
end

function smsn_multiply_all_glaze_values(mult)
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if playing_card.edition and G.P_CENTERS[playing_card.edition.key]
            and G.P_CENTERS[playing_card.edition.key].pools
            and G.P_CENTERS[playing_card.edition.key].pools.Glaze then
            playing_card.edition.extra = smsn_multiply_glaze_values(playing_card.edition.extra, mult)
        end
    end
    for _, v in pairs(G.P_CENTERS) do
        if v.pools and v.pools.Glaze and v.config and v.config.extra then
            v.config.extra = smsn_multiply_glaze_values(v.config.extra, mult)
        end
    end
end

SMODS.Joker {
    key = "cassknows",
    attributes = { "editions", "passive", "chips", "xchips", "xmult", "economy" },
    name = "Cassknows",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { guest = true },
    config = { extra = { multiply = 1.5 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.multiply } }
    end,

    add_to_deck = function(self, card, from_debuff)
        smsn_multiply_all_glaze_values(card.ability.extra.multiply)
    end,

    remove_from_deck = function(self, card, from_debuff)
        smsn_multiply_all_glaze_values(1 / card.ability.extra.multiply)
    end,

    credits = { character = "cassknows", code = "ghost" },
}

SMODS.Joker {
    key = "astro",
    attributes = { "mult", "chips" },
    name = "Astro",
    pronouns = "he_him",
    atlas = "jokers",
    pools = { guest = true },
    pos = { x = 7, y = 0 },
    config = { extra = { chips_times = 6 } },
    rarity = 3,
    cost = 10,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local rare_vars = SMSN_rare_joker_loc_vars(card)
        if rare_vars then return rare_vars end
        return { vars = { card.ability.extra.chips_times } }
    end,

    credits = { character = "kirko", idea = "kirko", code = "ghost" },
}

if not SMSN_astro_hook_installed then
    SMSN_astro_hook_installed = true
    local calcindiveffectref = SMODS.calculate_individual_effect
    SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
        if G.jokers and G.jokers.cards and key
            and (key:lower() == "mult" or key:lower() == "mult_mod" or key:lower() == "h_mult") then
            for i, joker in ipairs(G.jokers.cards) do
                if joker == effect.juice_card or joker == effect.message_card or joker == scored_card then
                    local astro = (G.jokers.cards[i - 1] and G.jokers.cards[i - 1].config.center.key == "j_smsn_astro" and G.jokers.cards[i - 1])
                        or (G.jokers.cards[i + 1] and G.jokers.cards[i + 1].config.center.key == "j_smsn_astro" and G.jokers.cards[i + 1])
                    if astro then
                        key = key:lower() == "h_mult" and "h_chips" or "chips"
                        amount = amount * astro.ability.extra.chips_times
                        effect.message = nil
                    end
                    break
                end
            end
        end
        return calcindiveffectref(effect, scored_card, key, amount, from_edition)
    end
end

SMODS.Joker {
    key = "cheese",
    attributes = { "enhancements", "modify_card", "hand_level" },
    name = "Cheese and Jeremy",
    pronouns = "he_him",
    atlas = "jokers",
    pools = { guest = true, smsn_sticky = true },
    enhancement_gate = "m_gold",
    pos = { x = 7, y = 4 },
    config = { extra = { used_this_round = false, levels = 3 } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.levels } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.before and not context.blueprint and not card.ability.extra.used_this_round then
            for _, played_card in ipairs(context.full_hand) do
                if SMODS.has_enhancement(played_card, "m_gold") then
                    card.ability.extra.used_this_round = true
                    played_card:set_ability(G.P_CENTERS.c_base, nil, true)
                    played_card:juice_up()
                    return {
                        level_up = card.ability.extra.levels,
                        message = localize("k_level_up_ex"),
                    }
                end
            end
        end
    end,
    credits = { character = "personthateatcheese", code = "ghost" },
}

SMODS.Joker {
    key = "jadepenguin",
    attributes = { "destroy_card", "mult", "scaling", "position" },
    name = "Jade Penguin",
    pools = { guest = true },
    atlas = "jokers",
    pos = { x = 5, y = 4 },
    soul_pos = { x = 6, y = 4 },
    config = { extra = { mult = 0, ate_this_round = false } },
    rarity = 3,
    cost = 7,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult or 0 } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.ate_this_round = false
        end

        if context.before and not context.blueprint and not card.ability.extra.ate_this_round then
            for _, played_card in ipairs(context.full_hand) do
                if not SMODS.in_scoring(played_card, context.scoring_hand)
                    and not played_card.smsn_jadepenguin_marked_for_death then
                    played_card.smsn_jadepenguin_marked_for_death = true
                    card.ability.extra.ate_this_round = true
                    local _, gained = SMODS.scale_card(card, {
                        ref_value = "mult",
                        scalar_table = { rank_mult = SMODS.has_no_rank(played_card) and 0 or played_card.base.nominal },
                        scalar_value = "rank_mult",
                        no_message = true,
                    })
                    return {
                        message = localize { type = 'variable', key = 'a_mult', vars = { gained } },
                        colour = G.C.MULT,
                    }
                end
            end
        end

        if context.destroy_card and context.destroy_card.smsn_jadepenguin_marked_for_death and not context.blueprint then
            return { remove = true }
        end

        if context.joker_main and (card.ability.extra.mult or 0) > 0 then
            return { mult = card.ability.extra.mult }
        end
    end,
    credits = { character = "JPenguin", code = "ghost" },
}

SMODS.Joker {
    key = "cozy",
    attributes = { "hand_size", "passive" },
    name = "Cozy Fluffer Snugglepaws",
    pronouns = "any_all",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { guest = true },
    config = { extra = { plus_hand_size = 3, minus_selection_limit = 1 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.plus_hand_size, card.ability.extra.minus_selection_limit } }
    end,

    add_to_deck = function(self, card, from_debuff)
        G.hand:change_size(card.ability.extra.plus_hand_size)
        G.hand.config.highlighted_limit = G.hand.config.highlighted_limit - card.ability.extra.minus_selection_limit
        if not G.GAME.before_play_buffer then G.hand:unhighlight_all() end
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.hand:change_size(-card.ability.extra.plus_hand_size)
        G.hand.config.highlighted_limit = G.hand.config.highlighted_limit + card.ability.extra.minus_selection_limit
    end,

    credits = { character = "Reaver of Souls", code = "ghost" },
}

SMODS.Joker {
    key = "meta",
    attributes = { "generation", "planet", "consumable", "enhancements" },
    name = "Meta",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 3, y = 13 },
    pools = { guest = true },
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    calculate = function(self, card, context)
        if context.remove_playing_cards and not context.blueprint then
            for _, removed_card in ipairs(context.removed) do
                if SMODS.has_enhancement(removed_card, "m_smsn_cookie")
                    and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                    local max_played, top_hand = -1, 'High Card'
                    for k, v in pairs(G.GAME.hands) do
                        if v.played > max_played then
                            max_played = v.played
                            top_hand = k
                        end
                    end

                    local planet_key = 'c_pluto'
                    for _, v in pairs(G.P_CENTER_POOLS.Planet) do
                        if v.config.hand_type == top_hand then
                            planet_key = v.key
                            break
                        end
                    end

                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            local planet = create_card('Planet', G.consumeables, nil, nil, nil, nil, planet_key, 'meta')
                            planet:add_to_deck()
                            G.consumeables:emplace(planet)
                            G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                            return true
                        end,
                    }))

                    card_eval_status_text(card, 'extra', nil, nil, nil, {
                        message = localize('k_plus_planet'),
                        colour = G.C.SECONDARY_SET.Planet,
                    })
                end
            end
        end
    end,
    credits = { character = "MetaNite64" },
}

SMODS.Joker {
    key = "ruby",
    attributes = { "chance", "hands", "discard" },
    name = "Ruby",
    pronouns = "it_its",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { guest = true },
    config = { extra = { odds = 2 } },
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local rare_vars = SMSN_rare_joker_loc_vars(card)
        if rare_vars then return rare_vars end
        return { vars = { 1, card.ability.extra.odds } }
    end,

    calculate = function(self, card, context)
        if context.before and pseudorandom("smsn_ruby_hand_refund") < 1 / card.ability.extra.odds then
            ease_hands_played(1)
            return { message = localize("k_smsn_refunded"), colour = G.C.BLUE }
        end

        if context.pre_discard and pseudorandom("smsn_ruby_discard_refund") < 1 / card.ability.extra.odds then
            ease_discard(1)
            return { message = localize("k_smsn_refunded"), colour = G.C.RED }
        end
    end,
    credits = { character = "ruby", code = "ghost" },
}

SMODS.Joker {
    key = "shadow",
    attributes = { "hand_type", "generation", "tarot", "spectral", "consumable", "discard" },
    name = "Shadow Wizard",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 1, y = 14 },
    pools = { guest = true },
    config = { extra = { used_this_round = false } },
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.pre_discard and not context.blueprint
            and not card.ability.extra.used_this_round
            and G.FUNCS.get_poker_hand_info(context.full_hand) == "Three of a Kind"
            and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
            card.ability.extra.used_this_round = true
            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1

            G.E_MANAGER:add_event(Event({
                func = function()
                    local card_key = pseudorandom("shadow_wizard") < 0.85
                        and pseudorandom_element({ "c_smsn_shark", "c_smsn_luckycoin", "c_smsn_feather", "c_smsn_book" }, pseudoseed("sw_tarot"))
                        or pseudorandom_element({ "c_smsn_yharon", "c_smsn_megalodon" }, pseudoseed("sw_spec"))
                    local new_card = create_card("Consumable", G.consumeables, nil, nil, nil, nil, card_key, "shadow")
                    new_card:add_to_deck()
                    G.consumeables:emplace(new_card)
                    G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                    return true
                end,
            }))

            return {
                message = localize("k_plus_tarot"),
                colour = G.C.PURPLE,
                card = card,
            }
        end
    end,
    credits = { art = "octaandfnaf", character = "octaandfnaf" },
}

SMODS.Joker {
    key = "peapod",
    attributes = { "consumable", "chips", "scaling" },
    name = "Pea Pod",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 2, y = 0 },
    pools = { guest = true },
    config = { extra = { added_chips = 15, current_chips = 0 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.added_chips, card.ability.extra.current_chips } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and card.ability.extra.current_chips > 0 then
            return { chips = card.ability.extra.current_chips }
        end

        if context.setting_blind and not context.blueprint and not card.getting_sliced then
            local pool = {}
            for _, consumable in ipairs(G.consumeables.cards) do
                if not consumable.getting_sliced and not consumable.ability.eternal then
                    pool[#pool + 1] = consumable
                end
            end

            local target = #pool > 0 and pseudorandom_element(pool, pseudoseed("peapod"))
            if target then
                target.getting_sliced = true
                SMODS.scale_card(card, {
                    ref_value = "current_chips",
                    scalar_value = "added_chips",
                    no_message = true,
                })
                G.E_MANAGER:add_event(Event({
                    func = function()
                        card:juice_up(0.8, 0.8)
                        target:start_dissolve({ G.C.RED }, nil, 1.6)
                        return true
                    end,
                }))
                return { message = localize("k_smsn_yoink_ex") }
            end
        end
    end,
    credits = { character = "Maridaka", code = "ghost" },
}

SMODS.Joker {
    key = "vega",
    attributes = { "consumable", "tag", "generation" },
    atlas = "jokers",
    pronouns = "they_them",
    pos = { x = 0, y = 0 },
    pools = { guest = true },
    config = { extra = { consumables_used = 0, consumables_needed = 5 } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local rare_vars = SMSN_rare_joker_loc_vars(card)
        if rare_vars then return rare_vars end
        info_queue[#info_queue + 1] = G.P_TAGS.tag_smsn_foil
        return { vars = { card.ability.extra.consumables_needed, card.ability.extra.consumables_used } }
    end,

    calculate = function(self, card, context)
        if context.using_consumeable and not context.blueprint then
            card.ability.extra.consumables_used = card.ability.extra.consumables_used + 1
            if card.ability.extra.consumables_used < card.ability.extra.consumables_needed then return end

            card.ability.extra.consumables_used = 0
            G.E_MANAGER:add_event(Event({
                func = function()
                    add_tag(Tag("tag_smsn_foil"))
                    play_sound("generic1", 0.9 + math.random() * 0.1, 0.8)
                    play_sound("foil1", 1.2, 0.4)
                    return true
                end,
            }))

            return {
                message = localize("k_smsn_plus_tag"),
                colour = G.C.DARK_EDITION,
            }
        end
    end,
    credits = { character = "Vega" },
}
