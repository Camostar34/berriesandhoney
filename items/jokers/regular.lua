-- Regular Jokers

-- Shared sandwich helper for Tamago, Grilled Cheese, Club Sandwich, and Ruben
local function smsn_sandwich_calculate(card, context, stat_key)
    if not context.end_of_round and context.individual and context.cardarea == G.hand
        and context.other_card:is_suit(card.ability.extra.suit) then
        return { card = card, [stat_key] = card.ability.extra.bonus }
    end

    if context.final_scoring_step and not context.blueprint then
        for _, held_card in ipairs(G.hand.cards) do
            if held_card:is_suit(card.ability.extra.suit) then return end
        end
        SMODS.destroy_cards(card, nil, nil, true)
        return { message = localize('k_eaten_ex') }
    end
end

-- Memory of Apprenticeship rank roller
SMSN_MEMORY_FACE_RANKS = {
    { id = 11, rank = "Jack" },
    { id = 12, rank = "Queen" },
    { id = 13, rank = "King" },
}

local function smsn_memory_roll_rank(card)
    local candidates = {}
    for _, playing_card in ipairs(G.playing_cards) do
        if playing_card:get_id() >= 11 and playing_card:get_id() <= 13 and not SMODS.has_no_rank(playing_card) then
            candidates[#candidates + 1] = playing_card
        end
    end

    card.ability.extra.rank_rolls = (card.ability.extra.rank_rolls or 0) + 1
    local seed = pseudoseed("smsn_memory_rank_" .. tostring(card.ability.extra.rank_rolls))
    local selected = #candidates > 0 and pseudorandom_element(candidates, seed)

    if selected then
        card.ability.extra.target_id = selected:get_id()
        card.ability.extra.target_rank = selected.base.value
    else
        local face = pseudorandom_element(SMSN_MEMORY_FACE_RANKS, seed)
        card.ability.extra.target_id = face.id
        card.ability.extra.target_rank = face.rank
    end
    card.ability.extra.rank_initialized = true
end

-- Round-reset rank/suit helpers for Sytoroonson, Piping Bag, and Gold Digger
local function reset_smsn_sytoroonson()
    G.GAME.current_round.smsn_sytoroonson = { rank = 'Ace', id = 14 }
    local valid = {}
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if not SMODS.has_no_rank(playing_card) then
            valid[#valid + 1] = playing_card
        end
    end
    local chosen = pseudorandom_element(valid, 'smsn_sytoroonson' .. (G.GAME.round_resets and G.GAME.round_resets.ante or 1))
    if chosen then
        G.GAME.current_round.smsn_sytoroonson.rank = chosen.base.value
        G.GAME.current_round.smsn_sytoroonson.id = chosen.base.id
    end
end

local function reset_smsn_pipingbag_suit()
    G.GAME.current_round.smsn_pipingbag_suit = { suit = 'Spades' }
    local valid = {}
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if not SMODS.has_no_suit(playing_card) then
            valid[#valid + 1] = playing_card
        end
    end
    local chosen = pseudorandom_element(valid, 'smsn_pipingbag' .. (G.GAME.round_resets and G.GAME.round_resets.ante or 1))
    if chosen then
        G.GAME.current_round.smsn_pipingbag_suit.suit = chosen.base.suit
    end
end

local function reset_smsn_golddigger()
    G.GAME.current_round.smsn_golddigger = { rank = 'Ace', id = 14 }
    local valid = {}
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if not SMODS.has_no_rank(playing_card) then
            valid[#valid + 1] = playing_card
        end
    end
    local chosen = pseudorandom_element(valid, pseudoseed('smsn_golddigger'))
    if chosen then
        G.GAME.current_round.smsn_golddigger.rank = chosen.base.value
        G.GAME.current_round.smsn_golddigger.id = chosen.base.id
    end
end

-- Stingy Joker interest cap helper
local function remove_interest_bonus(card)
    if not G.GAME then return end
    if (card.ability.extra.current_gain or 0) > 0 then
        G.GAME.interest_cap = math.max(0, (G.GAME.interest_cap or 25) - card.ability.extra.current_gain * 5)
        card.ability.extra.current_gain = 0
    end
end

-- Bear Claws glaze helper
local function is_glazed(playing_card)
    return playing_card.edition and G.P_CENTERS[playing_card.edition.key]
        and G.P_CENTERS[playing_card.edition.key].pools
        and G.P_CENTERS[playing_card.edition.key].pools.Glaze
end

-- Apiary gold counter
local function apiary_mult(card)
    local gold = 0
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if playing_card.config.center == G.P_CENTERS.m_gold then
            gold = gold + 1
        end
    end
    return math.floor(gold / card.ability.extra.gold_cards) * card.ability.extra.mult
end

-- Koban held gold counter
local function koban_gold_count()
    local gold = 0
    for _, held_card in ipairs(G.hand and G.hand.cards or {}) do
        if SMODS.has_enhancement(held_card, 'm_gold') and not held_card.debuff then
            gold = gold + 1
        end
    end
    return gold
end

-- Rick hand size sync
local function update_rick_hand_size(card)
    if not (G.hand and G.playing_cards) then return end
    local gold = 0
    for _, playing_card in ipairs(G.playing_cards) do
        if playing_card.config.center == G.P_CENTERS.m_gold then
            gold = gold + 1
        end
    end
    local target = math.floor(gold / card.ability.extra.gold_cards)
    if target ~= card.ability.extra.current_hand_size then
        G.hand:change_size(target - card.ability.extra.current_hand_size)
        card.ability.extra.current_hand_size = target
    end
end

-- Paddington Bear storage helpers, code referened a lot from Bakery's Card Sleeve Joker
local function paddington_make_storage(card)
    if not card.smsn_paddington_storage then
        card.smsn_paddington_storage = CardArea(card.T.x, card.T.y, G.CARD_W, G.CARD_H, {
            card_limit = 1,
            highlight_limit = 0,
            type = "title",
        })
    end
    return card.smsn_paddington_storage
end

local function paddington_stored_card(card)
    return card.smsn_paddington_storage and card.smsn_paddington_storage.cards
        and card.smsn_paddington_storage.cards[1]
end

local function paddington_queue_consumable(card_type, key, source)
    if not (G.consumeables and G.GAME) then return false end
    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer or 0
    if #G.consumeables.cards + G.GAME.consumeable_buffer >= G.consumeables.config.card_limit then return false end

    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
    G.E_MANAGER:add_event(Event({
        trigger = "before",
        delay = 0,
        func = function()
            local created = create_card(card_type, G.consumeables, nil, nil, nil, nil, key, source)
            created:add_to_deck()
            G.consumeables:emplace(created)
            G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
            return true
        end,
    }))
    return true
end

local function paddington_activate_stored_card(playing_card, hand_name)
    local enh = playing_card.config.center_key
    local chips, mult, xmult, dollars = 0, 0, 1, 0
    local triggered = false

    for _ = 1, (playing_card.seal == "Red" and 2 or 1) do
        if enh == "m_bonus" or enh == "m_stone" then
            chips = chips + (playing_card.ability.bonus or 0)
            triggered = true
        elseif enh == "m_mult" then
            mult = mult + (playing_card.ability.mult or 0)
            triggered = true
        elseif enh == "m_glass" then
            xmult = xmult * (playing_card.ability.x_mult or 1)
            triggered = true
        elseif enh == "m_steel" then
            xmult = xmult * (playing_card.ability.h_x_mult or 1)
            triggered = true
        elseif enh == "m_gold" then
            dollars = dollars + (playing_card.ability.h_dollars or 0)
            triggered = true
        elseif enh == "m_lucky" then
            mult = mult + (playing_card.ability.mult or 0)
            dollars = dollars + (playing_card.ability.p_dollars or 0)
            triggered = true
        end

        local ed = playing_card.edition and playing_card.edition.key
        if ed == "e_foil" or ed == "e_holo" or ed == "e_polychrome" then
            chips = chips + (playing_card.edition.chips or 0)
            mult = mult + (playing_card.edition.mult or 0)
            xmult = xmult * (playing_card.edition.x_mult or 1)
            triggered = true
        end

        if playing_card.seal == "Gold" then
            dollars = dollars + 3
            triggered = true
        elseif playing_card.seal == "Purple" then
            triggered = paddington_queue_consumable("Tarot", nil, "smsn_paddington") or triggered
        elseif playing_card.seal == "Blue" then
            local planet_key
            for _, center in ipairs(G.P_CENTER_POOLS.Planet or {}) do
                if center.config.hand_type == hand_name then
                    planet_key = center.key
                    break
                end
            end
            triggered = paddington_queue_consumable("Planet", planet_key, "smsn_paddington") or triggered
        end
    end

    if not triggered then return end

    playing_card.states.visible = true
    playing_card:juice_up(0.3, 0.3)
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = 0.45,
        func = function()
            if playing_card.smsn_paddington_stored then playing_card.states.visible = false end
            return true
        end,
    }))

    return {
        chips = chips ~= 0 and chips or nil,
        mult = mult ~= 0 and mult or nil,
        xmult = xmult ~= 1 and xmult or nil,
        dollars = dollars ~= 0 and dollars or nil,
        message = localize("k_smsn_under_hat"),
        message_card = playing_card,
        colour = G.C.ORANGE,
    }
end

local function paddington_can_hold_selected(paddington)
    return paddington and paddington.area == G.jokers
        and G.STATE == G.STATES.SELECTING_HAND
        and G.hand and #G.hand.highlighted == 1
        and not ((G.play and #G.play.cards > 0) or G.CONTROLLER.locked
            or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0))
end

local function paddington_hold_selected(paddington)
    if not paddington_can_hold_selected(paddington) then return false end

    local playing_card = G.hand.highlighted[1]
    local storage = paddington_make_storage(paddington)
    local replaced = paddington_stored_card(paddington)
    if replaced then
        replaced.smsn_paddington_stored = nil
        replaced.states.visible = true
        draw_card(storage, G.hand, 100, "up", true, replaced)
    end

    playing_card.smsn_paddington_stored = true
    playing_card.states.visible = true
    draw_card(G.hand, storage, 100, "up", false, playing_card)
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = 0.25,
        func = function()
            if playing_card.smsn_paddington_stored then playing_card.states.visible = false end
            return true
        end,
    }))

    paddington:juice_up(0.3, 0.3)
    return true
end

-- Legendary Rambley balance helper
function smsn_calculate_balance_percent_values(input_hand_chips, input_mult, percent)
    local avg = (percent * input_hand_chips + percent * input_mult) / 2
    return input_hand_chips + (avg - percent * input_hand_chips),
        input_mult + (avg - percent * input_mult)
end

-- Cappuchino speech helpers
local function cappuchino_chat_enabled()
    return not SMSN_chatty_characters_enabled or SMSN_chatty_characters_enabled()
end

local function cappuchino_reset_timer(card)
    card.ability.extra.chatty_mode = SMSN_chatty_character_mode and SMSN_chatty_character_mode() or "normal"
    card.ability.extra.timer = card.ability.extra.chatty_mode == "frequent"
        and (math.random() * 12 + 8) or (math.random() * 30 + 30)
end


