local definitions = JokerDisplay.Definitions

-- Hand-level scoring Jokers
definitions.j_smsn_bash = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
    calc_function = function(card)
        local hand_name = JokerDisplay.evaluate_hand()
        local hand = hand_name ~= "Unknown" and G.GAME.hands[hand_name]
        local expected_plays = next(G.play.cards) and 1 or 0
        card.joker_display_values.chips = hand and hand.played_this_round == expected_plays and
            card.ability.extra.chips or 0
    end,
}

definitions.j_smsn_bountifuljoker = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    calc_function = function(card)
        card.joker_display_values.mult =
            (G.smsn_tray and #G.smsn_tray.cards or 0) * card.ability.extra.mult
    end,
}

definitions.j_smsn_dieting = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
    calc_function = function(card)
        local empty_slots = G.smsn_tray and
            math.max(0, G.smsn_tray.config.card_limit - #G.smsn_tray.cards) or 0
        card.joker_display_values.chips = empty_slots * card.ability.extra.chips_per_slot
    end,
}

definitions.j_smsn_chantilly = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        local types = {}
        local count = 0
        for _, consumable in ipairs(G.consumeables and G.consumeables.cards or {}) do
            if consumable.ability and consumable.ability.set and not types[consumable.ability.set] then
                types[consumable.ability.set] = true
                count = count + 1
            end
        end
        for _, berry in ipairs(G.smsn_tray and G.smsn_tray.cards or {}) do
            if berry.ability and berry.ability.set and not types[berry.ability.set] then
                types[berry.ability.set] = true
                count = count + 1
            end
        end
        card.joker_display_values.x_mult = math.max(1, count)
    end,
}

definitions.j_smsn_hatsukemo = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    calc_function = function(card)
        local hand_name = JokerDisplay.evaluate_hand()
        local hand = hand_name ~= "Unknown" and G.GAME.hands[hand_name]
        card.joker_display_values.mult = hand and hand.level == 1 and card.ability.extra.mult or 0
    end,
}

definitions.j_smsn_keepyapping = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    calc_function = function(card)
        local blind = G.GAME.blind
        card.joker_display_values.mult = blind and blind:get_type() == "Boss" and blind.loc_debuff_text and
            card.ability.extra.multper * #blind.loc_debuff_text or 0
    end,
}

definitions.j_smsn_gordon = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        local hand_name, _, scoring_hand = JokerDisplay.evaluate_hand()
        local suits = { Hearts = 0, Diamonds = 0, Spades = 0, Clubs = 0 }
        if hand_name ~= "Unknown" then
            for _, playing_card in ipairs(scoring_hand) do
                if playing_card.ability.name ~= "Wild Card" then
                    for suit in pairs(suits) do
                        if playing_card:is_suit(suit) then suits[suit] = suits[suit] + 1 end
                    end
                end
            end
            for _, playing_card in ipairs(scoring_hand) do
                if playing_card.ability.name == "Wild Card" then
                    if playing_card:is_suit("Spades") and suits.Hearts == 0 then
                        suits.Spades = suits.Spades + 1
                    elseif playing_card:is_suit("Diamonds") and suits.Diamonds == 0 then
                        suits.Diamonds = suits.Diamonds + 1
                    end
                end
            end
        end
        card.joker_display_values.x_mult = suits.Hearts == 0 and suits.Clubs == 0 and
            suits.Diamonds > 0 and suits.Spades > 0 and card.ability.extra.multbonus or 1
    end,
}

-- Stored scoring values
definitions.j_smsn_bearclaws = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "current_xmult", retrigger_type = "exp" },
            },
        },
    },
}

definitions.j_smsn_beebear = {
    text = {
        { text = "+" },
        { ref_table = "card.ability.extra", ref_value = "current_mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
}

definitions.j_smsn_cappuchino = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
}

definitions.j_smsn_cherrybomb = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "xmult", retrigger_type = "exp" },
            },
        },
    },
    extra = {
        {
            { text = "(" },
            { ref_table = "card.joker_display_values", ref_value = "odds" },
            { text = ")" },
        },
    },
    extra_config = { colour = G.C.GREEN, scale = 0.3 },
    calc_function = function(card)
        local numerator, denominator = SMODS.get_probability_vars(
            card, 1, card.ability.extra.odds, "cherrybomb"
        )
        card.joker_display_values.odds = localize {
            type = "variable", key = "jdis_odds", vars = { numerator, denominator },
        }
    end,
}

