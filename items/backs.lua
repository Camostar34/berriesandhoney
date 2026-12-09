function SMSN_apply_bountiful_modifiers(config)
    if not (G and G.GAME) then return end

    G.GAME.modifiers = G.GAME.modifiers or {}
    G.GAME.modifiers.smsn_picnic_pack_rate = config.picnic_pack_rate or 3
    G.GAME.modifiers.smsn_berry_tray_slots =
        math.max(G.GAME.modifiers.smsn_berry_tray_slots or 0, config.berry_tray_slots or 0)

    if not G.GAME.modifiers.smsn_bountiful_fruit_salad then
        G.GAME.modifiers.smsn_bountiful_fruit_salad = true
        G.E_MANAGER:add_event(Event({
            func = function()
                if G.smsn_tray and SMSN_has_berry_space() then
                    SMODS.add_card {
                        key = 'c_smsn_fruitsalad',
                        area = G.smsn_tray,
                        skip_materialize = true,
                        no_edition = true,
                    }
                end
                return true
            end,
        }))
    end
end

SMODS.Back {
    key = "organic",
    name = "Organic Deck",
    atlas = "backs",
    pos = { x = 6, y = 0 },
    config = {
        berry_tray_slots = 2,
        picnic_pack_rate = 3,
        joker_slot = -1,
    },

    loc_vars = function(self, info_queue, back)
        return { vars = { self.config.berry_tray_slots, self.config.joker_slot } }
    end,

    apply = function(self)
        SMSN_apply_bountiful_modifiers(self.config)
    end,
}

if not SMODS.ObjectTypes.smsn_berry_themed then
    SMODS.ObjectType {
        key = 'smsn_berry_themed',
        default = 'j_smsn_uncrustable',
        cards = {},
        inject = function(self)
            SMODS.ObjectType.inject(self)
            for _, k in ipairs({
                'j_ccc_strawberry',
                'j_ccc_wingedstrawberry',
                'j_ccc_strawberrypie',
                'j_ccc_moonberry',
                'j_SEMBY_berry_blue',
                'j_SEMBY_berry_golden',
                'j_SEMBY_berry_shimmer',
                'j_SEMBY_berry_straw',
                'j_entr_miracle_berry',
                'j_rcb_blueberries',
                'j_entr_elderberries',
                'j_entr_strawberry_pie',
                'j_paperback_tanghulu',
            }) do
                if G.P_CENTERS[k] then
                    self:inject_card(G.P_CENTERS[k])
                end
            end
        end,
    }
end

SMODS.Back {
    key = "sticky",
    name = "Sticky Deck",
    atlas = "backs",
    pos = { x = 1, y = 0 },
    config = {
        consumables = { 'c_devil' },
        no_interest = true,
    },

    loc_vars = function(self, info_queue, back)
        if info_queue then
            info_queue[#info_queue + 1] = G.P_CENTERS.c_devil
            info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
            info_queue[#info_queue + 1] = G.P_CENTERS.v_smsn_wax_cells
            info_queue[#info_queue + 1] = G.P_CENTERS.v_smsn_royal_honeycomb
        end
        return { vars = {} }
    end,

    apply = function(self)
        SMSN_apply_starting_voucher("v_smsn_wax_cells")
        SMSN_apply_starting_voucher("v_smsn_royal_honeycomb")
    end,
}

if not SMODS.ObjectTypes.smsn_sticky then
    SMODS.ObjectType {
        key = 'smsn_sticky',
        default = 'j_golden_ticket',
        cards = {},
        inject = function(self)
            SMODS.ObjectType.inject(self)
            for _, key in ipairs({
                'j_golden',
                'j_golden_ticket',
                'j_midas_mask',
                'j_phanta_fanta',
                'j_pwx_honey',
                'j_nflame_cstar',
                'j_paperback_golden_egg',
                'j_paperback_golden_apple',
                'j_paperback_chocolate_coins',
                'j_paperback_deviled_egg',
                'j_paperback_champagne',
                'j_entr_gold_bar',
                'j_bf_abomihoney',
                'j_artb_gold_plating',
                'j_ccc_goldenstrawberry',
                'j_ccc_wingedgoldenstrawberry',
                'j_cry_goldjoker',
                'j_mf_goldencarrot',
                'j_mf_marigold',
                'j_ortalab_fools_gold',
                'j_SEMBY_berry_golden',
            }) do
                if G.P_CENTERS[key] then
                    self:inject_card(G.P_CENTERS[key])
                end
            end
            for k, center in pairs(G.P_CENTERS) do
                if k:sub(1, 6) == 'j_bee_' then
                    self:inject_card(center)
                end
            end
        end,
    }
end

function SMSN_add_cookie_card()
    if not (G and G.deck) then return nil end
    local card = SMODS.add_card {
        set = 'Base',
        enhancement = 'm_smsn_cookie',
        area = G.deck,
    }
    if card then
        SMODS.calculate_context {
            playing_card_added = true,
            cards = { card },
        }
    end
    return card
end

SMODS.Back {
    key = "frosted",
    name = "Frosted Deck",
    config = { consumables = { 'c_smsn_page_of_sweets' } },
    atlas = "backs",
    pos = { x = 5, y = 0 },
    unlocked = false,

    check_for_unlock = function(self, args)
        if args.type ~= "hand" or not args.scoring_hand then return false end
        local count = 0
        for _, card in ipairs(args.scoring_hand) do
            if SMODS.has_enhancement(card, "m_smsn_cookie") then
                count = count + 1
            end
        end
        return count >= 3
    end,

    apply = function(self)
        G.E_MANAGER:add_event(Event({
            func = function()
                SMSN_add_cookie_card()
                return true
            end,
        }))
    end,

    calculate = function(self, back, context)
        if context.ante_change and context.ante_end and context.ante_change > 0 then
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMSN_add_cookie_card()
                    return true
                end,
            }))
        end
    end,
}