if not SMSN_regular_joker_hooks_installed then
    SMSN_regular_joker_hooks_installed = true

    -- Round global resets (Sytoroonson + Piping Bag + Gold Digger)
    local smods_reset_game_globals_ref = SMODS.current_mod.reset_game_globals
    function SMODS.current_mod.reset_game_globals(run_start)
        if smods_reset_game_globals_ref then smods_reset_game_globals_ref(run_start) end
        reset_smsn_sytoroonson()
        reset_smsn_pipingbag_suit()
        reset_smsn_golddigger()
    end

    -- Deck Shuffle Hook (Piping Bag + Bee-Line)
    local ref_shuffle = CardArea.shuffle
    function CardArea:shuffle(seed, seed_mod)
        ref_shuffle(self, seed, seed_mod)
        if self ~= G.deck then return end

        local piping_bag = SMODS.find_card("j_smsn_pipingbag")[1]
        if piping_bag then
            local target = (G.GAME.current_round.smsn_pipingbag_suit and G.GAME.current_round.smsn_pipingbag_suit.suit) or 'Spades'
            local top = {}
            for i = #self.cards, 1, -1 do
                if #top >= piping_bag.ability.extra.cards then break end
                if self.cards[i]:is_suit(target) then
                    top[#top + 1] = table.remove(self.cards, i)
                end
            end
            for i = #top, 1, -1 do
                self.cards[#self.cards + 1] = top[i]
            end
            self:align_cards()
        end

        if G.GAME and G.GAME.smsn_beeline_pending then
            local golds = {}
            for _, playing_card in ipairs(self.cards) do
                if playing_card.config and (playing_card.config.center == G.P_CENTERS.m_gold or playing_card.config.center.key == "m_gold") then
                    golds[#golds + 1] = playing_card
                end
            end
            local chosen = pseudorandom_element(golds, pseudoseed("smsn_beeline"))
            if chosen then
                for index, playing_card in ipairs(self.cards) do
                    if playing_card == chosen then
                        table.remove(self.cards, index)
                        break
                    end
                end
                self.cards[#self.cards + 1] = chosen
                self:set_ranks()
                self:align_cards()
                chosen:juice_up(0.3, 0.3)
            end
            G.GAME.smsn_beeline_pending = nil
        end
    end

    -- Legendary Rambley Balance Percent Calculation Key
    table.insert(SMODS.calculation_keys, "smsn_balance_percent")
    if SMODS.other_calculation_keys then table.insert(SMODS.other_calculation_keys, "smsn_balance_percent") end

    SMSN_BALANCE_MIXED = false
    local smsn_original_smods_calculate_individual_effect = SMODS.calculate_individual_effect
    SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
        if key == "smsn_balance_percent" then
            if amount > 1 then amount = 1 end
            if effect.card and effect.card ~= scored_card then juice_card(effect.card) end
            local new_hand_chips, new_mult = smsn_calculate_balance_percent_values(hand_chips, mult, amount)

            SMODS.Scoring_Parameters.chips:modify(new_hand_chips - hand_chips)
            SMODS.Scoring_Parameters.mult:modify(new_mult - mult)

            G.E_MANAGER:add_event(Event({
                trigger = "immediate",
                func = function()
                    ease_colour(G.C.UI_CHIPS, mix_colours({ 0.8, 0.45, 0.85, 1 }, G.C.UI_CHIPS, amount))
                    ease_colour(G.C.UI_MULT, mix_colours({ 0.8, 0.45, 0.85, 1 }, G.C.UI_MULT, amount))
                    if not SMSN_BALANCE_MIXED then
                        SMSN_BALANCE_MIXED = true
                        G.E_MANAGER:add_event(Event({
                            trigger = "after",
                            blockable = false,
                            blocking = false,
                            delay = 6.3,
                            func = function()
                                if G.STATE ~= 2 then
                                    ease_colour(G.C.UI_CHIPS, G.C.BLUE, 2)
                                    ease_colour(G.C.UI_MULT, G.C.RED, 2)
                                    SMSN_BALANCE_MIXED = false
                                    return true
                                end
                            end,
                        }))
                    end
                    return true
                end,
            }))

            if not effect.remove_default_message then
                card_eval_status_text(
                    from_edition and scored_card or (effect.message_card or effect.juice_card or scored_card or effect.card or effect.focus),
                    from_edition and "jokers" or "extra",
                    nil,
                    percent,
                    nil,
                    {
                        message = (amount * 100) .. "%",
                        colour = { 0.8, 0.45, 0.85, 1 },
                        sound = "gong",
                        edition = true,
                    }
                )
            end
            return true
        end
        return smsn_original_smods_calculate_individual_effect(effect, scored_card, key, amount, from_edition)
    end

    -- Joker Action Buttons (Rambley RFRSHR, Legendary Rambley, Paddington Bear)
    local sell_use_ref = G.UIDEF.use_and_sell_buttons
    function G.UIDEF.use_and_sell_buttons(card)
        if card and card.config and card.config.center
            and card.config.center.key == "j_smsn_paddington" then
            local ui = sell_use_ref(card)
            ui.nodes[1].nodes[2].nodes[1] = {
                n = G.UIT.C,
                config = { align = "cr" },
                nodes = { {
                    n = G.UIT.C,
                    config = {
                        ref_table = card,
                        align = "cr",
                        maxw = 1.25,
                        padding = 0.1,
                        r = 0.08,
                        minw = 1.25,
                        minh = 0,
                        hover = true,
                        shadow = true,
                        colour = G.C.UI.BACKGROUND_INACTIVE,
                        button = "smsn_hold_paddington",
                        func = "smsn_can_hold_paddington",
                    },
                    nodes = {
                        { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                        {
                            n = G.UIT.T,
                            config = {
                                text = localize("b_smsn_hold"),
                                colour = G.C.UI.TEXT_LIGHT,
                                scale = 0.55,
                                shadow = true,
                            },
                        },
                    },
                } },
            }
            return ui
        end

        if not (card and card.config and card.config.center
            and (card.config.center.key == "j_smsn_uncommonrambley" or card.config.center.key == "j_smsn_legendaryrambley")) then
            return sell_use_ref(card)
        end

        return {
            n = G.UIT.ROOT,
            config = { padding = 0, colour = G.C.CLEAR },
            nodes = {
                {
                    n = G.UIT.C,
                    config = { padding = 0.15, align = "cl" },
                    nodes = {
                        {
                            n = G.UIT.R,
                            config = { align = "cl" },
                            nodes = {
                                {
                                    n = G.UIT.C,
                                    config = { align = "cr" },
                                    nodes = {
                                        {
                                            n = G.UIT.C,
                                            config = {
                                                ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                                                hover = true, shadow = true, colour = G.C.UI.BACKGROUND_INACTIVE,
                                                one_press = true, button = "sell_card", func = "can_sell_card",
                                            },
                                            nodes = {
                                                { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                                                {
                                                    n = G.UIT.C,
                                                    config = { align = "tm" },
                                                    nodes = {
                                                        {
                                                            n = G.UIT.R,
                                                            config = { align = "cm", maxw = 1.25 },
                                                            nodes = { { n = G.UIT.T, config = { text = localize("b_sell"), colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } } },
                                                        },
                                                        {
                                                            n = G.UIT.R,
                                                            config = { align = "cm" },
                                                            nodes = {
                                                                { n = G.UIT.T, config = { text = localize("$"), colour = G.C.WHITE, scale = 0.4, shadow = true } },
                                                                { n = G.UIT.T, config = { ref_table = card, ref_value = "sell_cost_label", colour = G.C.WHITE, scale = 0.55, shadow = true } },
                                                            },
                                                        },
                                                    },
                                                },
                                            },
                                        },
                                    },
                                },
                            },
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cl" },
                            nodes = {
                                {
                                    n = G.UIT.C,
                                    config = { align = "cr" },
                                    nodes = {
                                        {
                                            n = G.UIT.C,
                                            config = {
                                                ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                                                hover = true, shadow = true, colour = G.C.UI.BACKGROUND_INACTIVE,
                                                one_press = true, button = "smsn_use_rambley", func = "smsn_can_use_rambley",
                                            },
                                            nodes = {
                                                { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                                                {
                                                    n = G.UIT.C,
                                                    config = { align = "tm" },
                                                    nodes = {
                                                        {
                                                            n = G.UIT.R,
                                                            config = { align = "cm", maxw = 1.25 },
                                                            nodes = { { n = G.UIT.T, config = { text = localize("b_use"), colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } } },
                                                        },
                                                        {
                                                            n = G.UIT.R,
                                                            config = { align = "cm" },
                                                            nodes = {
                                                                { n = G.UIT.T, config = { text = localize("$"), colour = G.C.WHITE, scale = 0.4, shadow = true } },
                                                                { n = G.UIT.T, config = { ref_table = card.ability.extra, ref_value = "money", colour = G.C.WHITE, scale = 0.55, shadow = true } },
                                                            },
                                                        },
                                                    },
                                                },
                                            },
                                        },
                                    },
                                },
                            },
                        },
                    },
                },
            },
        }
    end

    G.FUNCS.smsn_use_rambley = function(e)
        SMODS.calculate_context({ smsn_rambley_spend = true, rambley_card = e.config.ref_table })
    end

    G.FUNCS.smsn_can_use_rambley = function(e)
        if not ((G.play and #G.play.cards > 0) or G.CONTROLLER.locked or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0))
            and G.GAME.dollars - G.GAME.bankrupt_at >= e.config.ref_table.ability.extra.money
            and SMSN_has_berry_space() then
            e.config.colour = G.C.GOLD
            e.config.button = "smsn_use_rambley"
        else
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        end
    end

    G.FUNCS.smsn_can_hold_paddington = function(node)
        if paddington_can_hold_selected(node.config.ref_table) then
            node.config.colour = G.C.ORANGE
            node.config.button = "smsn_hold_paddington"
        else
            node.config.colour = G.C.UI.BACKGROUND_INACTIVE
            node.config.button = nil
        end
    end

    G.FUNCS.smsn_hold_paddington = function(node)
        if paddington_hold_selected(node.config.ref_table) then
            local highlighted = node.config.ref_table.highlighted
            if node.config.ref_table.children.use_button then
                node.config.ref_table.children.use_button:remove()
                node.config.ref_table.children.use_button = nil
            end
            node.config.ref_table:highlight(highlighted)
        end
    end

    -- Paddington Bear Save / Load / Move / Hover Preview
    local card_save_ref = Card.save
    function Card:save(...)
        local saved = card_save_ref(self, ...)
        if self.config.center_key == "j_smsn_paddington" and self.smsn_paddington_storage then
            saved.smsn_paddington_storage = self.smsn_paddington_storage:save()
        end
        return saved
    end

    local card_load_ref = Card.load
    function Card:load(card_table, ...)
        card_load_ref(self, card_table, ...)
        if self.config.center_key == "j_smsn_paddington" and card_table.smsn_paddington_storage then
            paddington_make_storage(self):load(card_table.smsn_paddington_storage)
            for _, playing_card in ipairs(self.smsn_paddington_storage.cards) do
                playing_card.smsn_paddington_stored = true
                playing_card.states.visible = false
            end
        end
    end

    local card_move_ref = Card.move
    function Card:move(dt)
        card_move_ref(self, dt)
        if self.config.center_key == "j_smsn_paddington" and self.smsn_paddington_storage then
            self.smsn_paddington_storage.T.x = self.T.x
            self.smsn_paddington_storage.T.y = self.T.y
            self.smsn_paddington_storage.VT.x = self.VT.x
            self.smsn_paddington_storage.VT.y = self.VT.y
        end
    end

    local card_popup_ref = G.UIDEF.card_h_popup
    function G.UIDEF.card_h_popup(card)
        local popup = card_popup_ref(card)
        if not (popup and card and card.config.center_key == "j_smsn_paddington" and paddington_stored_card(card)) then
            return popup
        end

        local preview_area = CardArea(G.ROOM.T.x, G.ROOM.T.y, G.CARD_W, 0.72 * G.CARD_H, {
            card_limit = 1,
            highlight_limit = 0,
            type = "title",
            collection = true,
            temporary = true,
        })
        local preview = copy_card(paddington_stored_card(card), nil, 0.62)
        preview.states.drag.can = false
        preview.states.click.can = false
        preview_area:emplace(preview)

        local nodes = popup.nodes[1].nodes[1].nodes[1].nodes
        nodes[#nodes + 1] = {
            n = G.UIT.R,
            config = { align = "cm", padding = 0.04 },
            nodes = { { n = G.UIT.T, config = { text = localize("k_smsn_stored_card"), colour = G.C.UI.TEXT_LIGHT, scale = 0.32, shadow = true } } },
        }
        nodes[#nodes + 1] = {
            n = G.UIT.R,
            config = { align = "cm", padding = 0.02 },
            nodes = { { n = G.UIT.O, config = { object = preview_area } } },
        }
        return popup
    end

    -- Cappuchino Speech Bubble Draw & Methods. Special Thanks for Picubed's Talking Flower Joker as a lot of code is referened from that. 
    local original_card_draw = Card.draw
    function Card:draw(layer)
        original_card_draw(self, layer)
        if self.children.speech_bubble then
            self.children.speech_bubble:draw()
        end
    end

    function G.UIDEF.custom_speech_bubble(input_key)
        local text_nodes, row_nodes = {}, {}
        localize { type = "quips", key = input_key, nodes = text_nodes }
        for _, v in ipairs(text_nodes) do
            row_nodes[#row_nodes + 1] = { n = G.UIT.R, config = { align = "cl" }, nodes = v }
        end
        return {
            n = G.UIT.ROOT,
            config = { align = "cm", minh = 1, r = 0.3, padding = 0.07, minw = 1, colour = G.C.JOKER_GREY, shadow = true },
            nodes = { {
                n = G.UIT.C,
                config = { align = "cm", minh = 1, r = 0.2, padding = 0.1, minw = 1, colour = G.C.WHITE },
                nodes = { {
                    n = G.UIT.C,
                    config = { align = "cm", minh = 1, r = 0.2, padding = 0.03, minw = 1, colour = G.C.WHITE },
                    nodes = row_nodes,
                } },
            } },
        }
    end

    function Card:say_quip(input_key)
        if not cappuchino_chat_enabled() then return end
        if self.children.speech_bubble then
            self.children.speech_bubble:remove()
        end

        self.config.speech_bubble_align = {
            align = (self.T.x + self.T.w / 2 > G.ROOM.T.w / 2) and "cl" or "cr",
            offset = { x = (self.T.x + self.T.w / 2 > G.ROOM.T.w / 2) and -0.1 or 0.1, y = 0 },
            parent = self,
        }

        self.children.speech_bubble = UIBox {
            definition = G.UIDEF.custom_speech_bubble(input_key),
            config = self.config.speech_bubble_align,
        }
        self.children.speech_bubble:set_role { role_type = "Minor", xy_bond = "Strong", r_bond = "Weak", major = self }
        self.children.speech_bubble.T.z = 10
        self:juice_up()

        SMSN_play_sound("smsn_" .. input_key, "character_voice")

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 2 + (string.len((G.localization.misc.quips and G.localization.misc.quips[input_key]
                and G.localization.misc.quips[input_key][1]) or "") * 0.25),
            blockable = false,
            blocking = false,
            func = function()
                if self.children.speech_bubble then
                    self.children.speech_bubble:remove()
                    self.children.speech_bubble = nil
                end
                return true
            end,
        }))
    end
end

-- Actual Jokers lol

SMODS.Joker {
    key = "samson",
    attributes = { "enhancements", "chance" },
    name = "Samson",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 5, y = 3 },
    pools = { oc = true, smsn_sticky = true },
    enhancement_gate = "m_gold",
    config = { extra = { odds = 2 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 7,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "smsn_samson_return")
        return { vars = { num, den } }
    end,
}

SMODS.Joker {
    key = "bash",
    attributes = { "chips", "hand_type" },
    name = "Bashkelox",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { oc = true },
    config = { extra = { chips = 100 } },
    rarity = 1,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.GAME.hands[context.scoring_name]
            and G.GAME.hands[context.scoring_name].played_this_round == 1 then
            return { chips = card.ability.extra.chips }
        end
    end,
}

SMODS.Joker {
    key = "hercule",
    name = "Hercule",
    pronouns = "he_they",
    attributes = { "bunny", "hand_size" },
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { oc = true },
    config = { extra = { draw_bonus_lower = 1, draw_bonus_upper = 5 } },
    rarity = 1,
    cost = 5,
    unlocked = true,
    discovered = true,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.draw_bonus_lower, card.ability.extra.draw_bonus_upper } }
    end,

    calculate = function(self, card, context)
        if context.first_hand_drawn then
            local count = pseudorandom("hercule", card.ability.extra.draw_bonus_lower, card.ability.extra.draw_bonus_upper)
            ;(context.blueprint_card or card):juice_up()
            for i = 1, count do
                draw_card(G.deck, G.hand, i * 100 / count, "up", true)
            end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "emmy",
    attributes = { "mult", "chips", "scaling", "consumable" },
    name = "Emmy Bunderbatch",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { oc = true, smsn_berry_themed = true },
    config = {
        extra = {
            mult = 0,
            chips = 0,
            mult_gain = 3,
            chip_gain = 14,
            berry_upgrades = 0,
            upgraded_this_hand = false,
        },
    },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.mult_gain,
                card.ability.extra.chip_gain,
                card.ability.extra.mult,
                card.ability.extra.chips,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            card.ability.extra.upgraded_this_hand = false
        end

        if context.berry_activate and not context.blueprint and not card.ability.extra.upgraded_this_hand then
            if pseudorandom("smsn_emmy_upgrade") < 0.5 then
                SMODS.scale_card(card, { ref_value = "mult", scalar_value = "mult_gain", message_colour = G.C.MULT })
            else
                SMODS.scale_card(card, { ref_value = "chips", scalar_value = "chip_gain", message_colour = G.C.CHIPS })
            end
            card.ability.extra.berry_upgrades = card.ability.extra.berry_upgrades + 1
            card.ability.extra.upgraded_this_hand = true
        end

        if context.joker_main and (card.ability.extra.mult > 0 or card.ability.extra.chips > 0) then
            return { mult = card.ability.extra.mult, chips = card.ability.extra.chips }
        end
    end,
}

SMODS.Joker {
    key = "sytoroonson",
    attributes = { "retrigger", "hand_type", "rank", "suit", "hearts" },
    name = "Sytoroonson",
    pools = { oc = true },
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return {
            vars = { localize((G.GAME.current_round.smsn_sytoroonson or { rank = 'Ace' }).rank, 'ranks') },
            colours = { G.C.SUITS.Hearts },
        }
    end,

    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play then
            local target_id = (G.GAME.current_round.smsn_sytoroonson or { id = 14 }).id
            for _, scoring_card in ipairs(context.scoring_hand) do
                if scoring_card:get_id() == target_id and scoring_card:is_suit('Hearts') then
                    return { repetitions = 1, card = card }
                end
            end
        end
    end,
}

SMODS.Joker {
    key = "tamago",
    attributes = { "food", "economy", "suit", "diamonds" },
    name = "Tamago Sando",
    atlas = "jokers",
    pos = { x = 5, y = 7 },
    pools = { Food = true, smsn_sticky = true },
    config = { extra = { bonus = 2, suit = "Diamonds" } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card) return { vars = { card.ability.extra.bonus } } end,
    calculate = function(self, card, context) return smsn_sandwich_calculate(card, context, "dollars") end,
}

SMODS.Joker {
    key = "grilledcheese",
    attributes = { "food", "mult", "suit", "spades" },
    name = "Grilled Cheese",
    atlas = "jokers",
    pos = { x = 6, y = 7 },
    pools = { Food = true },
    config = { extra = { bonus = 12, suit = 'Spades' } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card) return { vars = { card.ability.extra.bonus } } end,
    calculate = function(self, card, context) return smsn_sandwich_calculate(card, context, "mult") end,
}

SMODS.Joker {
    key = "clubsandwich",
    attributes = { "food", "chips", "suit", "clubs" },
    name = "Club Sandwich",
    atlas = "jokers",
    pos = { x = 7, y = 7 },
    pools = { Food = true },
    config = { extra = { bonus = 50, suit = 'Clubs' } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card) return { vars = { card.ability.extra.bonus } } end,
    calculate = function(self, card, context) return smsn_sandwich_calculate(card, context, "chips") end,
}

SMODS.Joker {
    key = "ruben",
    attributes = { "food", "xmult", "suit", "hearts" },
    name = "Ruben Sandwich",
    atlas = "jokers",
    pos = { x = 0, y = 8 },
    pools = { Food = true },
    config = { extra = { bonus = 1.25, suit = 'Hearts' } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card) return { vars = { card.ability.extra.bonus } } end,
    calculate = function(self, card, context) return smsn_sandwich_calculate(card, context, "xmult") end,
}

SMODS.Joker {
    key = "fruitsando",
    attributes = { "food", "xchips", "consumable", "chance" },
    name = "Fruit Sando",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 1, y = 8 },
    pools = { Food = true, smsn_berry_themed = true },
    config = { extra = { bonus = 1.25, odds = 2 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'smsn_fruitsando')
        return { vars = { card.ability.extra.bonus, num, den } }
    end,

    calculate = function(self, card, context)
        if context.other_consumeable and context.other_consumeable.ability.set == 'berry' then
            return { xchips = card.ability.extra.bonus, card = card }
        end

        if context.berry_activate and not context.blueprint
            and SMODS.pseudorandom_probability(card, 'smsn_fruitsando', 1, card.ability.extra.odds) then
            SMODS.destroy_cards(card, nil, nil, true)
            return { message = localize('k_eaten_ex') }
        end
    end,
}

SMODS.Joker {
    key = "muffintray",
    attributes = { "enhancements", "chips", "mult" },
    name = "Muffin Tray",
    atlas = "jokers",
    pos = { x = 5, y = 9 },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    calculate = function(self, card, context)
        if not context.end_of_round and context.individual and context.cardarea == G.hand then
            if context.other_card.config.center == G.P_CENTERS.m_bonus then
                return { card = context.other_card, chips = context.other_card.ability.bonus }
            end
            if context.other_card.config.center == G.P_CENTERS.m_mult then
                return { card = context.other_card, mult = context.other_card.ability.mult }
            end
        end
    end,

    in_pool = function(self, args)
        for _, playing_card in ipairs(G.playing_cards or {}) do
            if SMODS.has_enhancement(playing_card, 'm_mult') or SMODS.has_enhancement(playing_card, 'm_bonus') then
                return true
            end
        end
        return false
    end,
}

SMODS.Joker {
    key = "mitarashidango",
    attributes = { "food", "mult", "perma_bonus", "modify_card" },
    name = "Mitarashi Dango",
    atlas = "jokers",
    pos = { x = 3, y = 14 },
    pools = { Food = true },
    config = { extra = { mult = 2, rounds = 3 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult, card.ability.extra.rounds } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            context.other_card.ability.perma_mult = (context.other_card.ability.perma_mult or 0) + card.ability.extra.mult
            return { message = localize("k_upgrade_ex"), colour = G.C.MULT }
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            card.ability.extra.rounds = card.ability.extra.rounds - 1
            if card.ability.extra.rounds <= 0 then
                SMODS.destroy_cards(card, nil, nil, true)
                return { message = localize("k_eaten_ex"), colour = G.C.RED }
            end
            return { message = tostring(card.ability.extra.rounds), colour = G.C.FILTER }
        end
    end,
}

SMODS.Joker {
    key = "pipingbag",
    attributes = { "full_deck", "suit", "position" },
    name = "Piping Bag",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 3, y = 7 },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,
    config = { extra = { cards = 4 } },

    loc_vars = function(self, info_queue, card)
        local suit = (G.GAME.current_round.smsn_pipingbag_suit and G.GAME.current_round.smsn_pipingbag_suit.suit) or 'Spades'
        return {
            vars = {
                localize(suit, 'suits_plural'),
                card.ability.extra.cards,
                colours = { G.C.SUITS[suit] or G.C.UI.TEXT_LIGHT },
            },
        }
    end,
}

SMODS.Joker {
    key = "cookiejar",
    attributes = { "food", "generation", "playing_card", "enhancements" },
    name = "Cookie Jar",
    atlas = "jokers",
    pos = { x = 1, y = 11 },
    pools = { Food = true },
    config = { extra = { rounds = 5 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_smsn_cookie
        return { vars = { card.ability.extra.rounds } }
    end,

    calculate = function(self, card, context)
        if context.first_hand_drawn and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    local added = SMODS.add_card { set = "Base", enhancement = "m_smsn_cookie", area = G.hand }
                    ;(context.blueprint_card or card):juice_up()
                    SMODS.calculate_context({ playing_card_added = true, cards = { added } })
                    return true
                end,
            }))

            card.ability.extra.rounds = card.ability.extra.rounds - 1
            if card.ability.extra.rounds <= 0 then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        card:start_dissolve()
                        return true
                    end,
                }))
                return { message = localize("k_eaten_ex"), colour = G.C.RED }
            end
            return { message = tostring(card.ability.extra.rounds) }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "jamalert",
    attributes = { "generation", "consumable" },
    name = "JAM ALERT",
    atlas = "jokers",
    pos = { x = 1, y = 17 },
    pools = { smsn_berry_themed = true },
    config = { extra = { berries_used = 0, berries_needed = 7 } },
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.berries_needed, card.ability.extra.berries_used } }
    end,

    calculate = function(self, card, context)
        if not context.berry_activate or context.blueprint then return end

        card.ability.extra.berries_used = math.min(card.ability.extra.berries_used + 1, card.ability.extra.berries_needed)
        if card.ability.extra.berries_used < card.ability.extra.berries_needed then
            return {
                message = card.ability.extra.berries_used .. "/" .. card.ability.extra.berries_needed,
                colour = G.C.SECONDARY_SET.Recipe,
            }
        end

        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer or 0
        if #G.consumeables.cards + G.GAME.consumeable_buffer >= G.consumeables.config.card_limit then
            return { message = localize("k_no_room_ex"), colour = G.C.RED }
        end

        card.ability.extra.berries_used = 0
        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
        G.E_MANAGER:add_event(Event({
            trigger = "before",
            delay = 0,
            func = function()
                SMODS.add_card { set = "Recipe", key_append = "smsn_jamalert" }
                G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                return true
            end,
        }))

        return { message = localize("k_smsn_plus_recipe"), colour = G.C.SECONDARY_SET.Recipe }
    end,
}