definitions.j_smsn_cookiemonster = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "current_xchips", retrigger_type = "exp" },
            },
            border_colour = G.C.CHIPS,
        },
    },
}

definitions.j_smsn_femtanyl = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        local rerolls = G.GAME.round_scores and G.GAME.round_scores.times_rerolled and
            G.GAME.round_scores.times_rerolled.amt or 0
        card.joker_display_values.x_mult = card.ability.extra.addxmult * rerolls + 1
    end,
}

definitions.j_smsn_jadepenguin = {
    text = {
        { text = "+" },
        { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
}

definitions.j_smsn_littlelad = {
    text = {
        { text = "+", colour = G.C.CHIPS },
        { ref_table = "card.ability.extra", ref_value = "bonus_chips", colour = G.C.CHIPS, retrigger_type = "mult" },
        { text = " +", colour = G.C.MULT },
        { ref_table = "card.ability.extra", ref_value = "bonus_mult", colour = G.C.MULT, retrigger_type = "mult" },
    },
    extra = {
        {
            {
                border_nodes = {
                    { text = "X" },
                    { ref_table = "card.ability.extra", ref_value = "bonus_xchips", retrigger_type = "exp" },
                },
                border_colour = G.C.CHIPS,
            },
            {
                border_nodes = {
                    { text = "X" },
                    { ref_table = "card.ability.extra", ref_value = "bonus_xmult", retrigger_type = "exp" },
                },
            },
        },
    },
}

definitions.j_smsn_meltingpot = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "xmult", retrigger_type = "exp" },
            },
        },
    },
}

definitions.j_smsn_mycom = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        card.joker_display_values.x_mult = card.ability.extra.xmultbonus * card.ability.extra.counter + 1
    end,
}

definitions.j_smsn_peapod = {
    text = {
        { text = "+" },
        { ref_table = "card.ability.extra", ref_value = "current_chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
}

definitions.j_smsn_pepperjelly = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        card.joker_display_values.x_mult = 1 +
            (G.smsn_tray and #G.smsn_tray.cards or 0) * card.ability.extra.xmult_per_berry
    end,
}

definitions.j_smsn_pooh = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "current_xmult", retrigger_type = "exp" },
            },
        },
    },
}

definitions.j_smsn_strabby = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.ability.extra", ref_value = "current_xmult", retrigger_type = "exp" },
            },
        },
    },
}

definitions.j_smsn_uncrustable = {
    text = {
        { text = "+" },
        { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
}

definitions.j_smsn_already_in_x = {
    text = {
        { text = "+" },
        { ref_table = "card.ability.extra", ref_value = "chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
}

definitions.j_smsn_legendaryrambley = {
    text = {
        { ref_table = "card.ability.extra", ref_value = "current_balance" },
        { text = "%" },
    },
    text_config = { colour = G.C.PURPLE },
}

-- Per-card and held-in-hand scoring Jokers
definitions.j_smsn_apiary = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    calc_function = function(card)
        local gold_cards = 0
        for _, playing_card in ipairs(G.playing_cards or {}) do
            if playing_card.config.center == G.P_CENTERS.m_gold then
                gold_cards = gold_cards + 1
            end
        end
        local _, _, scoring_hand = JokerDisplay.evaluate_hand()
        local triggers = 0
        for _, playing_card in ipairs(scoring_hand or {}) do
            triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, scoring_hand)
        end
        card.joker_display_values.mult = math.floor(gold_cards / card.ability.extra.gold_cards) *
            card.ability.extra.mult * triggers
    end,
}

definitions.j_smsn_crystalized = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
    calc_function = function(card)
        local hand_name, _, scoring_hand = JokerDisplay.evaluate_hand()
        local triggers = 0
        if hand_name ~= "Unknown" then
            for _, playing_card in ipairs(scoring_hand) do
                if playing_card.config.center == G.P_CENTERS.m_gold then
                    triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, scoring_hand)
                end
            end
        end
        card.joker_display_values.chips = math.max(0, G.GAME.dollars or 0) *
            card.ability.extra.chips_per_dollar * triggers
    end,
}