SMODS.Back {
    key = "cellar",
    name = "Cellar Deck",
    atlas = "backs",
    pos = { x = 0, y = 0 },
    unlocked = false,

    check_for_unlock = function(self, args)
        return args.type == "smsn_berry_used" and G.GAME and (G.GAME.smsn_max_fermentation_berries_used or 0) >= 3
    end,

    apply = function(self)
        G.E_MANAGER:add_event(Event({
            func = function()
                if not (G.jokers and G.smsn_tray) then return false end

                SMODS.add_card {
                    set = "Joker",
                    area = G.jokers,
                    key = "j_smsn_finewine",
                    no_edition = true,
                    skip_materialize = true,
                }:set_eternal(true)

                local berry = SMSN_poll_berry("cellar_deck", { role = "fermenting" })
                if berry then
                    SMODS.add_card {
                        set = "berry",
                        area = G.smsn_tray,
                        key = berry,
                        no_edition = true,
                        skip_materialize = true,
                    }
                end
                return true
            end,
        }))
    end,
}

SMODS.Back {
    key = "defunct",
    name = "Defunct Deck",
    atlas = "backs",
    pos = { x = 2, y = 0 },
    pools = { rambley = true },
    unlocked = false,
    initial_deck = {
        Ranks = { "Queen", "King" },
        exclude = true,
    },

    check_for_unlock = function(self, args)
        return args.type == "win"
            and SMSN_current_deck_key() == "b_abandoned"
            and SMSN_has_owned_joker_in_pool("rambley")
    end,

    apply = function(self, back)
        G.E_MANAGER:add_event(Event({
            func = function()
                local card = SMODS.add_card {
                    set = 'Joker',
                    area = G.jokers,
                    key = 'j_smsn_commonrambley',
                    no_edition = true,
                }
                card:set_edition({ foil = true }, true, true)
                card:set_eternal(true)
                return true
            end,
        }))
    end,

    calculate = function(self, back, context)
        if context.playing_card_added and context.cards then
            for _, card in ipairs(context.cards) do
                if card:is_face() then
                    if SMSN_rambley_companion_event then
                        SMSN_rambley_companion_event("defunct_face")
                    end
                    if not (G.GAME.modifiers and G.GAME.modifiers.smsn_defunct_combo) then
                        card:set_edition({ holo = true }, true, true)
                    end
                end
            end
        end
    end,
}

-- ROKUYO DECK
SMSN_ROKUYO_DAYS = {
    [1] = { name = "Senshou",    desc = "Small/Big Blind x2, Boss x0.5" },
    [2] = { name = "Tomobiki",   desc = "Small/Boss Blind x2, Big x0.5" },
    [3] = { name = "Senbu",      desc = "Boss Blind x2, Small/Big x0.5" },
    [4] = { name = "Shakku",     desc = "Big Blind x2, Small/Boss x0.5" },
    [5] = { name = "Taian",      desc = "All Probabilities x2" },
    [6] = { name = "Butsumetsu", desc = "All Probabilities x0.5" },
}