SMODS.Joker {
    key = "souschef",
    attributes = { "consumable", "enhancements", "modify_card" },
    name = "Sous Chef",
    atlas = "jokers",
    pos = { x = 5, y = 16 },
    config = { extra = {} },
    rarity = 1,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    calculate = function(self, card, context)
        if not (context.using_consumeable and context.consumeable and context.consumeable.config
            and context.consumeable.config.center and context.consumeable.config.center.recipe
            and context.consumeable.config.center.recipe.enhancement) then
            return
        end

        local enhancement = G.P_CENTERS[context.consumeable.config.center.recipe.enhancement]
        if not enhancement then return end

        local eligible = {}
        for _, playing_card in ipairs(G.playing_cards or {}) do
            if not (playing_card.config and playing_card.config.center == enhancement) then
                eligible[#eligible + 1] = playing_card
            end
        end

        local target = pseudorandom_element(
            eligible,
            pseudoseed("smsn_souschef_" .. context.consumeable.config.center.recipe.enhancement)
        )
        if not target then return end

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            func = function()
                target:set_ability(enhancement, nil, true)
                target:juice_up(0.3, 0.3)
                play_sound("tarot1", 1, 0.7)
                return true
            end,
        }))

        return { message = localize("k_upgrade_ex"), colour = G.C.FILTER, message_card = target }
    end,
}

SMODS.Joker {
    key = "cookiemonster",
    attributes = { "chance", "destroy_card", "xchips", "scaling", "enhancements" },
    name = "Cookie Monster",
    atlas = "jokers",
    pos = { x = 2, y = 10 },
    pools = { sesamestreet = true },
    config = { extra = { added_xchips = 0.25, current_xchips = 1, odds = 4 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,
    enhancement_gate = "m_smsn_cookie",

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "cookiemonster")
        return { vars = { card.ability.extra.added_xchips, card.ability.extra.current_xchips, num, den } }
    end,

    calculate = function(self, card, context)
        if context.remove_playing_cards and not context.blueprint then
            local cookies = 0
            for _, removed_card in ipairs(context.removed) do
                if SMODS.has_enhancement(removed_card, "m_smsn_cookie") then
                    cookies = cookies + 1
                end
            end
            if cookies > 0 then
                SMODS.scale_card(card, {
                    ref_value = "current_xchips",
                    scalar_value = "added_xchips",
                    scalar_factor = cookies,
                    no_message = true,
                })
                return { message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.current_xchips } } }
            end
        end

        if context.joker_main then
            return { xchips = card.ability.extra.current_xchips }
        end

        if context.destroy_card and SMODS.has_enhancement(context.destroy_card, "m_smsn_cookie")
            and SMODS.pseudorandom_probability(card, "cookiemonster", 1, card.ability.extra.odds)
            and not context.blueprint then
            return { remove = true }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "peanutbutter",
    attributes = { "food", "position" },
    name = "Peanut Butter",
    atlas = "jokers",
    pos = { x = 3, y = 9 },
    pools = { Food = true },
    config = { extra = { rounds = 5 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.rounds } }
    end,

    calculate = function(self, card, context)
        if context.before and context.scoring_hand and #context.scoring_hand > 0 then
            context.scoring_hand[1].smsn_peanut_return = true
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            card.ability.extra.rounds = card.ability.extra.rounds - 1
            if card.ability.extra.rounds > 0 then
                return { message = tostring(card.ability.extra.rounds), colour = G.C.FILTER }
            end
            SMODS.destroy_cards(card, nil, nil, true)
            return { message = localize("k_eaten_ex"), colour = G.C.RED }
        end
    end,
}

SMODS.Joker {
    key = "weightlossshake",
    attributes = { "food", "mod_chance", "scaling", "consumable" },
    name = "Weight Loss Shake",
    atlas = "jokers",
    pos = { x = 2, y = 5 },
    pools = { Food = true },
    config = { extra = { prob_add = 3, prob_add_minus = 1 } },
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.prob_add, card.ability.extra.prob_add_minus } }
    end,

    calculate = function(self, card, context)
        if context.mod_probability and not context.blueprint then
            return { numerator = context.numerator * card.ability.extra.prob_add }
        end

        if context.using_consumeable and not context.blueprint then
            local _, dec = SMODS.scale_card(card, {
                ref_value = "prob_add",
                scalar_value = "prob_add_minus",
                operation = "-",
                no_message = true,
            })
            if card.ability.extra.prob_add > 0 then
                return { message = tostring(-dec), colour = G.C.GREEN }
            end
            SMODS.destroy_cards(card, nil, nil, true)
            return { message = localize('k_drank_ex') }
        end
    end,
}

SMODS.Joker {
    key = "dieting",
    attributes = { "chips", "consumable" },
    name = "Dieting Joker",
    atlas = "jokers",
    pos = { x = 0, y = 6 },
    config = { extra = { chips_per_slot = 25 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local empty = G.smsn_tray and math.max(0, G.smsn_tray.config.card_limit - #G.smsn_tray.cards) or 0
        return { vars = { card.ability.extra.chips_per_slot, empty * card.ability.extra.chips_per_slot } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.smsn_tray then
            local empty = math.max(0, G.smsn_tray.config.card_limit - #G.smsn_tray.cards)
            if empty > 0 then
                return { chips = card.ability.extra.chips_per_slot * empty }
            end
        end
    end,
}

SMODS.Joker {
    key = "bountifuljoker",
    attributes = { "mult", "consumable" },
    name = "Bountiful Joker",
    atlas = "jokers",
    pos = { x = 7, y = 5 },
    pools = { smsn_berry_themed = true },
    config = { extra = { mult = 7 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 4,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult, (G.smsn_tray and #G.smsn_tray.cards or 0) * card.ability.extra.mult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.smsn_tray and #G.smsn_tray.cards > 0 then
            return { mult = #G.smsn_tray.cards * card.ability.extra.mult }
        end
    end,
}

SMODS.Joker {
    key = "peoplepleaser",
    attributes = { "face", "editions", "modify_card" },
    name = "People Pleaser",
    atlas = "jokers",
    pos = { x = 0, y = 10 },
    config = { extra = {} },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card) return { vars = {} } end,

    calculate = function(self, card, context)
        if context.after and not context.blueprint then
            local face_cards = {}
            for _, v in ipairs(context.scoring_hand) do
                if v:is_face() and (not v.edition or is_glazed(v)) then
                    face_cards[#face_cards + 1] = v
                end
            end

            if #face_cards > 0 then
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.2,
                    func = function()
                        play_sound("tarot1")
                        card:juice_up()
                        return true
                    end,
                }))
                for i = 1, #face_cards do
                    local percent = 1.15 - (i - 0.999) / (#face_cards - 0.998) * 0.3
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            face_cards[i]:flip()
                            play_sound("card1", percent)
                            face_cards[i]:juice_up(0.3, 0.3)
                            return true
                        end,
                    }))
                end
                for i = 1, #face_cards do
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.1,
                        func = function()
                            smsn_apply_random_glaze(face_cards[i])
                            return true
                        end,
                    }))
                end
                for i = 1, #face_cards do
                    local percent = 0.85 + (i - 0.999) / (#face_cards - 0.998) * 0.3
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            face_cards[i]:flip()
                            play_sound("tarot2", percent, 0.6)
                            face_cards[i]:juice_up(0.3, 0.3)
                            return true
                        end,
                    }))
                end
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.5,
                    func = function()
                        card_eval_status_text(card, "extra", nil, nil, nil, {
                            message = localize("k_m_smsn_glazed_ex"),
                            colour = G.C.FILTER,
                            card = card,
                        })
                        return true
                    end,
                }))
            end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "moobloom",
    attributes = { "chips", "perma_bonus", "modify_card", "consumable", "full_deck" },
    name = "Moobloom",
    atlas = "jokers",
    pos = { x = 1, y = 15 },
    pools = { smsn_berry_themed = true },
    config = { extra = { chips = 10 } },
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips } }
    end,

    calculate = function(self, card, context)
        if context.berry_activate then
            local target = pseudorandom_element(G.playing_cards, pseudoseed("smsn_moobloom"))
            if target then
                target.ability.perma_bonus = (target.ability.perma_bonus or 0) + card.ability.extra.chips
                target:juice_up(0.3, 0.3)
                return { message = localize("k_upgrade_ex"), colour = G.C.CHIPS, message_card = target }
            end
        end
    end,
}

SMODS.Joker {
    key = "uncrustable",
    attributes = { "mult", "scaling", "generation", "consumable" },
    name = "Uncrustable",
    atlas = "jokers",
    pos = { x = 0, y = 13 },
    config = { extra = { mult = 15, dec_mult = 3 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 4,
    blueprint_compat = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,
    pools = { smsn_berry_themed = true },

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        return { vars = { card.ability.extra.mult, card.ability.extra.dec_mult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { mult = card.ability.extra.mult }
        end

        if context.after and not context.blueprint then
            local _, dec = SMODS.scale_card(card, {
                ref_value = "mult",
                scalar_value = "dec_mult",
                operation = "-",
                no_message = true,
            })

            if card.ability.extra.mult <= 0 then
                SMODS.destroy_cards(card, nil, nil, true)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        local berry = SMSN_create_random_berry("smuckers_berry", "e_negative")
                        if berry then berry:juice_up(0.3, 0.5) end
                        return true
                    end,
                }))
                return { message = localize('k_eaten_ex'), colour = G.C.MULT }
            end
            return { message = "-" .. dec .. " Mult", colour = G.C.RED }
        end
    end,
}

SMODS.Joker {
    key = "secondhelping",
    attributes = { "retrigger", "consumable" },
    name = "Second Helping",
    atlas = "jokers",
    pos = { x = 3, y = 5 },
    config = { extra = { used_this_round = false } },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.using_consumeable and not card.ability.extra.used_this_round
            and context.consumeable and context.consumeable.ability and context.consumeable.ability.set == 'berry' then
            local center = context.consumeable.config.center
            if not (center.keep_on_use and center:keep_on_use(context.consumeable)) and center.use then
                card.ability.extra.used_this_round = true
                center:use(context.consumeable, context.area, context.consumeable)
                return { message = localize('k_again_ex'), colour = G.C.FILTER }
            end
        end

        if context.retrigger_joker_check and context.other_ret and not card.ability.extra.used_this_round
            and context.other_card and context.other_card.ability and context.other_card.ability.set == 'berry' then
            card.ability.extra.used_this_round = true
            return { repetitions = 1 }
        end
    end,
}

SMODS.Joker {
    key = "memory",
    attributes = { "generation", "consumable", "rank" },
    name = "Memory of Apprenticeship",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 0, y = 12 },
    config = {
        extra = {
            berries = 2,
            target_id = 11,
            target_rank = "Jack",
            rank_rolls = 0,
            rank_initialized = false,
        },
    },
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    add_to_deck = function(self, card, from_debuff)
        if not from_debuff and not card.ability.extra.rank_initialized then
            smsn_memory_roll_rank(card)
        end
    end,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.berries, localize(card.ability.extra.target_rank or "Jack", "ranks") } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == "unscored"
            and context.other_card:get_id() == card.ability.extra.target_id and not context.blueprint then
            local created = 0
            for i = 1, card.ability.extra.berries do
                if not SMSN_has_berry_space() then break end
                created = created + 1
                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMSN_create_random_berry("memory_" .. i, nil, true)
                        G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                        return true
                    end,
                }))
            end
            smsn_memory_roll_rank(card)

            return {
                message = created > 0
                    and localize { type = "variable", key = "a_berries", vars = { created } }
                    or localize("k_no_room_ex"),
                colour = created > 0 and G.C.PURPLE or G.C.RED,
                card = card,
            }
        end
    end,
}

SMODS.DynaTextEffect {
    key = "shaking",
    func = function(dynatext, index, letter)
        letter.offset.x = (love.math.random() * 2 - 1) * 5
        letter.offset.y = (love.math.random() * 2 - 1) * 5
    end,
}

SMODS.Joker {
    key = "cannery",
    attributes = { "discard", "seals", "chance", "modify_card" },
    name = "Cannery",
    pools = { smsn_berry_themed = true },
    atlas = "jokers",
    pos = { x = 1, y = 7 },
    config = { extra = { odds = 5 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "cannery")
        return { vars = { num, den } }
    end,

    calculate = function(self, card, context)
        if context.discard and not context.other_card.debuff and not context.other_card.seal
            and SMODS.pseudorandom_probability(card, "cannery", 1, card.ability.extra.odds) then
            local conv_card = context.other_card
            G.E_MANAGER:add_event(Event({
                trigger = "before",
                delay = 0.2,
                func = function()
                    play_sound('tarot1')
                    card:juice_up()
                    return true
                end,
            }))
            G.E_MANAGER:add_event(Event({
                trigger = "before",
                delay = 0.4,
                func = function()
                    conv_card:set_seal("smsn_freshness", nil, true)
                    return true
                end,
            }))
        end
    end,
    credits = { art = "sappy", code = "ghost" },
}

SMODS.Joker {
    key = "mintjams",
    attributes = { "mult", "chance", "generation", "consumable" },
    name = "Mint Jams",
    pronouns = "he_they",
    atlas = "jokers",
    pos = { x = 6, y = 1 },
    config = { extra = { mult = 2, odds = 4, berries_created = 0, berries_needed = 4, eaten = false } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'smsn_mintjams')
        return {
            vars = {
                card.ability.extra.mult,
                num,
                den,
                card.ability.extra.berries_created,
                card.ability.extra.berries_needed,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not card.ability.extra.eaten
            and next(SMODS.get_enhancements(context.other_card) or {}) == nil then
            local created_berry = SMSN_has_berry_space()
                and SMODS.pseudorandom_probability(card, 'smsn_mintjams', 1, card.ability.extra.odds)
            local eaten = false

            if created_berry then
                card.ability.extra.berries_created = card.ability.extra.berries_created + 1
                eaten = card.ability.extra.berries_created >= card.ability.extra.berries_needed
                card.ability.extra.eaten = eaten
                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMSN_create_random_berry('smsn_mintjams', nil, true)
                        G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                        if eaten then card:start_dissolve() end
                        return true
                    end,
                }))
            end

            return {
                mult = card.ability.extra.mult,
                message = eaten and localize('k_eaten_ex') or (created_berry and localize('k_plus_berry') or nil),
                colour = created_berry and (eaten and G.C.RED or G.C.SECONDARY_SET.Tarot) or nil,
                card = card,
            }
        end
    end,
}

SMODS.Joker {
    key = "airfreshener",
    attributes = { "generation", "consumable" },
    name = "Air Freshener",
    pronouns = "it_its",
    atlas = "jokers",
    pos = { x = 5, y = 2 },
    pools = { smsn_berry_themed = true },
    config = { extra = { amount = 2 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.amount } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint and G.smsn_tray then
            local amount = math.min(
                card.ability.extra.amount,
                math.max(0, G.smsn_tray.config.card_limit - #G.smsn_tray.cards - (G.GAME.smsn_berry_buffer or 0))
            )
            if amount == 0 then return end

            G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + amount
            G.E_MANAGER:add_event(Event({
                func = function()
                    for i = 1, amount do
                        SMSN_create_random_berry("smsn_airfreshener", nil, true)
                    end
                    G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or amount) - amount)
                    return true
                end,
            }))
        end
    end,
}