definitions.j_smsn_honeycombtoffee = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    extra = {
        {
            { text = "(" },
            { ref_table = "card.joker_display_values", ref_value = "odds" },
            { text = ")" },
        },
    },
    extra_config = { colour = G.C.GREEN, scale = 0.3 },
    calc_function = function(card)
        local hand_name, _, scoring_hand = JokerDisplay.evaluate_hand()
        local triggers = 0
        if hand_name ~= "Unknown" then
            for _, playing_card in ipairs(scoring_hand) do
                if playing_card.config.center == G.P_CENTERS.m_gold then
                    triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, scoring_hand)
                end
            end
        end
        card.joker_display_values.x_mult = card.ability.extra.xmult ^ triggers
        local numerator, denominator = SMODS.get_probability_vars(
            card, 1, card.ability.extra.odds, "smsn_honeycombtoffee_break"
        )
        card.joker_display_values.odds = localize {
            type = "variable", key = "jdis_odds", vars = { numerator, denominator },
        }
    end,
}

definitions.j_smsn_honeybutterchips = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_chips", retrigger_type = "exp" },
            },
            border_colour = G.C.CHIPS,
        },
    },
    calc_function = function(card)
        local hand_name, _, scoring_hand = JokerDisplay.evaluate_hand()
        card.joker_display_values.x_chips = 1
        if hand_name ~= "Unknown" then
            for _, playing_card in ipairs(scoring_hand) do
                if SMODS.has_enhancement(playing_card, "m_gold") then
                    card.joker_display_values.x_chips = card.ability.extra.bonus ^
                        JokerDisplay.calculate_card_triggers(playing_card, scoring_hand)
                    break
                end
            end
        end
    end,
}

definitions.j_smsn_mintjams = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    extra = {
        {
            { text = "(" },
            { ref_table = "card.ability.extra", ref_value = "berries_created" },
            { text = "/" },
            { ref_table = "card.ability.extra", ref_value = "berries_needed" },
            { text = ")" },
        },
    },
    extra_config = { colour = G.C.UI.TEXT_INACTIVE, scale = 0.3 },
    calc_function = function(card)
        local hand_name, _, scoring_hand = JokerDisplay.evaluate_hand()
        local triggers = 0
        if hand_name ~= "Unknown" and not card.ability.extra.eaten then
            for _, playing_card in ipairs(scoring_hand) do
                if next(SMODS.get_enhancements(playing_card) or {}) == nil then
                    triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, scoring_hand)
                end
            end
        end
        card.joker_display_values.mult = card.ability.extra.mult * triggers
    end,
}

definitions.j_smsn_clubsandwich = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.CHIPS },
    calc_function = function(card)
        local playing_hand = next(G.play.cards)
        local triggers = 0
        for _, playing_card in ipairs(G.hand and G.hand.cards or {}) do
            if (playing_hand or not playing_card.highlighted) and playing_card:is_suit("Clubs") then
                triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
            end
        end
        card.joker_display_values.chips = card.ability.extra.bonus * triggers
    end,
}