SMSN_ROKUYO_PROB_RULES = {
    [1] = { Small = 2,   Big = 2,   Boss = 0.5 },
    [2] = { Small = 2,   Big = 0.5, Boss = 2   },
    [3] = { Small = 0.5, Big = 0.5, Boss = 2   },
    [4] = { Small = 0.5, Big = 2,   Boss = 0.5 },
    [5] = { Small = 2,   Big = 2,   Boss = 2   },
    [6] = { Small = 0.5, Big = 0.5, Boss = 0.5 },
}

function SMSN_generate_rokuyo_ui()
    local rows = {}
    for i, day_data in ipairs(SMSN_ROKUYO_DAYS) do
        local active = (i == ((G.GAME and G.GAME.rokuyo_day) or 1))
        local nodes = {
            {
                n = G.UIT.R,
                config = { align = "cm" },
                nodes = {
                    {
                        n = G.UIT.T,
                        config = {
                            text = day_data.name,
                            scale = active and 0.5 or 0.4,
                            colour = active and G.C.GOLD or G.C.UI.TEXT_INACTIVE,
                            shadow = active,
                        },
                    },
                },
            },
        }
        if active then
            nodes[#nodes + 1] = {
                n = G.UIT.R,
                config = { align = "cm", padding = 0.05 },
                nodes = {
                    { n = G.UIT.T, config = { text = day_data.desc, scale = 0.32, colour = G.C.WHITE } },
                },
            }
        end
        rows[#rows + 1] = {
            n = G.UIT.R,
            config = { align = "cm", padding = 0.02, minw = 3.0 },
            nodes = { { n = G.UIT.C, config = { align = "cm" }, nodes = nodes } },
        }
    end

    return {
        n = G.UIT.ROOT,
        config = { align = "cm", colour = G.C.CLEAR },
        nodes = { { n = G.UIT.C, config = { align = "cm", padding = 0.1 }, nodes = rows } },
    }
end