SMODS.Joker {
    key = "finewine",
    attributes = { "consumable", "scaling", "chips", "mult", "xchips", "xmult" },
    name = "Fine Wine",
    atlas = "jokers",
    pos = { x = 7, y = 12 },
    pools = { smsn_berry_themed = true },
    config = { extra = { age_gain = 0.1, max_age = 1 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.age_gain * 100, card.ability.extra.max_age * 100 } }
    end,

    calculate = function(self, card, context)
        if not (context.end_of_round and context.main_eval and not context.game_over and G.smsn_tray) then
            return
        end

        local aged = {}
        local maximum = card.ability.extra.max_age
        for _, berry in ipairs(G.smsn_tray.cards) do
            if SMSN_can_age_berry(berry) and SMSN_get_berry_age(berry) < maximum then
                berry.ability.smsn_aging_bonus = SMSN_get_berry_age(berry)
                SMODS.scale_card(berry, {
                    ref_table = berry.ability,
                    ref_value = "smsn_aging_bonus",
                    scalar_table = card.ability.extra,
                    scalar_value = "age_gain",
                    operation = function(ref_table, ref_value, initial, change)
                        ref_table[ref_value] = math.min(maximum, initial + change)
                    end,
                    no_message = true,
                })
                aged[#aged + 1] = berry
            end
        end

        if #aged == 0 then return end

        local seq = "fine_wine_" .. tostring(card.unique_val or card.ID or card)
        SMSN_begin_tray_sequence(seq, 0.7)

        for _, berry in ipairs(aged) do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    if berry and not berry.REMOVED then
                        berry:juice_up(0.3, 0.3)
                        card_eval_status_text(berry, "extra", nil, nil, nil, {
                            message = localize("k_smsn_aged"),
                            colour = G.C.PURPLE,
                        })
                    end
                    return true
                end,
            }))
        end

        SMSN_release_tray_after(seq, 0.6)
        return { message = localize("k_smsn_aged"), colour = G.C.PURPLE }
    end,
}

SMODS.Joker {
    key = "sticker",
    attributes = { "seals", "modify_card", "consumable" },
    name = "Scented Sticker",
    pronouns = "it_its",
    atlas = "jokers",
    pos = { x = 1, y = 4 },
    config = { extra = { used_this_round = false } },
    rarity = 2,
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

        if context.berry_activate and not context.blueprint and not card.ability.extra.used_this_round then
            card.ability.extra.used_this_round = true
            local target = G.hand and G.hand.cards[1]
            local seal = target and SMODS.poll_seal {
                guaranteed = true,
                key = "smsn_scented_sticker",
                type_key = "smsn_scented_sticker_type",
            }
            if not seal then return end

            G.E_MANAGER:add_event(Event({
                func = function()
                    target:set_seal(seal, nil, true)
                    target:juice_up(0.3, 0.5)
                    play_sound("tarot1")
                    return true
                end,
            }))

            return { message = localize("k_smsn_sealed_ex"), colour = G.C.PURPLE }
        end
    end,
}

SMODS.Joker {
    key = "compost",
    attributes = { "on_sell", "sell_value", "joker", "consumable" },
    name = "Compost Bin",
    pronouns = "it_its",
    atlas = "jokers",
    pos = { x = 0, y = 7 },
    pools = { smsn_berry_themed = true },
    config = { extra = { sell_value = 2 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.sell_value } }
    end,

    calculate = function(self, card, context)
        if context.selling_card and not context.blueprint and context.card.ability.set == "berry" then
            local non_eternal, other = {}, {}
            for _, joker in ipairs(G.jokers.cards) do
                if joker ~= card then
                    other[#other + 1] = joker
                    if not SMODS.is_eternal(joker) then
                        non_eternal[#non_eternal + 1] = joker
                    end
                end
            end
            if #other == 0 then return end

            local target = pseudorandom_element(#non_eternal > 0 and non_eternal or other, pseudoseed("smsn_compost"))
            target.ability.extra_value = (target.ability.extra_value or 0) + card.ability.extra.sell_value
            target:set_cost()
            target:juice_up(0.3, 0.3)

            return { message = localize("k_val_up"), colour = G.C.MONEY, message_card = target }
        end
    end,
}

SMODS.Sound {
    key = "cherrybomb",
    path = "smsn_cherrybomb.ogg",
    replace = true,
}

SMODS.Joker {
    key = "cherrybomb",
    attributes = { "xmult", "chance" },
    name = "Cherry Bomb",
    atlas = "jokers",
    pos = { x = 4, y = 9 },
    pools = { smsn_berry_themed = true },
    config = { extra = { xmult = 3, odds = 5 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 6,
    blueprint_compat = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "cherrybomb")
        return { vars = { card.ability.extra.xmult, num, den } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { xmult = card.ability.extra.xmult }
        end

        if context.end_of_round and context.cardarea == G.jokers and not context.blueprint
            and SMODS.pseudorandom_probability(card, "cherrybomb", 1, card.ability.extra.odds) then
            G.E_MANAGER:add_event(Event({
                func = function()
                    play_sound("smsn_cherrybomb", 1, 0.8)
                    card:start_dissolve()
                    return true
                end,
            }))
            return { message = localize("k_smsn_kaboom_ex"), colour = G.C.RED }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "americanbrunch",
    attributes = { "generation", "consumable", "suit" },
    name = "American Brunch",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 3, y = 12 },
    pools = { smsn_berry_themed = true },
    config = { extra = { suits = 3 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.suits } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            local suits = 0
            for k in pairs(SMODS.Suits) do
                for _, played_card in ipairs(context.full_hand) do
                    if played_card:is_suit(k) then
                        suits = suits + 1
                        break
                    end
                end
            end

            if suits >= card.ability.extra.suits then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        for i, berry_key in ipairs({
                            SMSN_poll_berry("americanbrunch_fermenting", { role = "fermenting" }),
                            SMSN_poll_berry("americanbrunch_random", { exclude_role = "fermenting" }),
                        }) do
                            if berry_key and SMSN_has_berry_space() then
                                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
                                SMODS.add_card {
                                    set = "berry",
                                    key = berry_key,
                                    area = G.smsn_tray,
                                    key_append = "americanbrunch_" .. i,
                                }
                                G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                            end
                        end
                        return true
                    end,
                }))
                return { message = "Brunch Served!", colour = G.C.PURPLE, card = card }
            end
        end
    end,
    credits = { art = "Gud" },
}

SMODS.Joker {
    key = "razzby",
    attributes = { "generation", "consumable", "editions" },
    name = "Black Razzby",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 5, y = 8 },
    pools = { bugsnax = true, smsn_berry_themed = true },
    config = { extra = { berries = 3 } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        return { vars = { card.ability.extra.berries } }
    end,

    calculate = function(self, card, context)
        local triggered = (context.remove_playing_cards and not context.blueprint and #context.removed > 0)
            or (context.joker_type_destroyed and not context.blueprint and context.card
                and context.card.ability and context.card.ability.set == 'Joker')

        if triggered then
            local created = 0
            for _ = 1, card.ability.extra.berries do
                if not SMSN_has_berry_space() then break end
                created = created + 1
                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
            end

            if created > 0 then
                local neg_index = pseudorandom("smsn_razzby_negative", 1, created)
                for index = 1, created do
                    local edition = index == neg_index and "e_negative" or nil
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMSN_create_random_berry("smsn_razzby_" .. index, edition, true)
                            G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                            return true
                        end,
                    }))
                end
                return {
                    message = localize { type = 'variable', key = 'a_berries', vars = { created } },
                    colour = G.C.PURPLE,
                }
            end
        end
    end,
}

SMODS.Joker {
    key = "strawberrygirl",
    attributes = { "chance", "generation", "consumable", "rank", "queen" },
    name = "Strawberry Girl",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 1, y = 13 },
    pools = { smsn_berry_themed = true },
    config = { extra = { odds = 2 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 6,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_strawberry
        return { vars = { G.GAME and G.GAME.probabilities.normal or 1, card.ability.extra.odds } }
    end,

    calculate = function(self, card, context)
        if context.individual and (context.cardarea == G.play or context.cardarea == G.hand)
            and context.other_card:get_id() == 12 and not context.blueprint
            and SMODS.pseudorandom_probability(card, 'smsn_strawberrygirl', G.GAME.probabilities.normal, card.ability.extra.odds)
            and SMSN_has_berry_space() then
            G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card {
                        key = 'c_smsn_strawberry',
                        area = G.smsn_tray,
                        key_append = 'smsn_strawberrygirl',
                    }
                    G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                    return true
                end,
            }))
            return { message = "Strawberry!", colour = G.C.RED, card = card }
        end
    end,
    credits = { art = "Maridaka" },
}

SMODS.Joker {
    key = "strabby",
    attributes = { "xmult", "scaling", "consumable", "destroy_card", "position" },
    name = "Strabby",
    atlas = "jokers",
    pos = { x = 3, y = 8 },
    pools = { bugsnax = true, smsn_berry_themed = true },
    config = { extra = { added_xmult = 0.25, current_xmult = 1 } },
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.added_xmult, card.ability.extra.current_xmult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and card.ability.extra.current_xmult > 1 then
            return { xmult = card.ability.extra.current_xmult }
        end

        if context.berry_activate and not context.blueprint then
            SMODS.scale_card(card, {
                ref_value = "current_xmult",
                scalar_value = "added_xmult",
                message_key = "a_xmult",
                message_colour = G.C.MULT,
            })
        end

        if context.ante_change and context.ante_end and context.ante_change > 0 and not context.blueprint then
            local target = card
            for index, joker in ipairs(G.jokers.cards) do
                if joker == card then
                    target = G.jokers.cards[index + 1] or card
                    break
                end
            end

            if next(SMODS.destroy_cards(target, { delay = 0.2 })) then
                return { message = localize("k_eaten_ex"), colour = G.C.RED }
            end
            return { message = localize("k_safe_ex"), colour = G.C.GREEN }
        end
    end,
}

SMODS.Joker {
    key = "chantilly",
    attributes = { "xmult", "consumable" },
    name = "Chantilly Cake",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 2, y = 6 },
    pools = { smsn_berry_themed = true },
    rarity = 2,
    cost = 8,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    calculate = function(self, card, context)
        if context.joker_main then
            local types, count = {}, 0
            for _, v in ipairs(G.consumeables.cards) do
                if v.ability and v.ability.set and not types[v.ability.set] then
                    types[v.ability.set] = true
                    count = count + 1
                end
            end
            for _, v in ipairs(G.smsn_tray and G.smsn_tray.cards or {}) do
                if v.ability and v.ability.set and not types[v.ability.set] then
                    types[v.ability.set] = true
                    count = count + 1
                end
            end
            if count > 1 then
                return { xmult = count }
            end
        end
    end,
}

SMODS.Joker {
    key = "pepperjelly",
    attributes = { "xmult", "consumable", "destroy_card" },
    name = "Ghost Pepper Jelly",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 0, y = 4 },
    pools = { smsn_berry_themed = true },
    config = { extra = { xmult_per_berry = 0.5 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.xmult_per_berry,
                1 + (G.smsn_tray and #G.smsn_tray.cards or 0) * card.ability.extra.xmult_per_berry,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.smsn_tray and #G.smsn_tray.cards > 0 then
            return { xmult = 1 + #G.smsn_tray.cards * card.ability.extra.xmult_per_berry }
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint and G.smsn_tray then
            local candidates = {}
            for _, berry in ipairs(G.smsn_tray.cards) do
                if berry.ability and berry.ability.set == "berry" and not berry.getting_sliced
                    and not SMODS.is_eternal(berry, { destroy_cards = true }) then
                    candidates[#candidates + 1] = berry
                end
            end

            if #candidates > 0 then
                SMSN_reveal_tray_for(1.2)
                if next(SMODS.destroy_cards(
                    pseudorandom_element(candidates, pseudoseed("smsn_pepperjelly_eat")),
                    { delay = 0.5, colours = { G.C.RED } }
                )) then
                    return { message = localize("k_eaten_ex"), colour = G.C.RED }
                end
            end
        end
    end,
}

SMODS.Joker {
    key = "commonrambley",
    attributes = { "hand_type", "face", "generation", "consumable" },
    name = "Rambley Railroad",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 2, y = 13 },
    pools = { rambley = true, smsn_berry_themed = true },
    config = { extra = { used_this_round = false } },
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        if not card.fake_card then info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_rambleberry end
        return {}
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.joker_main and not context.blueprint
            and not card.ability.extra.used_this_round and next(context.poker_hands["Straight"]) then
            for _, playing_card in ipairs(context.scoring_hand) do
                if playing_card:is_face() then
                    card.ability.extra.used_this_round = true
                    if SMSN_create_rambleberries(1, "commonrambley") == 0 then
                        return { message = localize("k_no_room_ex") }
                    end
                    if SMSN_rambley_companion_event then
                        SMSN_rambley_companion_event("common_rambley", true)
                    end
                    return { message = localize("k_plus_commonrambley"), colour = G.C.SECONDARY_SET.berry }
                end
            end
        end
    end,
    credits = { character = "rambley", art = "vega" },
}

SMODS.Joker {
    key = "uncommonrambley",
    attributes = { "economy", "generation", "consumable", "scaling", "reset", "ante" },
    name = "Rambley RFRSHR",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { rambley = true, smsn_berry_themed = true },
    config = { extra = { money = 6, base_money = 6, money_increase = 2 } },
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        if not card.fake_card then info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_rambleberry end
        return { vars = { card.ability.extra.money, card.ability.extra.money_increase } }
    end,

    calculate = function(self, card, context)
        if context.smsn_rambley_spend and context.rambley_card == card and not context.blueprint
            and G.GAME.dollars - G.GAME.bankrupt_at >= card.ability.extra.money and SMSN_has_berry_space() then
            ease_dollars(-card.ability.extra.money)
            SMSN_create_rambleberries(1, "uncommonrambley")
            SMODS.scale_card(card, { ref_value = "money", scalar_value = "money_increase", no_message = true })
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("uncommon_rambley", true)
            end
            return { message = localize("k_plus_uncommonrambley"), colour = G.C.SECONDARY_SET.berry }
        end

        if context.ante_change and context.ante_end and context.ante_change > 0 and not context.blueprint
            and card.ability.extra.money ~= card.ability.extra.base_money then
            SMODS.reset_card(card, { ref_value = "money", reset_value = card.ability.extra.base_money })
        end
    end,
    credits = { character = { "rambley", "JakeNeutron" }, code = "ghost" },
}

SMODS.Joker {
    key = "rarerambley",
    attributes = { "chance", "generation", "consumable", "booster" },
    name = "Rambley Rush",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 4, y = 1 },
    soul_pos = { x = 5, y = 1 },
    pools = { rambley = true, smsn_berry_themed = true },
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
        if not card.fake_card then info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_rambleberry end
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "smsn_rarerambley")
        return { vars = { num, den } }
    end,

    calculate = function(self, card, context)
        if context.open_booster and SMODS.pseudorandom_probability(card, "smsn_rarerambley", 1, card.ability.extra.odds) then
            if SMSN_create_rambleberries(1, "rarerambley") == 0 then
                return { message = localize("k_no_room_ex") }
            end
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("rare_rambley", true)
            end
            return { message = localize("k_plus_rarerambley"), colour = G.C.SECONDARY_SET.berry }
        end
    end,
    credits = { character = { "rambley", "JakeNeutron" }, code = "ghost" },
}

SMODS.Joker {
    key = "legendaryrambley",
    attributes = { "copying", "balance", "scaling", "consumable", "joker", "generation", "economy", "booster", "chance", "hand_type", "face", "sell_value", "on_sell", "prevents_death" },
    name = "Rambley The Raccoon",
    pronouns = "he_him",
    pools = { rambley = true, smsn_berry_themed = true },
    atlas = "jokers",
    pos = { x = 3, y = 3 },
    soul_pos = { x = 4, y = 3 },
    config = {
        extra = {
            money = 6,
            base_money = 6,
            money_increase = 2,
            railroad_used_this_round = false,
            retro_packs = 3,
            retro_packs_opened = 0,
            sell_value = 2,
            berries = 2,
            rambleberries_created = false,
            added_balance = 5,
            current_balance = 5,
        },
    },
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    unlocked = false,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    check_for_unlock = function(self, args)
        return args.type == "smsn_berry_used" and G.GAME and (G.GAME.smsn_rambleberries_used or 0) >= 3
    end,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_rambleberry
        info_queue[#info_queue + 1] = G.P_CENTERS.j_smsn_commonrambley
        info_queue[#info_queue + 1] = G.P_CENTERS.j_smsn_uncommonrambley
        info_queue[#info_queue + 1] = G.P_CENTERS.j_smsn_rarerambley
        if SMSN_shitpost_items_enabled() then
            info_queue[#info_queue + 1] = G.P_CENTERS.j_smsn_rambleydumpy
        end
        return {
            key = SMSN_shitpost_items_enabled() and "j_smsn_legendaryrambley" or "j_smsn_legendaryrambley_no_dumpy",
            vars = { card.ability.extra.current_balance, card.ability.extra.added_balance },
        }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.railroad_used_this_round = false
        end

        if context.joker_main then
            local ret = { smsn_balance_percent = card.ability.extra.current_balance * 0.01 }
            if not card.ability.extra.railroad_used_this_round and next(context.poker_hands["Straight"]) then
                for _, playing_card in ipairs(context.scoring_hand) do
                    if playing_card:is_face() then
                        card.ability.extra.railroad_used_this_round = true
                        if SMSN_rambley_companion_event then
                            SMSN_rambley_companion_event("railroad")
                        end
                        ret.message = SMSN_create_rambleberries(1, "legendary_commonrambley") > 0
                            and localize("k_plus_legendaryrambley") or localize("k_no_room_ex")
                        ret.colour = G.C.SECONDARY_SET.berry
                        break
                    end
                end
            end
            return ret
        end

        if context.smsn_rambley_spend and context.rambley_card == card and not context.blueprint
            and G.GAME.dollars - G.GAME.bankrupt_at >= card.ability.extra.money and SMSN_has_berry_space() then
            ease_dollars(-card.ability.extra.money)
            SMSN_create_rambleberries(1, "legendary_uncommonrambley")
            SMODS.scale_card(card, { ref_value = "money", scalar_value = "money_increase", no_message = true })
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("uncommon_rambley", true)
            end
            return { message = localize("k_plus_legendaryrambley"), colour = G.C.SECONDARY_SET.berry }
        end

        if context.ante_change and context.ante_end and context.ante_change > 0 and not context.blueprint
            and card.ability.extra.money ~= card.ability.extra.base_money then
            SMODS.reset_card(card, { ref_value = "money", reset_value = card.ability.extra.base_money })
        end

        if context.open_booster and not context.blueprint then
            card.ability.extra.retro_packs_opened = math.min(
                card.ability.extra.retro_packs_opened + 1,
                card.ability.extra.retro_packs
            )
            if card.ability.extra.retro_packs_opened < card.ability.extra.retro_packs then
                return {
                    message = card.ability.extra.retro_packs_opened .. "/" .. card.ability.extra.retro_packs,
                    colour = G.C.SECONDARY_SET.berry,
                }
            end
            if SMSN_create_rambleberries(1, "legendary_rarerambley") == 0 then
                return { message = localize("k_no_room_ex") }
            end
            card.ability.extra.retro_packs_opened = 0
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("rare_rambley", true)
            end
            return { message = localize("k_plus_legendaryrambley"), colour = G.C.SECONDARY_SET.berry }
        end

        if SMSN_shitpost_items_enabled() and context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
            card.ability.extra_value = card.ability.extra_value or 0
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_table = card.ability.extra,
                scalar_value = "sell_value",
                scaling_message = { message = localize("k_val_up"), colour = G.C.MONEY },
            })
            card:set_cost()
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("dumpy_value", true)
            end
        end

        if SMSN_shitpost_items_enabled() and context.selling_self and not card.ability.extra.rambleberries_created then
            card.ability.extra.rambleberries_created = true
            return {
                message = SMSN_create_rambleberries(card.ability.extra.berries, "legendary_rambleydumpy_sold") > 0
                    and localize("k_plus_legendaryrambley") or localize("k_no_room_ex"),
                colour = G.C.SECONDARY_SET.berry,
            }
        end

        if SMSN_shitpost_items_enabled() and context.joker_type_destroyed and context.card == card
            and not card.ability.extra.rambleberries_created then
            card.ability.extra.rambleberries_created = true
            return {
                message = SMSN_create_rambleberries(card.ability.extra.berries, "legendary_rambleydumpy_destroyed") > 0
                    and localize("k_plus_legendaryrambley") or localize("k_no_room_ex"),
                colour = G.C.SECONDARY_SET.berry,
            }
        end

        if SMSN_shitpost_items_enabled() and context.end_of_round and context.game_over and context.main_eval and not context.blueprint then
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("dumpy_save")
            end
            G.E_MANAGER:add_event(Event({
                func = function()
                    G.hand_text_area.blind_chips:juice_up()
                    G.hand_text_area.game_chips:juice_up()
                    play_sound("tarot1")
                    SMODS.destroy_cards(card, { bypass_eternal = true })
                    return true
                end,
            }))
            return {
                message = localize("k_saved_ex"),
                saved = "Saved by Rambley the Raccoon",
                colour = G.C.RED,
            }
        end

        if context.using_consumeable and context.consumeable.config.center.key == "c_smsn_rambleberry"
            and not context.blueprint and card.ability.extra.current_balance < 100 then
            SMODS.scale_card(card, {
                ref_value = "current_balance",
                scalar_value = "added_balance",
                operation = function(ref_table, ref_value, initial, change)
                    ref_table[ref_value] = math.min(initial + change, 100)
                end,
            })
        end
    end,
    credits = { character = { "rambley", "JakeNeutron" }, code = "ghost" },
}

SMODS.Joker {
    key = "fortunecookie",
    attributes = { "food", "economy", "scaling", "tarot", "consumable", "generation" },
    name = "Fortune Cookie",
    atlas = "jokers",
    pos = { x = 1, y = 6 },
    pools = { Food = true, smsn_sticky = true },
    config = { extra = { money = 6, decrease = 2 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 6,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.c_devil
        return { vars = { card.ability.extra.money, card.ability.extra.decrease } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and not context.individual and not context.repetition and not context.blueprint and card.ability.extra.money <= 0 then
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        local new_card = create_card("Tarot", G.consumables, nil, nil, nil, nil, "c_devil", "fortunecookie")
                        new_card:add_to_deck()
                        G.consumeables:emplace(new_card)
                        G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                        new_card:juice_up(0.3, 0.5)
                        return true
                    end,
                }))
            end
            card:start_dissolve()
            return { message = localize("k_eaten_ex"), colour = G.C.FILTER }
        end
    end,

    calc_dollar_bonus = function(self, card)
        local bonus = card.ability.extra.money
        SMODS.scale_card(card, { ref_value = "money", scalar_value = "decrease", operation = "-", no_message = true })
        return bonus
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "goldentooth",
    attributes = { "chance", "full_deck", "enhancements", "modify_card", "shop" },
    name = "Golden Tooth",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 0, y = 5 },
    config = { extra = { odds = 3 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 5,
    pools = { smsn_sticky = true },
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "goldentooth")
        return { vars = { num, den } }
    end,

    calculate = function(self, card, context)
        if context.buying_card and not context.buying_self
            and SMODS.pseudorandom_probability(card, "goldentooth", 1, card.ability.extra.odds) then
            local eligible = {}
            for _, playing_card in ipairs(G.playing_cards or {}) do
                if next(SMODS.get_enhancements(playing_card) or {}) == nil then
                    eligible[#eligible + 1] = playing_card
                end
            end

            local chosen_card = pseudorandom_element(eligible, pseudoseed('smsn_goldentooth_card'))
            if chosen_card then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        chosen_card:set_ability(G.P_CENTERS.m_gold, nil, true)
                        chosen_card:juice_up(0.3, 0.3)
                        return true
                    end,
                }))
                return { message = localize('k_gold'), colour = G.C.MONEY }
            end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "piggybank",
    attributes = { "scaling", "sell_value", "enhancements" },
    name = "Piggy Bank",
    atlas = "jokers",
    pos = { x = 6, y = 2 },
    pools = { smsn_sticky = true },
    config = { extra = { sell_value = 2 } },
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    enhancement_gate = 'm_gold',
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.sell_value } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.end_of_round and context.cardarea == G.hand
            and not context.blueprint and SMODS.has_enhancement(context.other_card, 'm_gold') then
            card.ability.extra_value = card.ability.extra_value or 0
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_table = card.ability.extra,
                scalar_value = "sell_value",
                scaling_message = { message = localize("k_val_up"), colour = G.C.MONEY },
            })
            card:set_cost()
        end
    end,
}