definitions.j_smsn_grilledcheese = {
    text = {
        { text = "+" },
        { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.MULT },
    calc_function = function(card)
        local playing_hand = next(G.play.cards)
        local triggers = 0
        for _, playing_card in ipairs(G.hand and G.hand.cards or {}) do
            if (playing_hand or not playing_card.highlighted) and playing_card:is_suit("Spades") then
                triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
            end
        end
        card.joker_display_values.mult = card.ability.extra.bonus * triggers
    end,
}

definitions.j_smsn_ruben = {
    text = {
        {
            border_nodes = {
                { text = "X" },
                { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" },
            },
        },
    },
    calc_function = function(card)
        local playing_hand = next(G.play.cards)
        local triggers = 0
        for _, playing_card in ipairs(G.hand and G.hand.cards or {}) do
            if (playing_hand or not playing_card.highlighted) and playing_card:is_suit("Hearts") then
                triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
            end
        end
        card.joker_display_values.x_mult = card.ability.extra.bonus ^ triggers
    end,
}

definitions.j_smsn_tamago = {
    text = {
        { text = "+$" },
        { ref_table = "card.joker_display_values", ref_value = "dollars", retrigger_type = "mult" },
    },
    text_config = { colour = G.C.GOLD },
    calc_function = function(card)
        local playing_hand = next(G.play.cards)
        local triggers = 0
        for _, playing_card in ipairs(G.hand and G.hand.cards or {}) do
            if (playing_hand or not playing_card.highlighted) and playing_card:is_suit("Diamonds") then
                triggers = triggers + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
            end
        end
        card.joker_display_values.dollars = card.ability.extra.bonus * triggers
    end,
}

-- End-of-round money
definitions.j_smsn_workerbee = {
    text = {
        { text = "+$" },
        { ref_table = "card.joker_display_values", ref_value = "dollars" },
    },
    text_config = { colour = G.C.GOLD },
    reminder_text = {
        { ref_table = "card.joker_display_values", ref_value = "round_text" },
    },
    calc_function = function(card)
        local sixes = 0
        for _, playing_card in ipairs(G.hand and G.hand.cards or {}) do
            if playing_card:get_id() == 6 and not playing_card.debuff then sixes = sixes + 1 end
        end
        card.joker_display_values.dollars = sixes * card.ability.extra.dollars
        card.joker_display_values.round_text = "(" .. localize("k_round") .. ")"
    end,
}

definitions.j_smsn_hamtaro = {
    text = {
        { text = "+$" },
        { ref_table = "card.joker_display_values", ref_value = "dollars" },
    },
    text_config = { colour = G.C.GOLD },
    reminder_text = {
        { ref_table = "card.joker_display_values", ref_value = "round_text" },
    },
    calc_function = function(card)
        card.joker_display_values.dollars =
            card.ability.extra.money * #(G.hand and G.hand.cards or {})
        card.joker_display_values.round_text = "(" .. localize("k_round") .. ")"
    end,
}

-- Jokers which alter another card or Joker's displayed score
definitions.j_smsn_grouphug = {
    reminder_text = {
        { text = "(" },
        { ref_table = "card.joker_display_values", ref_value = "count", colour = G.C.ORANGE },
        { text = "x OC/Guest)" },
    },
    calc_function = function(card)
        local count = 0
        for _, joker in ipairs(G.jokers and G.jokers.cards or {}) do
            local pools = joker.config.center.pools
            if pools and (pools.oc or pools.guest) then count = count + 1 end
        end
        card.joker_display_values.count = count
    end,
    mod_function = function(card, mod_joker)
        local pools = card.config.center.pools
        if pools and (pools.oc or pools.guest) then
            return {
                x_chips = mod_joker.ability.extra.xchips ^
                    JokerDisplay.calculate_joker_triggers(mod_joker),
            }
        end
    end,
}

definitions.j_smsn_calvana = {
    retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
        if held_in_hand or not JokerDisplay.in_scoring(playing_card, scoring_hand) then return 0 end
        local matching = 0
        local position
        for _, scoring_card in ipairs(scoring_hand) do
            if scoring_card:get_id() == playing_card:get_id() then
                matching = matching + 1
                if scoring_card == playing_card then position = matching end
            end
        end
        return matching >= 3 and position and position <= 3 and
            JokerDisplay.calculate_joker_triggers(joker_card) or 0
    end,
}

definitions.j_smsn_flowworm = {
    retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
        if held_in_hand or not JokerDisplay.in_scoring(playing_card, scoring_hand) then return 0 end
        local marked_cards = false
        for _, scoring_card in ipairs(scoring_hand) do
            if scoring_card.smsn_flowworm_retrigger then
                marked_cards = true
                break
            end
        end
        if marked_cards then
            return playing_card.smsn_flowworm_retrigger and
                JokerDisplay.calculate_joker_triggers(joker_card) or 0
        end
        for index, scoring_card in ipairs(scoring_hand) do
            if scoring_card == playing_card then
                return (joker_card.ability.extra.current_card + index) % joker_card.ability.extra.rate == 0 and
                    JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end
        end
        return 0
    end,
}

definitions.j_smsn_sytoroonson = {
    retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
        if held_in_hand or not JokerDisplay.in_scoring(playing_card, scoring_hand) then return 0 end
        local target = G.GAME.current_round.smsn_sytoroonson or { id = 14 }
        for _, scoring_card in ipairs(scoring_hand) do
            if scoring_card:get_id() == target.id and scoring_card:is_suit("Hearts") then
                return JokerDisplay.calculate_joker_triggers(joker_card)
            end
        end
        return 0
    end,
}