function SMSN_rokuyo_set_for_ante(ante)
    G.GAME.rokuyo_schedule = G.GAME.rokuyo_schedule or {}
    if G.GAME.rokuyo_schedule[ante] then
        G.GAME.rokuyo_day = G.GAME.rokuyo_schedule[ante]
        return G.GAME.rokuyo_day
    end

    if not G.GAME.rokuyo_bag or #G.GAME.rokuyo_bag == 0 then
        G.GAME.rokuyo_bag = { 1, 2, 3, 4, 5, 6 }
    end

    local valid = {}
    for i, day in ipairs(G.GAME.rokuyo_bag) do
        if ante ~= 1 or (day ~= 5 and day ~= 6) then
            valid[#valid + 1] = i
        end
    end
    if #valid == 0 then
        G.GAME.rokuyo_bag = { 1, 2, 3, 4, 5, 6 }
        for i, day in ipairs(G.GAME.rokuyo_bag) do
            if ante ~= 1 or (day ~= 5 and day ~= 6) then
                valid[#valid + 1] = i
            end
        end
    end

    local pick = pseudorandom_element(valid, pseudoseed("smsn_rokuyo_" .. tostring(ante)))
    G.GAME.rokuyo_day = G.GAME.rokuyo_bag[pick]
    G.GAME.rokuyo_schedule[ante] = G.GAME.rokuyo_day
    table.remove(G.GAME.rokuyo_bag, pick)

    return G.GAME.rokuyo_day
end

SMODS.Back {
    key = "rokuyo",
    name = "Rokuyo Deck",
    atlas = "backs",
    pos = { x = 4, y = 0 },

    apply = function(self, back)
        G.GAME.rokuyo_schedule = {}
        G.GAME.rokuyo_bag = { 1, 2, 3, 4, 5, 6 }
        G.GAME.rokuyo_last_ante = (G.GAME.round_resets and G.GAME.round_resets.ante) or 1
        SMSN_rokuyo_set_for_ante(G.GAME.rokuyo_last_ante)
    end,

    calculate = function(self, back, context)
        if context.ante_change then
            G.GAME.rokuyo_last_ante = math.max(1, (G.GAME.rokuyo_last_ante or 1) + (context.ante_change or 0))
            return {
                message = (SMSN_ROKUYO_DAYS[SMSN_rokuyo_set_for_ante(G.GAME.rokuyo_last_ante)] or {}).name or "Unknown",
                colour = G.C.GOLD,
            }
        end

        if context.mod_probability then
            if not G.GAME.rokuyo_day then
                SMSN_rokuyo_set_for_ante((G.GAME.round_resets and G.GAME.round_resets.ante) or 1)
            end
            if not G.GAME.rokuyo_day or not G.GAME.blind then return end

            if SMSN_ROKUYO_PROB_RULES[G.GAME.rokuyo_day]
                and SMSN_ROKUYO_PROB_RULES[G.GAME.rokuyo_day][G.GAME.blind:get_type()] then
                return { numerator = SMSN_ROKUYO_PROB_RULES[G.GAME.rokuyo_day][G.GAME.blind:get_type()] }
            end
        end
    end,
}

if not SMSN_rokuyo_hover_hooked then
    SMSN_rokuyo_hover_hooked = true
    local original_card_hover = Card.hover
    function Card:hover()
        if self.area == G.deck
            and G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect
            and G.GAME.selected_back.effect.center and G.GAME.selected_back.effect.center.key == 'b_smsn_rokuyo' then
            self.config.h_popup = {
                n = G.UIT.C,
                config = { align = "cm", padding = 0.1 },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = { align = (self.params and self.params.deck_preview and "bm" or "cm") },
                        nodes = {
                            {
                                n = G.UIT.C,
                                config = { align = "cm", minh = 1.5, r = 0.1, colour = G.C.L_BLACK, padding = 0.1, outline = 1 },
                                nodes = {
                                    {
                                        n = G.UIT.R,
                                        config = { align = "cm", r = 0.1, minw = 3, maxw = 4, minh = 0.4 },
                                        nodes = {
                                            {
                                                n = G.UIT.O,
                                                config = {
                                                    object = UIBox {
                                                        definition = {
                                                            n = G.UIT.ROOT,
                                                            config = { align = "cm", colour = G.C.CLEAR },
                                                            nodes = {
                                                                {
                                                                    n = G.UIT.O,
                                                                    config = {
                                                                        object = DynaText({
                                                                            string = "Rokuyo Phases",
                                                                            maxw = 4,
                                                                            colours = { G.C.WHITE },
                                                                            shadow = true,
                                                                            bump = true,
                                                                            scale = 0.5,
                                                                            pop_in = 0,
                                                                            silent = true,
                                                                        }),
                                                                    },
                                                                },
                                                            },
                                                        },
                                                        config = { offset = { x = 0, y = 0 }, align = "cm" },
                                                    },
                                                },
                                            },
                                        },
                                    },
                                    {
                                        n = G.UIT.R,
                                        config = { align = "cm", colour = G.C.CLEAR, minh = 1.3, maxh = 6, minw = 3, maxw = 4, r = 0.1 },
                                        nodes = {
                                            {
                                                n = G.UIT.O,
                                                config = { object = UIBox { definition = SMSN_generate_rokuyo_ui(), config = { offset = { x = 0, y = 0 } } } },
                                            },
                                        },
                                    },
                                },
                            },
                        },
                    },
                },
            }
            self.config.h_popup_config = self:align_h_popup()
            return Node.hover(self)
        end
        return original_card_hover(self)
    end
end

SMODS.Back {
    key = "cuddly",
    name = "Cuddly Deck",
    atlas = "backs",
    pos = { x = 7, y = 0 },
    unlocked = false,

    check_for_unlock = function(self, args)
        return args.type == "win" and SMSN_has_owned_joker_in_pool("guest")
    end,

    loc_vars = function(self, info_queue, back)
        if info_queue then info_queue[#info_queue + 1] = G.P_CENTERS.e_holo end
        return {}
    end,

    apply = function(self)
        G.E_MANAGER:add_event(Event({
            func = function()
                local pool = {}
                for k, v in pairs(G.P_CENTERS) do
                    if v.pools and v.pools.guest and k:find("smsn_", 1, true) then
                        pool[#pool + 1] = k
                    end
                end

                local card = create_card(
                    'Joker', G.jokers, nil, nil, nil, nil,
                    #pool > 0 and pseudorandom_element(pool, pseudoseed('cuddly_guest')) or 'j_joker',
                    'cuddly_spawn'
                )
                card:set_edition({ holo = true }, true, true)
                card:add_to_deck()
                G.jokers:emplace(card)
                return true
            end,
        }))
    end,
}