SMODS.Joker {
    key = "coughdrops",
    attributes = { "food", "generation", "playing_card", "enhancements", "full_deck" },
    name = "Honey Cough Drops",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 7, y = 6 },
    pools = { Food = true, smsn_sticky = true },
    config = { extra = { rounds = 3, rounds_left = 3 } },
    rarity = 2,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.rounds, card.ability.extra.rounds_left } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind then
            smsn_add_gold_cards(1, context.blueprint_card or card)
            if not context.blueprint then
                card.ability.extra.rounds_left = card.ability.extra.rounds_left - 1
                if card.ability.extra.rounds_left <= 0 then
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.2,
                        func = function()
                            card:start_dissolve()
                            return true
                        end,
                    }))
                    return { message = localize("k_eaten_ex"), colour = G.C.FILTER }
                end
                return { message = tostring(card.ability.extra.rounds_left), colour = G.C.FILTER }
            end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "mouse",
    attributes = { "economy", "discard", "enhancements" },
    name = "Mouse Joker",
    atlas = "jokers",
    pos = { x = 1, y = 5 },
    display_size = { w = 71 * 0.7, h = 95 * 0.7 },
    config = { extra = { dollars = 8, used_this_round = false } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    enhancement_gate = 'm_gold',
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,
    pools = { smsn_sticky = true },

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.dollars } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.discard and not context.blueprint and not card.ability.extra.used_this_round
            and #context.full_hand == 1 and SMODS.has_enhancement(context.other_card, "m_gold") then
            card.ability.extra.used_this_round = true
            return { dollars = card.ability.extra.dollars }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "honeycombtoffee",
    attributes = { "food", "xmult", "enhancements", "chance", "modify_card" },
    name = "Honeycomb Toffee",
    pronouns = "she_they",
    enhancement_gate = "m_gold",
    atlas = "jokers",
    pos = { x = 4, y = 2 },
    pools = { Food = true, smsn_sticky = true },
    rarity = 2,
    cost = 6,
    config = { extra = { xmult = 3, odds = 2 } },
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        info_queue[#info_queue + 1] = { set = "Other", key = "smsn_fix_quantum_enhancements" }
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "smsn_honeycombtoffee_break")
        return { vars = { card.ability.extra.xmult, num, den } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card.config.center == G.P_CENTERS.m_gold then
            return { xmult = card.ability.extra.xmult }
        end

        if context.destroy_card and context.cardarea == G.play and not context.blueprint
            and context.destroy_card.config.center == G.P_CENTERS.m_gold
            and SMODS.pseudorandom_probability(card, "smsn_honeycombtoffee_break", 1, card.ability.extra.odds) then
            return { remove = true }
        end
    end,
    credits = { code = "sappy" },
}

SMODS.Joker {
    key = "hothoney",
    attributes = { "enhancements", "perma_bonus", "mult", "economy", "modify_card" },
    name = "Hot Honey",
    pronouns = "he_it",
    atlas = "jokers",
    pos = { x = 1, y = 1 },
    pools = { smsn_sticky = true },
    config = { extra = { mult = 8, held_value_loss = 1 } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    enhancement_gate = 'm_gold',
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.mult, card.ability.extra.held_value_loss } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint
            and SMODS.has_enhancement(context.other_card, 'm_gold')
            and (context.other_card.ability.h_dollars or 0) >= card.ability.extra.held_value_loss then
            context.other_card.ability.h_dollars = math.max(0, (context.other_card.ability.h_dollars or 0) - card.ability.extra.held_value_loss)
            context.other_card.ability.perma_mult = (context.other_card.ability.perma_mult or 0) + card.ability.extra.mult
            return { message = localize('k_upgrade_ex'), colour = G.C.MULT }
        end
    end,
}

SMODS.Joker {
    key = "honeybutterchips",
    attributes = { "food", "xchips", "scaling", "enhancements" },
    name = "Honey Butter Chips",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 6, y = 6 },
    pools = { Food = true, smsn_sticky = true },
    enhancement_gate = 'm_gold',
    config = { extra = { bonus = 2, decay = 0.1 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 6,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.bonus, card.ability.extra.decay } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and SMODS.has_enhancement(context.other_card, 'm_gold') then
            for _, scoring_card in ipairs(context.scoring_hand) do
                if SMODS.has_enhancement(scoring_card, 'm_gold') then
                    if scoring_card ~= context.other_card then return end
                    break
                end
            end

            local current = card.ability.extra.bonus
            if not context.blueprint then
                SMODS.scale_card(card, { ref_value = "bonus", scalar_value = "decay", operation = "-", no_message = true })
                if card.ability.extra.bonus <= 1 then
                    SMODS.destroy_cards(card, nil, nil, true)
                    return { message = localize('k_eaten_ex'), colour = G.C.FILTER, xchips = current }
                end
            end
            return { xchips = current }
        end
    end,
}

SMODS.Joker {
    key = "golddigger",
    attributes = { "discard", "rank", "enhancements", "modify_card", "full_deck" },
    name = "Gold Digger",
    pronouns = "any_all",
    atlas = "jokers",
    pos = { x = 6, y = 5 },
    pools = { warioware = true, smsn_sticky = true },
    config = { extra = { used_this_round = false, awaiting_discard_draw = false } },
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    set_ability = function(self, card, initial, delay_sprites)
        if not G.GAME.current_round.smsn_golddigger then reset_smsn_golddigger() end
    end,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { localize((G.GAME.current_round.smsn_golddigger or { rank = 'Ace' }).rank, 'ranks') } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
            card.ability.extra.awaiting_discard_draw = false
        end

        if context.pre_discard and not context.blueprint and not card.ability.extra.used_this_round then
            card.ability.extra.awaiting_discard_draw = true
        end

        if context.hand_drawn and card.ability.extra.awaiting_discard_draw
            and not card.ability.extra.used_this_round and not context.blueprint then
            card.ability.extra.awaiting_discard_draw = false
            if G.GAME.current_round.smsn_golddigger then
                for _, drawn_card in ipairs(context.hand_drawn) do
                    if not SMODS.has_no_rank(drawn_card) and drawn_card:get_id() == G.GAME.current_round.smsn_golddigger.id then
                        card.ability.extra.used_this_round = true
                        drawn_card:set_ability(G.P_CENTERS.m_gold, nil, true)
                        drawn_card:juice_up(0.3, 0.3)
                        play_sound('tarot1', 1, 0.8)
                        return { message = localize('k_gold'), colour = G.C.MONEY, message_card = drawn_card }
                    end
                end
            end
        end

        if context.end_of_round and context.cardarea == G.jokers and not context.blueprint then
            card.ability.extra.awaiting_discard_draw = false
        end
    end,
}

SMODS.Joker {
    key = "beehive",
    attributes = { "economy", "enhancements", "perma_bonus", "modify_card" },
    name = "Beehive",
    pronouns = "they_them",
    atlas = "jokers",
    pos = { x = 2, y = 2 },
    soul_pos = { x = 3, y = 2 },
    config = { extra = { bonus = 2 } },
    rarity = 2,
    cost = 7,
    pools = { smsn_sticky = true },
    enhancement_gate = "m_gold",
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.bonus } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            local golds = {}
            for _, held_card in ipairs(G.hand.cards) do
                if SMODS.has_enhancement(held_card, 'm_gold') then
                    golds[#golds + 1] = held_card
                end
            end

            local chosen = pseudorandom_element(golds, pseudoseed('smsn_beehive'))
            if chosen then
                chosen.ability.h_dollars = (chosen.ability.h_dollars or 0) + card.ability.extra.bonus
                chosen:juice_up(0.3, 0.3)
                return { message = localize('k_upgrade_ex'), colour = G.C.MONEY, message_card = chosen }
            end
        end
    end,
}

SMODS.Joker {
    key = "koban",
    attributes = { "mod_chance", "enhancements" },
    name = "Koban",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 5, y = 6 },
    pools = { smsn_sticky = true },
    config = { extra = { req = 2, bonus = 1 } },
    rarity = 3,
    cost = 9,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    enhancement_gate = 'm_gold',
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local num = SMODS.get_probability_vars(card, card.ability.extra.bonus, 1, 'smsn_koban_ui')
        return { vars = { card.ability.extra.req, num, math.floor(koban_gold_count() / card.ability.extra.req) * num } }
    end,

    calculate = function(self, card, context)
        if context.mod_probability and not context.blueprint and context.identifier ~= 'smsn_koban_ui' then
            local bonus = math.floor(koban_gold_count() / card.ability.extra.req) * card.ability.extra.bonus
            if bonus > 0 then
                return { numerator = context.numerator + bonus }
            end
        end
    end,
}

SMODS.Joker {
    key = "honeyjar",
    attributes = { "chance", "enhancements", "editions", "seals", "modify_card" },
    name = "Honey Jar",
    pronouns = "she_it",
    atlas = "jokers",
    pos = { x = 6, y = 3 },
    pools = { smsn_sticky = true },
    config = { extra = { glaze_odds = 3, gold_odds = 6, seal_odds = 6 } },
    rarity = 2,
    cost = 8,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local num, glaze = SMODS.get_probability_vars(card, 1, card.ability.extra.glaze_odds, 'smsn_honeyglaze')
        local _, gold = SMODS.get_probability_vars(card, 1, card.ability.extra.gold_odds, 'smsn_honeygold')
        local _, seal = SMODS.get_probability_vars(card, 1, card.ability.extra.seal_odds, 'smsn_honeyseal')
        info_queue[#info_queue + 1] = G.P_SEALS.Gold
        return { vars = { num, glaze, gold, seal } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local target = context.other_card
            if SMODS.pseudorandom_probability(card, 'smsn_honeyglaze', 1, card.ability.extra.glaze_odds) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        target:set_edition({ e_smsn_orangeglaze = true }, true, true)
                        target:juice_up(0.3, 0.3)
                        play_sound('tarot1', 0.9 + math.random() * 0.1, 0.8)
                        return true
                    end,
                }))
            end
            if SMODS.pseudorandom_probability(card, 'smsn_honeygold', 1, card.ability.extra.gold_odds) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        target:set_ability(G.P_CENTERS.m_gold, nil, true)
                        target:juice_up(0.3, 0.3)
                        play_sound('tarot1', 0.9 + math.random() * 0.1, 0.8)
                        return true
                    end,
                }))
            end
            if not target.seal and SMODS.pseudorandom_probability(card, 'smsn_honeyseal', 1, card.ability.extra.seal_odds) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        target:set_seal('Gold', true, true)
                        target:juice_up(0.3, 0.3)
                        play_sound('gold_seal', 1.2, 0.4)
                        return true
                    end,
                }))
            end
        end
    end,
}

SMODS.Joker {
    key = "goldenparachute",
    attributes = { "prevents_death", "enhancements", "destroy_card", "economy", "full_deck" },
    name = "Golden Parachute",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 1, y = 9 },
    soul_pos = { x = 2, y = 9 },
    config = { extra = { dollars = 3, payout = 0, triggered = false } },
    rarity = 2,
    unlocked = false,
    discovered = true,
    pools = { smsn_sticky = true },
    enhancement_gate = "m_gold",
    cost = 7,
    blueprint_compat = false,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    check_for_unlock = function(self, args)
        return args.type == "smsn_run_lost" and SMSN_count_gold_cards_in_deck() >= 5
    end,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.dollars } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.game_over and context.main_eval and not context.blueprint and not card.ability.extra.triggered then
            local has_gold = false
            for _, playing_card in ipairs(G.hand.cards) do
                if SMODS.has_enhancement(playing_card, 'm_gold') then
                    has_gold = true
                    break
                end
            end

            if has_gold then
                if SMSN_rambley_companion_event then
                    SMSN_rambley_companion_event("parachute")
                end
                local golds = {}
                for _, playing_card in ipairs(G.playing_cards) do
                    if SMODS.has_enhancement(playing_card, 'm_gold') then
                        golds[#golds + 1] = playing_card
                    end
                end
                card.ability.extra.payout = #SMODS.destroy_cards(golds, { bypass_eternal = true }) * card.ability.extra.dollars
                card.ability.extra.triggered = true
                return { message = localize('k_saved_ex'), saved = "Saved by Golden Parachute", colour = G.C.MONEY }
            end
        end
    end,

    calc_dollar_bonus = function(self, card)
        if card.ability.extra.payout > 0 then
            local payout = card.ability.extra.payout
            card.ability.extra.payout = 0
            SMODS.destroy_cards(card, { bypass_eternal = true })
            return payout
        end
    end,
}

SMODS.Joker {
    key = "hunnabee",
    attributes = { "face", "generation", "playing_card", "enhancements", "rank", "ace", "suit" },
    name = "Hunnabee",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 4, y = 8 },
    pools = { bugsnax = true, smsn_sticky = true },
    config = { extra = { golds = 3 } },
    rarity = 3,
    unlocked = true,
    discovered = true,
    cost = 9,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.golds } }
    end,

    calculate = function(self, card, context)
        if context.remove_playing_cards then
            for _, removed_card in ipairs(context.removed) do
                if removed_card:is_face() then
                    smsn_add_gold_cards(
                        card.ability.extra.golds,
                        context.blueprint_card or card,
                        "Ace",
                        not SMODS.has_no_suit(removed_card) and removed_card.base.suit or nil
                    )
                end
            end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "honeyslime",
    attributes = { "tag", "generation", "consumable" },
    name = "Honey Slime",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 3, y = 10 },
    pools = { slimerancher = true, smsn_sticky = true, smsn_berry_themed = true },
    config = { extra = { berries_used = 0, berries_needed = 3 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_TAGS.tag_smsn_honey_seal
        return { vars = { card.ability.extra.berries_needed, card.ability.extra.berries_used } }
    end,

    calculate = function(self, card, context)
        if context.berry_activate and not context.blueprint then
            card.ability.extra.berries_used = card.ability.extra.berries_used + 1
            if card.ability.extra.berries_used >= card.ability.extra.berries_needed then
                card.ability.extra.berries_used = 0
                G.E_MANAGER:add_event(Event({
                    func = function()
                        add_tag(Tag("tag_smsn_honey_seal"))
                        play_sound("generic1", 0.9 + math.random() * 0.1, 0.8)
                        play_sound("holo1", 1.2 + math.random() * 0.1, 0.4)
                        return true
                    end,
                }))
                return { message = localize("k_smsn_plus_tag"), colour = G.C.GOLD }
            end
            return { message = card.ability.extra.berries_used .. "/" .. card.ability.extra.berries_needed, colour = G.C.GOLD }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "goldenslime",
    attributes = { "economy", "consumable", "chance" },
    name = "Gold Slime",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 1, y = 10 },
    pools = { slimerancher = true, smsn_sticky = true },
    config = { extra = { money = 3, odds = 4 } },
    rarity = 1,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "goldenslime")
        return { vars = { card.ability.extra.money, num, den } }
    end,

    calculate = function(self, card, context)
        if context.using_consumeable then
            return {
                dollars = card.ability.extra.money,
                extra = (not context.blueprint and SMODS.pseudorandom_probability(card, "goldenslime", 1, card.ability.extra.odds))
                    and {
                        message = localize("k_smsn_disappeared_ex"),
                        colour = G.C.RED,
                        func = function()
                            card:start_dissolve()
                            return true
                        end,
                    } or nil,
            }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "workerbee",
    attributes = { "rank", "six", "economy" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 2, y = 12 },
    pools = { smsn_sticky = true },
    rarity = 1,
    cost = 4,
    config = { extra = { dollars = 6 } },
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = { set = "Other", key = "smsn_fix_quantum_enhancements" }
        return { vars = { card.ability.extra.dollars } }
    end,

    calc_dollar_bonus = function(self, card)
        local sixes = 0
        for _, held_card in ipairs(G.hand and G.hand.cards or {}) do
            if held_card:get_id() == 6 and not held_card.debuff then
                sixes = sixes + 1
            end
        end
        if sixes > 0 then
            return sixes * card.ability.extra.dollars
        end
    end,
}

SMODS.Joker {
    key = "beebear",
    attributes = { "destroy_card", "enhancements", "mult", "scaling" },
    pools = { smsn_sticky = true },
    enhancement_gate = 'm_gold',
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    config = { extra = { added_mult = 12, current_mult = 0 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.added_mult, card.ability.extra.current_mult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and card.ability.extra.current_mult > 0 then
            return { mult = card.ability.extra.current_mult }
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            local golds = {}
            for _, held_card in ipairs(G.hand.cards) do
                if SMODS.has_enhancement(held_card, "m_gold") then
                    golds[#golds + 1] = held_card
                end
            end
            if #golds == 0 then return end

            SMODS.scale_card(card, {
                ref_value = "current_mult",
                scalar_value = "added_mult",
                message_key = "a_mult",
                message_colour = G.C.MULT,
            })
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("bee_bear")
            end
            SMODS.destroy_cards({ pseudorandom_element(golds, pseudoseed("smsn_beebear")) })
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "stingy",
    attributes = { "economy", "hand_type", "scaling", "reset" },
    atlas = "jokers",
    pos = { x = 3, y = 11 },
    pools = { smsn_sticky = true },
    config = { extra = { cap_gain = 1, current_gain = 0 } },
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.cap_gain } }
    end,

    in_pool = function(self, args)
        return G.GAME and G.GAME.hands and G.GAME.hands.smsn_honeypot and (G.GAME.hands.smsn_honeypot.played or 0) > 0
    end,

    add_to_deck = function(self, card, from_debuff)
        if from_debuff and G.GAME then
            G.GAME.interest_cap = (G.GAME.interest_cap or 25) + (card.ability.extra.current_gain or 0) * 5
        end
    end,

    remove_from_deck = function(self, card, from_debuff)
        if from_debuff and G.GAME then
            G.GAME.interest_cap = math.max(0, (G.GAME.interest_cap or 25) - (card.ability.extra.current_gain or 0) * 5)
        else
            remove_interest_bonus(card)
        end
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            remove_interest_bonus(card)
        end

        if context.before and next(context.poker_hands.smsn_honeypot) and not context.blueprint then
            card.ability.extra.current_gain = (card.ability.extra.current_gain or 0) + card.ability.extra.cap_gain
            G.GAME.interest_cap = (G.GAME.interest_cap or 25) + card.ability.extra.cap_gain * 5
            return { message = "+$" .. card.ability.extra.cap_gain .. " Interest Cap", colour = G.C.MONEY }
        end
    end,
}

SMODS.Joker {
    key = "bumbling",
    attributes = { "enhancements", "full_deck", "position" },
    atlas = "jokers",
    pos = { x = 5, y = 14 },
    pools = { smsn_sticky = true },
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            G.GAME.smsn_beeline_pending = true
            return { message = localize("k_smsn_beeline"), colour = G.C.MONEY }
        end
    end,
}

SMODS.Joker {
    key = "foragerbee",
    attributes = { "discard", "enhancements" },
    atlas = "jokers",
    pos = { x = 2, y = 15 },
    pools = { smsn_sticky = true },
    config = { extra = { used_this_round = false, required_gold = 2 } },
    rarity = 1,
    cost = 6,
    enhancement_gate = "m_gold",
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.required_gold } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.pre_discard and not context.blueprint and not card.ability.extra.used_this_round then
            local discarded = {}
            for _, playing_card in ipairs(context.full_hand) do
                discarded[playing_card] = true
                if SMODS.has_enhancement(playing_card, "m_gold") then return end
            end

            local remaining = 0
            for _, playing_card in ipairs(G.hand.cards) do
                if not discarded[playing_card] and SMODS.has_enhancement(playing_card, "m_gold") then
                    remaining = remaining + 1
                end
            end

            if remaining >= card.ability.extra.required_gold then
                card.ability.extra.used_this_round = true
                ease_discard(1)
                return { message = localize("k_smsn_refunded"), colour = G.C.RED }
            end
        end
    end,
    credits = { art = "sappy" },
}

SMODS.Joker {
    key = "colony",
    attributes = { "tag", "generation", "hand_type" },
    atlas = "jokers",
    pos = { x = 4, y = 11 },
    pools = { smsn_sticky = true },
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    in_pool = function(self, args)
        return G.GAME and G.GAME.hands and G.GAME.hands.smsn_honeypot and (G.GAME.hands.smsn_honeypot.played or 0) > 0
    end,

    calculate = function(self, card, context)
        if context.before and next(context.poker_hands.smsn_honeypot) and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    add_tag(Tag(get_next_tag_key("smsn_colony")))
                    play_sound("generic1", 0.9, 0.8)
                    return true
                end,
            }))
            return { message = localize("k_smsn_plus_tag"), colour = G.C.GREEN }
        end
    end,
}

SMODS.Joker {
    key = "meltingpot",
    attributes = { "xmult", "scaling", "enhancements", "full_deck", "modify_card" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 1, y = 16 },
    pools = { smsn_sticky = true },
    rarity = 2,
    cost = 6,
    config = { extra = { xmult = 1, xmult_gain = 0.75 } },
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        info_queue[#info_queue + 1] = { set = "Other", key = "smsn_fix_quantum_enhancements" }
        return { vars = { card.ability.extra.xmult_gain, card.ability.extra.xmult } }
    end,

    calculate = function(self, card, context)
        if context.remove_playing_cards and not context.blueprint then
            local golds, removed = 0, {}
            for _, removed_card in ipairs(context.removed) do
                removed[removed_card] = true
                if removed_card.config.center == G.P_CENTERS.m_gold then
                    golds = golds + 1
                end
            end

            if golds > 0 then
                SMODS.scale_card(card, {
                    ref_value = "xmult",
                    scalar_value = "xmult_gain",
                    scalar_factor = golds,
                    no_message = true,
                })

                local unenhanced = {}
                for _, playing_card in ipairs(G.playing_cards or {}) do
                    if not removed[playing_card] and playing_card.config.center == G.P_CENTERS.c_base then
                        unenhanced[#unenhanced + 1] = playing_card
                    end
                end

                for _ = 1, math.min(golds, #unenhanced) do
                    local target, target_index = pseudorandom_element(unenhanced, pseudoseed("smsn_meltingpot_target"))
                    table.remove(unenhanced, target_index)
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            target:set_ability(G.P_CENTERS.m_gold, nil, true)
                            target:juice_up(0.3, 0.3)
                            play_sound("tarot1", 1, 0.7)
                            return true
                        end,
                    }))
                end

                return { message = localize { type = "variable", key = "a_xmult", vars = { card.ability.extra.xmult } } }
            end
        end

        if context.joker_main then
            return { xmult = card.ability.extra.xmult }
        end
    end,
    credits = { art = "vega" },
}

SMODS.Joker {
    key = "bearclaws",
    attributes = { "discard", "editions", "xmult", "scaling", "modify_card" },
    atlas = "jokers",
    pos = { x = 2, y = 16 },
    config = { extra = { added_xmult = 0.2, current_xmult = 1 } },
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.added_xmult, card.ability.extra.current_xmult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and card.ability.extra.current_xmult > 1 then
            return { xmult = card.ability.extra.current_xmult }
        end

        if context.discard and context.other_card and not context.blueprint and is_glazed(context.other_card) then
            context.other_card:set_edition(nil, true)
            context.other_card:juice_up()
            SMODS.scale_card(card, {
                ref_value = "current_xmult",
                scalar_value = "added_xmult",
                message_key = "a_xmult",
                message_colour = G.C.MULT,
            })
        end
    end,

    in_pool = function(self, args)
        for _, playing_card in ipairs(G.playing_cards or {}) do
            if is_glazed(playing_card) then return true end
        end
        return false
    end,
    credits = { art = "vega" },
}

SMODS.Joker {
    key = "meadbarrel",
    attributes = { "economy", "enhancements", "passive" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 7, y = 12 },
    pools = { smsn_sticky = true },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    enhancement_gate = 'm_gold',
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    add_to_deck = function(self, card, from_debuff) G.GAME.interest_amount = G.GAME.interest_amount - 1 end,
    remove_from_deck = function(self, card, from_debuff) G.GAME.interest_amount = G.GAME.interest_amount + 1 end,
}

SMODS.Joker {
    key = "sparklingmead",
    attributes = { "scaling", "sell_value", "economy", "tag", "generation", "on_sell", "enhancements" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 6, y = 14 },
    pools = { smsn_sticky = true },
    config = {
        extra = {
            dollars_required = 3,
            sell_value = 1,
            tag_value = 4,
            gold_earnings = 0,
            sell_value_gained = 0,
        },
    },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    enhancement_gate = "m_gold",
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return {
            vars = {
                card.ability.extra.dollars_required,
                card.ability.extra.tag_value,
                card.ability.extra.sell_value_gained,
                card.ability.extra.gold_earnings,
                math.floor(card.ability.extra.sell_value_gained / card.ability.extra.tag_value),
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.end_of_round and context.cardarea == G.hand
            and not context.blueprint and SMODS.has_enhancement(context.other_card, "m_gold") then
            if context.other_card:get_h_dollars() <= 0 then return end
            card.ability.extra.gold_earnings = card.ability.extra.gold_earnings + context.other_card:get_h_dollars()
            local gained = math.floor(card.ability.extra.gold_earnings / card.ability.extra.dollars_required)
            if gained <= 0 then return end

            card.ability.extra.gold_earnings = card.ability.extra.gold_earnings - gained * card.ability.extra.dollars_required
            card.ability.extra.sell_value_gained = card.ability.extra.sell_value_gained + gained
            card.ability.extra_value = card.ability.extra_value or 0
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_table = card.ability.extra,
                scalar_value = "sell_value",
                scalar_factor = gained,
                scaling_message = { message = localize("k_val_up"), colour = G.C.MONEY },
            })
            card:set_cost()
        elseif context.selling_self and not context.blueprint then
            local tags = math.floor(card.ability.extra.sell_value_gained / card.ability.extra.tag_value)
            if tags <= 0 then return end

            G.E_MANAGER:add_event(Event({
                func = function()
                    for i = 1, tags do
                        add_tag(Tag(get_next_tag_key("smsn_sparkling_mead_" .. i)))
                    end
                    play_sound("generic1", 0.9 + math.random() * 0.1, 0.8)
                    play_sound("holo1", 1.2 + math.random() * 0.1, 0.4)
                    return true
                end,
            }))
            return nil, true
        end
    end,
    credits = { idea = "sappy" },
}

SMODS.Joker {
    key = "apiary",
    attributes = { "mult", "full_deck", "enhancements" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 0, y = 15 },
    pools = { smsn_sticky = true },
    enhancement_gate = "m_gold",
    config = { extra = { mult = 1, gold_cards = 2, current_mult = 0 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        card.ability.extra.current_mult = apiary_mult(card)
        return { vars = { card.ability.extra.mult, card.ability.extra.gold_cards, card.ability.extra.current_mult } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            card.ability.extra.current_mult = apiary_mult(card)
            if card.ability.extra.current_mult > 0 then
                return { mult = card.ability.extra.current_mult }
            end
        end
    end,
}

SMODS.Joker {
    key = "crystalized",
    attributes = { "chips", "economy", "enhancements" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 7, y = 14 },
    pools = { smsn_sticky = true },
    config = { extra = { chips_per_dollar = 2 } },
    rarity = 2,
    enhancement_gate = 'm_gold',
    cost = 7,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.chips_per_dollar,
                1,
                (G.GAME and math.max(0, G.GAME.dollars) or 0) * card.ability.extra.chips_per_dollar,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and SMODS.has_enhancement(context.other_card, "m_gold")
            and math.max(0, G.GAME.dollars or 0) * card.ability.extra.chips_per_dollar > 0 then
            return { chips = math.max(0, G.GAME.dollars or 0) * card.ability.extra.chips_per_dollar, card = card }
        end
    end,
}

SMODS.Joker {
    key = "honeyqueen",
    attributes = { "rank", "queen", "enhancements", "modify_card", "chips", "mult", "xchips", "xmult", "economy" },
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    rarity = 4,
    pools = { smsn_sticky = true, mario = true },
    cost = 20,
    blueprint_compat = true,
    unlocked = false,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    check_for_unlock = function(self, args)
        if args.type ~= "win" or not (G.GAME and G.GAME.hands) then return false end
        local best, played, order = "High Card", -1, math.huge
        for key, hand in pairs(G.GAME.hands) do
            if (hand.played or 0) > played
                or ((hand.played or 0) == played and (hand.order or math.huge) < order) then
                best = key
                played = hand.played or 0
                order = hand.order or math.huge
            end
        end
        return best == "smsn_honeypot" and played > 0
    end,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return {}
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card:get_id() == 12 and not context.blueprint then
            context.other_card:set_ability(G.P_CENTERS.m_gold, nil, true)
            return { message = localize("k_gold"), colour = G.C.MONEY, message_card = context.other_card }
        end

        if context.individual and context.cardarea == "unscored"
            and SMODS.has_enhancement(context.other_card, "m_gold") and not context.other_card.debuff then
            return {
                chips = (context.other_card:get_chip_h_bonus() or 0) ~= 0 and context.other_card:get_chip_h_bonus() or nil,
                mult = (context.other_card:get_chip_h_mult() or 0) ~= 0 and context.other_card:get_chip_h_mult() or nil,
                xchips = (context.other_card:get_chip_h_x_bonus() or 1) ~= 1 and context.other_card:get_chip_h_x_bonus() or nil,
                xmult = (context.other_card:get_chip_h_x_mult() or 1) ~= 1 and context.other_card:get_chip_h_x_mult() or nil,
                dollars = (context.other_card:get_h_dollars() or 0) ~= 0 and context.other_card:get_h_dollars() or nil,
                card = context.other_card,
            }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "littlelad",
    attributes = { "chips", "xchips", "mult", "xmult", "consumable", "scaling" },
    name = "Little Lad",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 7, y = 2 },
    soul_pos = { x = 0, y = 3 },
    pools = { starburst = true, smsn_berry_themed = true },
    config = { extra = { bonus_chips = 0, bonus_xchips = 1, bonus_mult = 0, bonus_xmult = 1 } },
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    unlocked = false,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    check_for_unlock = function(self, args)
        return args.type == "smsn_berry_used" and G.GAME and (G.GAME.smsn_berries_used_this_ante or 0) >= 10
    end,

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.bonus_chips,
                card.ability.extra.bonus_xchips,
                card.ability.extra.bonus_mult,
                card.ability.extra.bonus_xmult,
            },
        }
    end,

    calculate = function(self, card, context)
        if type(context.berry_activate) == "table" and not context.blueprint then
            local berry = context.berry_activate
            local berry_extra = berry.ability.extra
            local multiplier = berry.edition and berry.edition.berry_double or 1
            if berry_extra.berry_chips or berry_extra.berry_mult or berry_extra.berry_xmult or berry_extra.berry_xchips then
                if berry_extra.berry_mult then
                    SMODS.scale_card(card, { ref_value = "bonus_mult", scalar_table = berry_extra, scalar_value = "berry_mult", scalar_factor = multiplier, no_message = true })
                end
                if berry_extra.berry_xchips then
                    SMODS.scale_card(card, { ref_value = "bonus_xchips", scalar_table = berry_extra, scalar_value = "berry_xchips", scalar_factor = multiplier, no_message = true })
                end
                if berry_extra.berry_chips then
                    SMODS.scale_card(card, { ref_value = "bonus_chips", scalar_table = berry_extra, scalar_value = "berry_chips", scalar_factor = multiplier, no_message = true })
                end
                if berry_extra.berry_xmult then
                    SMODS.scale_card(card, { ref_value = "bonus_xmult", scalar_table = berry_extra, scalar_value = "berry_xmult", scalar_factor = multiplier, no_message = true })
                end
                return { message = "Hooray!" }
            end
        end

        if context.joker_main then
            return {
                chips = card.ability.extra.bonus_chips,
                xchips = card.ability.extra.bonus_xchips,
                mult = card.ability.extra.bonus_mult,
                xmult = card.ability.extra.bonus_xmult,
            }
        end
    end,
}

SMODS.Joker {
    key = "rivalshercule",
    attributes = { "hand_size", "scaling", "reset", "hands", "bunny" },
    name = "ROA Hercule",
    pools = { oc = true },
    atlas = "jokers",
    pos = { x = 5, y = 0 },
    config = { extra = { added_hand_size = 2, current_hand_size = 0 } },
    rarity = 3,
    cost = 9,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.added_hand_size, card.ability.extra.current_hand_size } }
    end,

    remove_from_deck = function(self, card, from_debuff) G.hand:change_size(-card.ability.extra.current_hand_size) end,

    calculate = function(self, card, context)
        if context.after and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    local _, gain = SMODS.scale_card(card, {
                        ref_value = "current_hand_size",
                        scalar_value = "added_hand_size",
                        no_message = true,
                    })
                    G.hand:change_size(gain)
                    return true
                end,
            }))
        end

        if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
            local old = card.ability.extra.current_hand_size
            SMODS.reset_card(card, { ref_value = "current_hand_size", reset_value = 0, message_colour = G.C.RED })
            G.hand:change_size(card.ability.extra.current_hand_size - old)
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "rivalssamson",
    attributes = { "enhancements", "destroy_card", "modify_card" },
    enhancement_gate = 'm_gold',
    name = "ROA Samson",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 1, y = 0 },
    pools = { oc = true, smsn_sticky = true },
    config = { extra = { create = 2 } },
    rarity = 3,
    cost = 9,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.create } }
    end,

    calculate = function(self, card, context)
        if context.destroy_card and context.cardarea == G.play and #G.play.cards == 1
            and SMODS.has_enhancement(G.play.cards[1], "m_gold") then
            local eligible = {}
            for _, v in ipairs(G.hand.cards) do
                if not next(SMODS.get_enhancements(v)) then
                    eligible[#eligible + 1] = v
                end
            end

            local conv_cards = {}
            for _ = 1, math.min(card.ability.extra.create, #eligible) do
                local picked, idx = pseudorandom_element(eligible, pseudoseed("rivalssamson"))
                conv_cards[#conv_cards + 1] = picked
                table.remove(eligible, idx)
            end

            if #conv_cards > 0 then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        play_sound("tarot1")
                        card:juice_up()
                        card_eval_status_text(card, "extra", nil, nil, nil, { message = localize("k_gold"), colour = G.C.MONEY, card = card })
                        return true
                    end,
                }))
                for i = 1, #conv_cards do
                    local percent = 1.15 - (i - 0.999) / (#conv_cards - 0.998) * 0.3
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            conv_cards[i]:flip()
                            play_sound("card1", percent)
                            conv_cards[i]:juice_up(0.3, 0.3)
                            return true
                        end,
                    }))
                end
                delay(0.2)
                for i = 1, #conv_cards do
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.1,
                        func = function()
                            conv_cards[i]:set_ability("m_gold")
                            return true
                        end,
                    }))
                end
                for i = 1, #conv_cards do
                    local percent = 0.85 + (i - 0.999) / (#conv_cards - 0.998) * 0.3
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            conv_cards[i]:flip()
                            play_sound("tarot2", percent, 0.6)
                            conv_cards[i]:juice_up(0.3, 0.3)
                            return true
                        end,
                    }))
                end
            end

            return { remove = true }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "rivalsemmy",
    attributes = { "consumable", "chance", "editions" },
    name = "ROA Emmy",
    pools = { oc = true },
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    config = { extra = { odds = 3 } },
    rarity = 3,
    cost = 9,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_smsn_plentiful
        local num, den = SMODS.get_probability_vars(card, 1, self.config.extra.odds, "smsn_roa_emmy")
        return { vars = { num, den } }
    end,

    calculate = function(self, card, context)
        if context.smsn_berry_added and not context.smsn_berry_added.edition and not context.blueprint
            and SMODS.pseudorandom_probability(card, "smsn_roa_emmy", 1, self.config.extra.odds) then
            context.smsn_berry_added:set_edition("e_smsn_plentiful", true)
            return { message = localize("smsn_plentiful", "labels"), colour = G.C.SECONDARY_SET.berry }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "paddington",
    attributes = { "chips", "mult", "xmult", "economy", "retrigger", "generation", "consumable", "tarot", "planet", "enhancements", "seals", "editions" },
    name = "Paddington Bear",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 1, y = 3 },
    soul_pos = { x = 2, y = 3 },
    config = { extra = {} },
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = false,

    add_to_deck = function(self, card) paddington_make_storage(card) end,

    remove_from_deck = function(self, card, from_debuff)
        if from_debuff or not card.smsn_paddington_storage then return end
        local stored = paddington_stored_card(card)
        if stored then
            card.smsn_paddington_storage:remove_card(stored)
            stored.smsn_paddington_stored = nil
            stored.states.visible = true
            if G.hand then G.hand:emplace(stored) else G.deck:emplace(stored) end
        end
        card.smsn_paddington_storage:remove()
        card.smsn_paddington_storage = nil
    end,

    calculate = function(self, card, context)
        if context.check_eternal and context.other_card == paddington_stored_card(card) then
            return { no_destroy = true }
        end
        if context.joker_main and paddington_stored_card(card) then
            return paddington_activate_stored_card(paddington_stored_card(card), context.scoring_name or G.GAME.last_hand_played)
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "cookingmama",
    attributes = { "food", "enhancements", "xmult", "booster", "boss_blind", "generation" },
    name = "Cooking Mama",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { Food = true },
    config = { extra = { xmult_per_level = 0.5 } },
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xmult_per_level } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card
            and context.other_card.config and context.other_card.config.center
            and context.other_card.config.center.set == "Enhanced"
            and math.max(0, SMSN_get_recipe_level(context.other_card.config.center.key) - 1) > 0 then
            return {
                xmult = 1 + card.ability.extra.xmult_per_level * math.max(0, SMSN_get_recipe_level(context.other_card.config.center.key) - 1),
            }
        end

        if context.end_of_round and context.main_eval and context.beat_boss and not context.game_over and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    add_tag(Tag("tag_smsn_recipe_pack"))
                    return true
                end,
            }))
            return { message = localize("k_smsn_recipe_pack"), colour = G.C.SECONDARY_SET.Recipe }
        end
    end,
}

SMODS.Joker {
    key = "sackboy",
    attributes = { "boss_blind", "booster", "generation" },
    name = "Sackboy",
    atlas = "jokers",
    pos = { x = 4, y = 16 },
    pools = { littlebigplanet = true },
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = { set = "Other", key = "p_smsn_prize_bubble", vars = { 1, 3 } }
        return {}
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and context.beat_boss and not context.game_over and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                func = function()
                    add_tag(Tag("tag_smsn_prize_bubble"))
                    return true
                end,
            }))
            return { message = localize("k_smsn_prize_bubble_ex") }
        end
    end,
}

SMODS.Joker {
    key = "rick",
    attributes = { "hand_size", "full_deck", "enhancements" },
    name = "Rick",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 7, y = 16 },
    pools = { kirby = true, smsn_sticky = true },
    enhancement_gate = "m_gold",
    config = { extra = { hand_size = 1, gold_cards = 4, current_hand_size = 0 } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return {
            vars = {
                card.ability.extra.hand_size,
                card.ability.extra.gold_cards,
                card.ability.extra.current_hand_size,
            },
        }
    end,

    add_to_deck = function(self, card, from_debuff)
        card.ability.extra.current_hand_size = 0
        update_rick_hand_size(card)
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.hand:change_size(-card.ability.extra.current_hand_size)
        card.ability.extra.current_hand_size = 0
    end,

    calculate = function(self, card, context)
        if context.playing_card_added or context.remove_playing_cards or context.setting_ability or context.setting_blind then
            G.E_MANAGER:add_event(Event({
                func = function()
                    if not card.REMOVED then update_rick_hand_size(card) end
                    return true
                end,
            }))
        end
    end,
}

SMODS.Sound { key = 'rollup', path = 'smsn_rollup.ogg', pitch = 1 }
SMODS.Sound { key = 'grow', path = 'smsn_katamarigrow.ogg', pitch = 1 }

SMODS.Joker {
    key = "damacy",
    attributes = { "joker_slot", "consumable_slot", "reroll", "shop", "scaling" },
    name = "Katamari",
    atlas = "jokers",
    pos = { x = 0, y = 1 },
    pools = { katamari = true },
    config = { extra = { reroll_need = 15, slot_gain = 1, slots_toadd = 0, counter = 0, safe = true } },
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    eternal_compat = true,
    unlocked = true,
    discovered = true,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.reroll_need, card.ability.extra.counter } }
    end,

    calculate = function(self, card, context)
        if context.buying_card then
            card.ability.extra.safe = false
        end

        if context.reroll_shop and card.ability.extra.safe and not context.blueprint then
            card.ability.extra.counter = card.ability.extra.counter + 1
            if card.ability.extra.counter == card.ability.extra.reroll_need then
                card.ability.extra.counter = 0
                local _, gain = SMODS.scale_card(card, {
                    ref_value = "slots_toadd",
                    scalar_value = "slot_gain",
                    no_message = true,
                })
                G.consumeables.config.card_limit = G.consumeables.config.card_limit + gain
                if G.jokers then G.jokers.config.card_limit = G.jokers.config.card_limit + gain end
                return { message = "+" .. gain .. " Slots", sound = 'smsn_grow' }
            end
            return { message = tostring(card.ability.extra.counter), sound = 'smsn_rollup' }
        end

        if (context.reroll_shop and not card.ability.extra.safe) or context.ending_shop then
            card.ability.extra.safe = true
        end
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.consumeables.config.card_limit = G.consumeables.config.card_limit - card.ability.extra.slots_toadd
        G.jokers.config.card_limit = G.jokers.config.card_limit - card.ability.extra.slots_toadd
    end,

    add_to_deck = function(self, card, from_debuff)
        if from_debuff then
            G.consumeables.config.card_limit = G.consumeables.config.card_limit - card.ability.extra.slots_toadd
            G.jokers.config.card_limit = G.jokers.config.card_limit - card.ability.extra.slots_toadd
        end
    end,
    credits = { art = "kirko" },
}

SMODS.Joker {
    key = "femtanyl",
    attributes = { "xmult", "scaling", "reroll" },
    name = "KATAMARI",
    pronouns = "she_her",
    atlas = "jokers",
    pos = { x = 4, y = 4 },
    config = { extra = { addxmult = 0.1 } },
    rarity = 3,
    cost = 10,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.addxmult, (card.ability.extra.addxmult * G.GAME.round_scores.times_rerolled.amt) + 1 } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { xmult = (card.ability.extra.addxmult * G.GAME.round_scores.times_rerolled.amt) + 1 }
        end
        if context.reroll_shop and not context.blueprint then
            return { message = "+ " .. card.ability.extra.addxmult .. "X", colour = G.C.MULT }
        end
    end,
    credits = { art = "ruby" },
}

SMODS.Joker {
    key = "mycom",
    attributes = { "xmult", "scaling", "reset" },
    name = "MYCOM MAIM MARIONETTE",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 1, y = 2 },
    config = { extra = { counter = 0, counter_gain = 1, xmultbonus = 0.20 } },
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xmultbonus, (card.ability.extra.xmultbonus * card.ability.extra.counter) + 1 } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { xmult = (card.ability.extra.xmultbonus * card.ability.extra.counter) + 1 }
        end

        if context.before and not context.blueprint and #context.scoring_hand < #context.full_hand then
            SMODS.scale_card(card, { ref_value = "counter", scalar_value = "counter_gain", no_message = true })
            return { message = tostring((card.ability.extra.xmultbonus * card.ability.extra.counter) + 1) }
        end

        if context.discard and not context.blueprint and card.ability.extra.counter > 0
            and context.other_card == context.full_hand[#context.full_hand] then
            SMODS.reset_card(card, { ref_value = "counter", reset_value = 0, no_message = true })
            return { message = localize('k_reset') }
        end
    end,
}

SMSN_TETE_RANKS = {
    ["High Card"] = 1, ["Pair"] = 2, ["Two Pair"] = 3,
    ["Three of a Kind"] = 4, ["Straight"] = 5, ["Flush"] = 6,
    ["Full House"] = 7, ["Four of a Kind"] = 8, ["Straight Flush"] = 9,
}

SMODS.Joker {
    key = "teteatete",
    attributes = { "hand_type", "face", "passive" },
    name = "Tete a Tete",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    calculate = function(self, card, context)
        if context.evaluate_poker_hand and not context.blueprint then
            local faces = {}
            for _, played_card in ipairs(context.full_hand) do
                if played_card:is_face() then faces[#faces + 1] = played_card end
            end

            if #faces >= 2 then
                table.sort(faces, function(a, b) return a.base.id > b.base.id end)

                local pairs_list = { { faces[1], faces[2] } }
                if #faces >= 4 then pairs_list[2] = { faces[3], faces[4] } end

                local other_pairs, other_threes = {}, {}
                for _, p in ipairs(context.poker_hands['Pair'] or {}) do
                    if not p[1]:is_face() then other_pairs[#other_pairs + 1] = p end
                end
                for _, t in ipairs(context.poker_hands['Three of a Kind'] or {}) do
                    if not t[1]:is_face() then other_threes[#other_threes + 1] = t end
                end

                local best_hand, best_cards
                if #other_threes > 0 and #pairs_list > 0 then
                    context.poker_hands['Full House'] = context.poker_hands['Full House'] or {}
                    best_cards = {
                        other_threes[1][1], other_threes[1][2], other_threes[1][3],
                        pairs_list[1][1], pairs_list[1][2],
                    }
                    table.insert(context.poker_hands['Full House'], 1, best_cards)
                    best_hand = "Full House"
                elseif #pairs_list >= 2 then
                    context.poker_hands['Two Pair'] = context.poker_hands['Two Pair'] or {}
                    best_cards = {
                        pairs_list[1][1], pairs_list[1][2],
                        pairs_list[2][1], pairs_list[2][2],
                    }
                    table.insert(context.poker_hands['Two Pair'], 1, best_cards)
                    best_hand = "Two Pair"
                elseif #pairs_list == 1 and #other_pairs > 0 then
                    context.poker_hands['Two Pair'] = context.poker_hands['Two Pair'] or {}
                    best_cards = {
                        pairs_list[1][1], pairs_list[1][2],
                        other_pairs[1][1], other_pairs[1][2],
                    }
                    table.insert(context.poker_hands['Two Pair'], 1, best_cards)
                    best_hand = "Two Pair"
                elseif #pairs_list > 0 then
                    context.poker_hands['Pair'] = context.poker_hands['Pair'] or {}
                    table.insert(context.poker_hands['Pair'], 1, pairs_list[1])
                    best_hand = "Pair"
                    best_cards = pairs_list[1]
                end

                if best_hand then
                    local cur_r = SMSN_TETE_RANKS[context.scoring_name] or 1
                    local new_r = SMSN_TETE_RANKS[best_hand] or 1

                    if new_r > cur_r
                        or (new_r == cur_r and best_hand == "Pair"
                            and faces[1].base.id > ((context.scoring_hand and context.scoring_hand[1]) and context.scoring_hand[1].base.id or 0)) then
                        if context.scoring_hand then
                            while #context.scoring_hand > 0 do table.remove(context.scoring_hand) end
                            for _, c in ipairs(best_cards) do
                                context.scoring_hand[#context.scoring_hand + 1] = c
                            end
                        end
                        return { replace_poker_hands = context.poker_hands, replace_scoring_name = best_hand }
                    end
                    return { replace_poker_hands = context.poker_hands }
                end
            end
        end
    end,
}

SMODS.Joker {
    key = "buttercream",
    attributes = { "editions", "modify_card", "passive" },
    atlas = "jokers",
    pos = { x = 4, y = 12 },
    soul_pos = { x = 5, y = 12 },
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    unlocked = false,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    check_for_unlock = function(self, args)
        if args.type ~= "smsn_glaze_activated" or not (G.GAME and G.GAME.smsn_activated_glazes) then return false end
        local flavors = 0
        for _ in pairs(G.GAME.smsn_activated_glazes) do flavors = flavors + 1 end
        return flavors >= 4
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "flowworm",
    attributes = { "retrigger", "chance", "scaling" },
    name = "Flow Worm",
    pronouns = "any_all",
    atlas = "jokers",
    pos = { x = 4, y = 5 },
    pools = { bitsandbops = true },
    config = { extra = { rate = 7, rate_change = 1, odds = 7, current_card = 0 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 7,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "flowworm")
        return {
            vars = {
                card.ability.extra.rate,
                math.max(card.ability.extra.rate - card.ability.extra.current_card, 1),
                num,
                den,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            for _, v in ipairs(context.scoring_hand) do
                card.ability.extra.current_card = card.ability.extra.current_card + 1
                if card.ability.extra.current_card >= card.ability.extra.rate then
                    v.smsn_flowworm_retrigger = true
                    card.ability.extra.current_card = 0
                end
            end
        end

        if context.repetition and context.other_card.smsn_flowworm_retrigger then
            context.other_card.smsn_flowworm_retrigger = false
            return { repetitions = 1 }
        end

        if context.end_of_round and not context.individual and not context.repetition and not context.blueprint
            and card.ability.extra.rate > 1 and SMODS.pseudorandom_probability(card, "flowworm", 1, card.ability.extra.odds) then
            SMODS.scale_card(card, {
                ref_value = "rate",
                scalar_value = "rate_change",
                operation = function(ref_table, ref_value, initial, change)
                    ref_table[ref_value] = math.max(initial - change, 1)
                end,
            })
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "negativeflowworm",
    attributes = { "discard", "editions", "modify_card" },
    name = "Flow Worm (Backlight)",
    pronouns = "any_all",
    atlas = "jokers",
    pos = { x = 5, y = 5 },
    pools = { bitsandbops = true },
    config = { extra = { rate = 7, current_card = 0 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 7,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    in_pool = function() return false end,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        info_queue[#info_queue + 1] = G.P_CENTERS.j_smsn_flowworm
        return { vars = { card.ability.extra.rate, card.ability.extra.rate - card.ability.extra.current_card } }
    end,

    calculate = function(self, card, context)
        if context.discard and not context.blueprint then
            card.ability.extra.current_card = card.ability.extra.current_card + 1
            if card.ability.extra.current_card >= card.ability.extra.rate then
                local target = context.other_card
                card.ability.extra.current_card = 0
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.4,
                    func = function()
                        play_sound("tarot1")
                        card:juice_up()
                        return true
                    end,
                }))
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.15,
                    func = function()
                        target:flip()
                        play_sound("card1")
                        target:juice_up(0.3, 0.3)
                        return true
                    end,
                }))
                delay(0.2)
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.1,
                    func = function()
                        target:set_edition("e_negative", true, true)
                        return true
                    end,
                }))
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.15,
                    func = function()
                        target:flip()
                        play_sound("tarot2", 1, 0.6)
                        target:juice_up(0.3, 0.3)
                        return true
                    end,
                }))
                return {
                    message = localize { key = "e_negative", set = "Edition", type = "name_text" },
                    colour = G.C.SECONDARY_SET.Edition,
                }
            end
        end

        if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    card:flip()
                    play_sound("card1")
                    card:juice_up(0.3, 0.3)
                    return true
                end,
            }))
            delay(0.2)
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.1,
                func = function()
                    card:set_ability("j_smsn_flowworm")
                    return true
                end,
            }))
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    card:flip()
                    play_sound("tarot2", 1, 0.6)
                    card:juice_up(0.3, 0.3)
                    return true
                end,
            }))
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "hamtaro",
    attributes = { "economy" },
    name = "Hamtaro",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 2, y = 7 },
    pools = { hamtaro = true },
    config = { extra = { money = 1 } },
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.money } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and not context.individual and not context.repetition and not context.blueprint then
            card.ability.extra.no_of_cards = #G.hand.cards
        end
    end,

    calc_dollar_bonus = function(self, card)
        return card.ability.extra.money * (card.ability.extra.no_of_cards or 0)
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "oxnard",
    attributes = { "chips" },
    name = "Oxnard",
    atlas = "jokers",
    pos = { x = 6, y = 16 },
    pools = { hamtaro = true },
    config = { extra = { chips = 25 } },
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round then
            return { chips = card.ability.extra.chips }
        end
    end,
}

SMODS.Joker {
    key = "ricepudding",
    attributes = { "food", "enhancements", "modify_card" },
    name = "Ambrosia Rice Pudding",
    pronouns = "she_they",
    atlas = "jokers",
    pos = { x = 0, y = 16 },
    pools = { Food = true, smsn_sticky = true },
    config = { extra = { rounds = 3 } },
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = false,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.rounds } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            local valid = {}
            for _, held_card in ipairs(G.hand.cards) do
                if held_card.config.center == G.P_CENTERS.c_base then
                    valid[#valid + 1] = held_card
                end
            end

            local targets = {}
            for i = 1, math.min(2, #valid) do
                local pick, idx = pseudorandom_element(valid, pseudoseed("smsn_ricepudding_target_" .. i))
                targets[#targets + 1] = pick
                table.remove(valid, idx)
            end

            for i, target in ipairs(targets) do
                local enh_key = SMODS.poll_enhancement { guaranteed = true, key = "smsn_ricepudding_enhancement_" .. i }
                if enh_key and G.P_CENTERS[enh_key] then
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.15,
                        func = function()
                            target:set_ability(G.P_CENTERS[enh_key], nil, true)
                            target:juice_up(0.3, 0.3)
                            play_sound("tarot1", 1, 0.7)
                            return true
                        end,
                    }))
                end
            end

            card.ability.extra.rounds = card.ability.extra.rounds - 1
            if card.ability.extra.rounds <= 0 then
                SMODS.destroy_cards(card, nil, nil, true)
                return { message = localize("k_eaten_ex"), colour = G.C.RED }
            end

            return {
                message = #targets > 0 and localize("k_upgrade_ex") or tostring(card.ability.extra.rounds),
                colour = #targets > 0 and G.C.FILTER or G.C.RED,
            }
        end
    end,
    credits = { idea = "sappy" },
}

for _, sound_key in ipairs({ "capu_hello1", "capu_hello2", "capu_hello3", "capu_hello4", "capu_capu", "capu_ya" }) do
    SMODS.Sound { key = sound_key, path = sound_key .. ".ogg" }
end

SMODS.Joker {
    key = "cappuchino",
    attributes = { "xmult", "lose_economy", "hands" },
    name = "Cappuchino",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 5, y = 13 },
    pools = { yuru = true, shitpost = true },
    config = { extra = { x_mult = 3, dollars = 2 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 6,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.x_mult, card.ability.extra.dollars } }
    end,

    add_to_deck = function(self, card, from_debuff)
        if cappuchino_chat_enabled() then
            card:say_quip(({ "capu_hello1", "capu_hello2", "capu_hello3", "capu_hello4" })[math.random(1, 4)])
        end
        cappuchino_reset_timer(card)
    end,

    update = function(self, card, dt)
        if card.ability.extra.chatty_mode ~= (SMSN_chatty_character_mode and SMSN_chatty_character_mode() or "normal") then
            cappuchino_reset_timer(card)
        end

        if not cappuchino_chat_enabled() then
            if card.children.speech_bubble then
                card.children.speech_bubble:remove()
                card.children.speech_bubble = nil
            end
            return
        end

        if card.area == G.jokers then
            if not card.ability.extra.timer then cappuchino_reset_timer(card) end
            card.ability.extra.timer = card.ability.extra.timer - dt
            if card.ability.extra.timer <= 0 then
                card:say_quip(({ "capu_hello1", "capu_hello2", "capu_hello3", "capu_hello4", "capu_capu" })[math.random(1, 5)])
                cappuchino_reset_timer(card)
            end
        end
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { xmult = card.ability.extra.x_mult }
        end

        if context.after and not context.blueprint then
            if cappuchino_chat_enabled() then
                card:say_quip(pseudorandom_element({ "capu_ya", "capu_capu" }, pseudoseed("cappu_drain")))
            end
            return { dollars = -card.ability.extra.dollars, colour = G.C.RED, card = card }
        end
    end,
}

SMODS.Joker {
    key = "cinnamoroll",
    attributes = { "tag", "reroll", "generation" },
    name = "Cinnamoroll",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 6, y = 13 },
    pools = { yuru = true },
    config = { extra = { rerolls = 6, max = 6 } },
    rarity = 3,
    unlocked = true,
    discovered = true,
    cost = 9,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = { set = 'Tag', key = 'tag_polychrome' }
        return { vars = { card.ability.extra.rerolls, card.ability.extra.max } }
    end,

    calculate = function(self, card, context)
        if context.reroll_shop then
            if context.blueprint then
                if card.ability.extra.rerolls == 1 or card.ability.extra.rerolls == 0 then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            add_tag(Tag('tag_polychrome'))
                            play_sound('generic1', 0.9 + math.random() * 0.1, 0.8)
                            play_sound('holo1', 1.2 + math.random() * 0.1, 0.4)
                            return true
                        end,
                    }))
                    return { message = localize('k_smsn_tag'), colour = G.C.DARK_EDITION, card = card }
                end
            else
                card.ability.extra.rerolls = card.ability.extra.rerolls - 1
                if card.ability.extra.rerolls <= 0 then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            add_tag(Tag('tag_polychrome'))
                            play_sound('generic1', 0.9 + math.random() * 0.1, 0.8)
                            play_sound('holo1', 1.2 + math.random() * 0.1, 0.4)
                            card.ability.extra.rerolls = card.ability.extra.max
                            return true
                        end,
                    }))
                    return { message = localize('k_smsn_tag'), colour = G.C.DARK_EDITION, card = card }
                end
                return { message = tostring(card.ability.extra.rerolls), colour = G.C.BLUE }
            end
        end
    end,
}

SMODS.Joker {
    key = "gudetama",
    attributes = { "sell_value", "skip", "scaling" },
    name = "Gudetama",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 4, y = 13 },
    pools = { yuru = true, smsn_sticky = true },
    config = { extra = { dollars = 6 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 4,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.dollars } }
    end,

    calculate = function(self, card, context)
        if context.skip_blind and not context.blueprint then
            card.ability.extra_value = card.ability.extra_value or 0
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_table = card.ability.extra,
                scalar_value = "dollars",
                scaling_message = { message = localize("k_val_up"), colour = G.C.MONEY },
            })
            card:set_cost()
        end
    end,
}

SMODS.Joker {
    key = "hatsukemo",
    attributes = { "mult", "hand_level", "hand_type" },
    name = "Hatsukemo-Kun",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 0, y = 14 },
    pools = { yuru = true },
    config = { extra = { mult = 15 } },
    rarity = 1,
    unlocked = true,
    discovered = true,
    cost = 5,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.GAME.hands[context.scoring_name].level == 1 then
            return { mult = card.ability.extra.mult }
        end
    end,
    credits = { character = "NIxxxRA" },
}

SMODS.Joker {
    key = "calvana",
    attributes = { "retrigger", "hand_type" },
    name = "Calvana Family",
    pronouns = "they_them",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { oc = true },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            for i, v in ipairs(context.scoring_hand) do
                if i > #context.scoring_hand - 2 then break end
                if not v.smsn_calvana_retrigger then
                    local counted = { v }
                    for j = i + 1, #context.scoring_hand do
                        if v:get_id() == context.scoring_hand[j]:get_id() then
                            counted[#counted + 1] = context.scoring_hand[j]
                        end
                    end
                    if #counted >= 3 then
                        counted[1].smsn_calvana_retrigger = true
                        counted[2].smsn_calvana_retrigger = true
                        counted[3].smsn_calvana_retrigger = true
                    end
                end
            end
        end

        if context.repetition and context.cardarea == G.play and context.other_card.smsn_calvana_retrigger then
            return { repetitions = 1 }
        end

        if context.after and not context.blueprint then
            for _, v in ipairs(G.playing_cards) do v.smsn_calvana_retrigger = false end
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "grouphug",
    attributes = { "xchips", "joker" },
    name = "Group Hug!",
    pronouns = "any_all",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    config = { extra = { xchips = 1.2 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 5,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xchips } }
    end,

    calculate = function(self, card, context)
        if context.other_joker and context.other_joker.config.center and context.other_joker.config.center.pools
            and (context.other_joker.config.center.pools.oc or context.other_joker.config.center.pools.guest) then
            return { xchips = card.ability.extra.xchips }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "madambroode",
    attributes = { "discard", "rank", "xmult", "perma_bonus", "modify_card" },
    name = "Madam Broode",
    atlas = "jokers",
    pos = { x = 3, y = 17 },
    soul_atlas = "broode",
    soul_pos = { x = 0, y = 0 },
    config = { extra = { xmult = 0.5 } },
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = false,
    demicolon_compat = false,

    set_sprites = function(self, card)
        local soul = card.children.floating_sprite
        if not soul then return end

        function soul:draw_from(center, pulse, rotation, x, y)
            -- Balatro aligns the wider soul sprite to the left edge of the card.
            local overhang = (self.scale.x - center.scale.x) / 2
            local offset = overhang / center.scale_mag * (center.VT.w / center.T.w)
                * center.VT.scale * (1 + (pulse or 0))
            local angle = center.VT.r + (rotation or 0)
            Sprite.draw_from(self, center, pulse, rotation,
                (x or 0) - offset * math.cos(angle), (y or 0) - offset * math.sin(angle))
        end
    end,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xmult } }
    end,

    calculate = function(self, card, context)
        if context.pre_discard and #G.hand.highlighted == 1 and not context.blueprint then
            local discarded_card = G.hand.highlighted[1]
            if SMODS.has_no_rank(discarded_card) then return end

            local retrieved_cards = {}
            for _, discarded in ipairs(G.discard.cards) do
                if not SMODS.has_no_rank(discarded) and discarded:get_id() == discarded_card:get_id() then
                    retrieved_cards[#retrieved_cards + 1] = discarded
                end
            end

            if #retrieved_cards == 0 then return end

            for index, retrieved in ipairs(retrieved_cards) do
                retrieved.ability.perma_x_mult =
                    (retrieved.ability.perma_x_mult or 0) + card.ability.extra.xmult
                draw_card(
                    G.discard,
                    G.hand,
                    index * 100 / #retrieved_cards,
                    "up",
                    true,
                    retrieved
                )
            end

            return {
                message = localize("k_upgrade_ex"),
                colour = G.C.MULT,
            }
        end
    end,
}

-- Inactive Jokers (not part of the load order)
if false then
    SMODS.Joker {
        key = "marmalade",
        attributes = {},
        name = "Marmalade Sandwich",
        atlas = "jokers",
        pos = { x = 7, y = 3 },
        pools = { wip = true },
        rarity = 1,
        cost = 3,
        blueprint_compat = false,
        unlocked = true,
        discovered = true,
        eternal_compat = true,
        perishable_compat = true,
        demicolon_compat = true,
    }

    SMODS.Joker {
        key = "robotface",
        attributes = { "enhancements", "modify_card", "face", "chance" },
        name = "Robot Face",
        atlas = "jokers",
        pos = { x = 0, y = 2 },
        config = { extra = { odds = 4 } },
        rarity = 1,
        cost = 5,
        blueprint_compat = false,
        unlocked = true,
        discovered = true,
        eternal_compat = true,
        perishable_compat = true,
        demicolon_compat = false,

        loc_vars = function(self, info_queue, card)
            local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'caravanpalace')
            info_queue[#info_queue + 1] = G.P_CENTERS.m_steel
            return { vars = { num, den } }
        end,

        calculate = function(self, card, context)
            if context.individual and context.cardarea == G.play and context.other_card
                and context.other_card:is_face()
                and SMODS.pseudorandom_probability(card, 'caravanpalace', 1, card.ability.extra.odds) then
                local other_card = context.other_card
                return {
                    func = function()
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                if other_card and not other_card.REMOVED then
                                    other_card:set_ability(G.P_CENTERS.m_steel, true)
                                    other_card:juice_up(0.3, 0.4)
                                    card:juice_up(0.3, 0.4)
                                    play_sound('tarot1', 0.9 + math.random() * 0.1, 0.8)
                                end
                                return true
                            end,
                        }))
                    end,
                }
            end
        end,
    }
end
