-- Shitpost Jokers

SMODS.Joker {
    key = "rambleydumpy",
    attributes = { "sell_value", "scaling", "on_sell", "generation", "consumable", "prevents_death" },
    name = "Rambley Dumpy",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    pools = { shitpost = true, rambley = true },
    config = { extra = { sell_value = 2, berries = 2, rambleberries_created = false } },
    rarity = 3,
    cost = 10,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        if not card.fake_card then info_queue[#info_queue + 1] = G.P_CENTERS.c_smsn_rambleberry end
        return {
            key = SMSN_silly_descriptions_enabled() and "j_smsn_rambleydumpy" or "j_smsn_rambleydumpy_informative",
            vars = { card.ability.extra.sell_value, card.ability.extra.berries },
        }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.game_over == false and context.main_eval and not context.blueprint then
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

        if context.selling_self and not card.ability.extra.rambleberries_created then
            card.ability.extra.rambleberries_created = true
            return {
                message = SMSN_create_rambleberries(card.ability.extra.berries, "rambleydumpy_sold") > 0
                    and localize("k_plus_dumpyrambley") or localize("k_no_room_ex"),
                colour = G.C.SECONDARY_SET.berry,
            }
        end

        if context.joker_type_destroyed and context.card == card and not card.ability.extra.rambleberries_created then
            card.ability.extra.rambleberries_created = true
            return {
                message = SMSN_create_rambleberries(card.ability.extra.berries, "rambleydumpy_destroyed") > 0
                    and localize("k_plus_dumpyrambley") or localize("k_no_room_ex"),
                colour = G.C.SECONDARY_SET.berry,
            }
        end

        if context.end_of_round and context.game_over and context.main_eval and not context.blueprint then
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
                saved = "Saved by Rambley Dumpy",
                colour = G.C.RED,
            }
        end
    end,
    credits = { character = { "rambley", "JakeNeutron" }, code = "ghost" },
}

SMODS.Joker {
    key = "boykisser",
    attributes = { "rank", "jack", "king", "perma_bonus", "mult" },
    name = "Boykisser",
    pools = { shitpost = true },
    atlas = "jokers",
    pos = { x = 6, y = 8 },
    config = { extra = { bonus = 2 } },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.bonus } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play
            and (context.other_card:get_id() == 11 or context.other_card:get_id() == 13) then
            context.other_card.ability.perma_mult = (context.other_card.ability.perma_mult or 0) + card.ability.extra.bonus
            return { message = localize('k_upgrade_ex'), colour = G.C.MULT }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "manicface",
    attributes = { "face", "mult", "xmult", "chips", "xchips", "economy" },
    name = "Manic Face",
    pools = { shitpost = true },
    atlas = "jokers",
    pos = { x = 3, y = 6 },
    soul_pos = { x = 4, y = 6 },
    config = { extra = { money = 1, xmult = 1.5, xchips = 1.25, mult = 10, chips = 50 } },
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
            key = SMSN_silly_descriptions_enabled() and "j_smsn_manicface" or "j_smsn_manicface_informative",
            vars = {
                card.ability.extra.money, card.ability.extra.xmult, card.ability.extra.xchips,
                card.ability.extra.mult, card.ability.extra.chips,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card:is_face() then
            return ({
                { dollars = card.ability.extra.money },
                { xmult = card.ability.extra.xmult },
                { xchips = card.ability.extra.xchips },
                { mult = card.ability.extra.mult },
                { chips = card.ability.extra.chips },
            })[pseudorandom("manicface", 1, 5)]
        end
    end,
    credits = { code = "ghost" },
}

SMSN_GLITCH_CHARS = "!\"#$%&'()+-*,./\\:;<=>?[]^_~"
SMSN_GLITCH_FONT_CACHE = {}

SMODS.DynaTextEffect {
    key = "glitching",
    func = function(dynatext, index, letter)
        if not letter.normal_letter then letter.normal_letter = letter.letter end
        local idx = pseudorandom("skip_" .. index, 1, #SMSN_GLITCH_CHARS)
        local char = SMSN_GLITCH_CHARS:sub(idx, idx)
        local font_key = dynatext.font.key or dynatext.font.file

        SMSN_GLITCH_FONT_CACHE[font_key] = SMSN_GLITCH_FONT_CACHE[font_key] or {}
        if not SMSN_GLITCH_FONT_CACHE[font_key][char] then
            SMSN_GLITCH_FONT_CACHE[font_key][char] = love.graphics.newText(dynatext.font.FONT, char)
        end
        letter.letter = SMSN_GLITCH_FONT_CACHE[font_key][char]
    end,
}

SMODS.Joker {
    key = "keepyapping",
    name = "Keep Yapping Your Mouth, Buddy",
    pronouns = "any_all",
    atlas = "keepyapping",
    attributes = { "bunny", "boss_blind", "mult" },
    pos = { x = 0, y = 0 },
    pools = { shitpost = true },
    config = { extra = { multper = 1 } },
    rarity = 2,
    unlocked = true,
    discovered = true,
    cost = 5,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.multper } }
    end,

    calculate = function(self, card, context)
        if context.joker_main and G.GAME.blind and G.GAME.blind:get_type() == "Boss"
            and G.GAME.blind.loc_debuff_lines and #G.GAME.blind.loc_debuff_text > 0 then
            return { mult = card.ability.extra.multper * #G.GAME.blind.loc_debuff_text }
        end
    end,
    credits = { code = "ghost" },
}

SMODS.Joker {
    key = "already_in_x",
    attributes = { "chips", "scaling", "joker", "mult", "xmult" },
    atlas = "jokers",
    pos = { x = 7, y = 15 },
    pools = { shitpost = true },
    config = { extra = { chips = 0, chip_gain = 5, has_scaled = false } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = false,

    loc_vars = function(self, info_queue, card)
        local names, seen = {}, {}
        for id, mod in pairs(SMODS.Mods or {}) do
            local mod_name = mod.display_name or mod.name or mod.id or id
            if type(mod_name) == "string" and mod_name ~= ""
                and #mod_name <= 28 and not seen[mod_name] then
                seen[mod_name] = true
                names[#names + 1] = mod_name
            end
        end
        table.sort(names)

        local picked = names[math.random(math.max(1, #names))] or "Berries & Honey"
        if #names > 1 and picked == card.smsn_already_in_x_mod_name then
            for index, name in ipairs(names) do
                if name == picked then
                    picked = names[index % #names + 1]
                    break
                end
            end
        end
        card.smsn_already_in_x_mod_name = picked

        local vars = { card.ability.extra.chip_gain, card.ability.extra.chips, picked }
        if not (SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled())
            or (not card.ability.extra.has_scaled and card.ability.extra.chips <= 0) then
            return { vars = vars }
        end

        return {
            key = "j_smsn_already_in_x_scaled",
            name_key = "j_smsn_already_in_x",
            vars = vars,
            main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "cm", padding = 0.03 },
                    nodes = {
                        {
                            n = G.UIT.R,
                            config = { align = "cm", minw = 3.4, minh = 3.4 },
                            nodes = {
                                { n = G.UIT.O, config = { object = SMODS.create_sprite(0, 0, 3.4, 3.4, "smsn_already_in_x_description", { x = 0, y = 0 }) } },
                            },
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "(Currently ", colour = G.C.UI.TEXT_INACTIVE, scale = 0.32 } },
                                { n = G.UIT.T, config = { text = "+" .. number_format(card.ability.extra.chips), colour = G.C.CHIPS, scale = 0.32 } },
                                { n = G.UIT.T, config = { text = " Chips)", colour = G.C.UI.TEXT_INACTIVE, scale = 0.32 } },
                            },
                        },
                    },
                },
            },
        }
    end,

    calculate = function(self, card, context)
        if context.scaling_card and context.card ~= card and context.card.ability
            and context.card.ability.set == "Joker"
            and type(context.ref_value) == "string"
            and context.ref_value:lower():sub(-4) == "mult"
            and not context.ref_value:lower():find("gain", 1, true)
            and not context.ref_value:lower():find("added", 1, true) then
            local ref_table = context.ref_table
            local ref_value = context.ref_value
            local previous_value = context.value

            return {
                post = {
                    func = function()
                        if ref_table[ref_value] > previous_value then
                            card.ability.extra.has_scaled = true
                            SMODS.scale_card(card, {
                                ref_value = "chips",
                                scalar_value = "chip_gain",
                                message_colour = G.C.CHIPS,
                            })
                        end
                    end,
                },
            }
        end

        if context.joker_main and card.ability.extra.chips > 0 then
            return { chips = card.ability.extra.chips }
        end
    end,
}

SMODS.DrawStep {
    key = "smsn_numberslop_shake",
    order = -15,
    func = function(card)
        if card.config.center_key ~= "j_smsn_numberslop" or not card.children.center then return end
        if (card.smsn_numberslop_shake_x or 0) == 0 and (card.smsn_numberslop_shake_y or 0) == 0 then return end

        card.children.center.VT.x = card.children.center.VT.x + (card.smsn_numberslop_shake_x or 0)
        card.children.center.VT.y = card.children.center.VT.y + (card.smsn_numberslop_shake_y or 0)
        card.smsn_numberslop_shake_drawn = true
    end,
}

SMODS.DrawStep {
    key = "smsn_numberslop_shake_reset",
    order = 85,
    func = function(card)
        if not card.smsn_numberslop_shake_drawn or not card.children.center then return end
        card.children.center.VT.x = card.children.center.VT.x - (card.smsn_numberslop_shake_x or 0)
        card.children.center.VT.y = card.children.center.VT.y - (card.smsn_numberslop_shake_y or 0)
        card.smsn_numberslop_shake_drawn = nil
    end,
}

SMODS.Joker {
    key = "numberslop",
    attributes = { "chips" },
    atlas = "jokers",
    pos = { x = 3, y = 16 },
    pools = { shitpost = true },
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,

    update = function(self, card, dt)
        local flames = G.ARGS and G.ARGS.score_intensity and G.ARGS.score_intensity.flames
        if card.area == G.jokers and G.STATE == G.STATES.HAND_PLAYED and type(flames) == "number" and flames > 0 then
            local radius = 0.08 + 0.36 * flames
            card.smsn_numberslop_shake_x = (love.math.random() * 2 - 1) * radius
            card.smsn_numberslop_shake_y = (love.math.random() * 2 - 1) * radius
        else
            card.smsn_numberslop_shake_x = 0
            card.smsn_numberslop_shake_y = 0
        end
    end,

    loc_vars = function(self, info_queue, card)
        return {
            main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "cm", padding = 0.02 },
                    nodes = {
                        {
                            n = G.UIT.R,
                            config = { align = "cm", minw = 6.2, minh = 6.2 * 213 / 840 },
                            nodes = {
                                { n = G.UIT.O, config = { object = SMODS.create_sprite(0, 0, 6.2, 6.2 * 213 / 840, "smsn_numberslop_equation", { x = 0, y = 0 }) } },
                            },
                        },
                    },
                },
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            for _, joker in ipairs(G.jokers.cards) do
                if joker.config.center_key == "j_smsn_numberslop" and not joker.debuff then
                    if joker ~= card then return end
                    break
                end
            end

            local rolled = pseudorandom("smsn_numberslop", 1, 20)
            return {
                chips = rolled - (SMODS.has_no_rank(context.other_card) and 0 or (context.other_card.base.nominal or 0)),
                remove_default_message = true,
                message = rolled .. " Chips",
                colour = G.C.CHIPS,
            }
        end
    end,
}

local function pooh_explosion(card)
    card.getting_sliced = true
    G.GAME.smsn_pooh_dead = true

    G.E_MANAGER:add_event(Event({
        func = function()
            local exp = SMODS.create_sprite(
                card.T.x - card.T.w / 2,
                card.T.y - card.T.h / 2,
                card.T.w * 2,
                card.T.h * 2,
                "smsn_realexplosion",
                { x = 0, y = 0 },
                {
                    frames = 17,
                    fps = 20,
                    frame_order = function(sprite)
                        return math.min(sprite.current_animation.current + 1, sprite.current_animation.frames - 1)
                    end,
                }
            )
            exp:set_role({
                major = card,
                role_type = "Minor",
                draw_major = card,
                offset = { x = -card.T.w / 2, y = -card.T.h / 2 },
            })
            card.children.smsn_realexplosion = exp
            return true
        end,
    }))

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = 0.9,
        func = function()
            if card.children.smsn_realexplosion then
                card.children.smsn_realexplosion:remove()
                card.children.smsn_realexplosion = nil
            end
            card:start_dissolve({ G.C.GOLD, G.C.ORANGE, G.C.RED })
            return true
        end,
    }))
end

SMODS.Joker {
    key = "pooh",
    attributes = { "xmult", "scaling", "enhancements", "chance", "economy" },
    name = "Winnie the Pooh",
    pools = { shitpost = true },
    enhancement_gate = "m_gold",
    atlas = "jokers",
    pos = { x = 3, y = 15 },
    config = {
        extra = {
            added_xmult = 0.2,
            current_xmult = 1,
            odds = 6,
            dollars_per_gain = 2,
            gains = 0,
            gold_scored_this_round = false,
            sprite_x = 2,
        },
    },
    rarity = 2,
    cost = 4,
    blueprint_compat = true,
    unlocked = true,
    discovered = true,
    eternal_compat = false,
    perishable_compat = true,
    demicolon_compat = true,

    update = function(self, card, dt)
        if not card.children.center then return end
        local dead = G.GAME and G.GAME.smsn_pooh_dead
        local sx = dead and 4 or (card.ability.extra.sprite_x or 2)
        local sy = dead and 7 or 15

        if card.smsn_pooh_sprite_x ~= sx or card.smsn_pooh_sprite_y ~= sy then
            card.smsn_pooh_sprite_x = sx
            card.smsn_pooh_sprite_y = sy
            card.children.center:set_sprite_pos({ x = sx, y = sy })
        end
    end,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "smsn_pooh_explode")
        return {
            key = (G.GAME and G.GAME.smsn_pooh_dead) and "j_smsn_pooh_dead"
                or (SMSN_silly_descriptions_enabled() and "j_smsn_pooh" or "j_smsn_pooh_informative"),
            vars = {
                card.ability.extra.added_xmult,
                num,
                den,
                card.ability.extra.dollars_per_gain,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint
            and SMODS.has_enhancement(context.other_card, "m_gold") then
            card.ability.extra.gold_scored_this_round = true
            card.ability.extra.gains = card.ability.extra.gains + 1
            SMODS.scale_card(card, {
                ref_value = "current_xmult",
                scalar_value = "added_xmult",
                message_key = "a_xmult",
                message_colour = G.C.MULT,
            })

            local target_sprite_x = card.ability.extra.current_xmult >= 3 and 5
                or (card.ability.extra.current_xmult >= 2.2 and 4
                or (card.ability.extra.current_xmult >= 1.6 and 3 or 2))

            if target_sprite_x > (card.smsn_pooh_pending_sprite_x or card.ability.extra.sprite_x or 2) then
                card.smsn_pooh_pending_sprite_x = target_sprite_x
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.15,
                    func = function()
                        if card.ability and card.children.center then
                            card.ability.extra.sprite_x = target_sprite_x
                            card.smsn_pooh_sprite_x = target_sprite_x
                            card.smsn_pooh_sprite_y = 15
                            card.children.center:set_sprite_pos({ x = target_sprite_x, y = 15 })
                            card:juice_up(0.4, 0.4)
                        end
                        if card.smsn_pooh_pending_sprite_x == target_sprite_x then
                            card.smsn_pooh_pending_sprite_x = nil
                        end
                        return true
                    end,
                }))
            end
        end

        if context.joker_main and card.ability.extra.current_xmult > 1 then
            return { xmult = card.ability.extra.current_xmult }
        end

        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            local scored = card.ability.extra.gold_scored_this_round
            card.ability.extra.gold_scored_this_round = false
            if scored and SMODS.pseudorandom_probability(card, "smsn_pooh_explode", 1, card.ability.extra.odds) then
                local payout = card.ability.extra.gains * card.ability.extra.dollars_per_gain
                if SMSN_rambley_companion_event then
                    SMSN_rambley_companion_event("pooh_explode")
                end
                pooh_explosion(card)
                return {
                    dollars = payout,
                    message = localize("k_smsn_kaboom_ex"),
                    colour = G.C.RED,
                }
            end
        end
    end,

    in_pool = function()
        return not (G.GAME and G.GAME.smsn_pooh_dead)
    end,
}

SMODS.Joker {
    key = "berryboy",
    attributes = { "chance", "generation", "tarot", "consumable", "on_sell" },
    name = "Berryboy Joker",
    pronouns = "he_him",
    atlas = "jokers",
    pos = { x = 3, y = 1 },
    pools = { shitpost = true },
    config = { extra = { odds = 2, used_this_round = false } },
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.c_death
        info_queue[#info_queue + 1] = G.P_CENTERS.c_hanged_man
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "smsn_berryboy")
        return { vars = { num, den } }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.used_this_round = false
        end

        if context.selling_card and not context.blueprint and not card.ability.extra.used_this_round
            and context.card.config.center.set == 'berry'
            and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit
            and SMODS.pseudorandom_probability(card, "smsn_berryboy", 1, card.ability.extra.odds) then
            card.ability.extra.used_this_round = true
            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1

            local chosen_card = pseudorandom('smsn_berryboy_card', 1, 2) == 1 and 'c_hanged_man' or 'c_death'
            G.E_MANAGER:add_event(Event({
                func = function()
                    local new_card = create_card("Tarot", G.consumeables, nil, nil, nil, nil, chosen_card, 'berryboy')
                    new_card:add_to_deck()
                    G.consumeables:emplace(new_card)
                    G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                    new_card:juice_up(0.3, 0.5)
                    return true
                end,
            }))
            return {
                message = chosen_card == 'c_hanged_man' and '+1 Hanged Man' or '+1 Death',
                colour = G.C.PURPLE,
            }
        end
    end,
    credits = { code = "ghost" },
}

SMSN_OVEN_HOVER_SERIAL = 0

local function oven_shuffle(words, seed)
    local shuffled = { unpack(words) }
    local state = (seed * 1664525 + 1013904223) % 4294967296
    for i = #shuffled, 2, -1 do
        state = (state * 1664525 + 1013904223) % 4294967296
        local swap = math.floor(state / 4294967296 * i) + 1
        shuffled[i], shuffled[swap] = shuffled[swap], shuffled[i]
    end
    return shuffled
end

function SMSN_oven_scramble_lines(seed)
    return {
        table.concat(oven_shuffle({ "When", "the", "last", "{C:dark_edition}Berry{}", "in", "your", "Tray", "is", "used" }, seed * 2 + 1), " "),
        table.concat(oven_shuffle({ "create", "{C:attention}2{}", "random", "{C:dark_edition}Berries{}", "after", "scoring" }, seed * 2 + 2), " "),
        "{C:inactive}(Once per round){}",
    }
end

local function oven_set_runtime_description(lines)
    local desc = G and G.localization and G.localization.descriptions
        and G.localization.descriptions.Joker and G.localization.descriptions.Joker["j_smsn_oven"]
    if not desc or not loc_parse_string then return end

    desc.text = lines
    desc.text_parsed = {}
    for _, line in ipairs(lines) do
        desc.text_parsed[#desc.text_parsed + 1] = loc_parse_string(line)
    end
end

if not SMSN_oven_hover_hooked then
    SMSN_oven_hover_hooked = true
    local oven_hover_ref = Card.hover
    function Card:hover()
        if self.config and self.config.center and self.config.center.key == "j_smsn_oven"
            and SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled() then
            SMSN_OVEN_HOVER_SERIAL = SMSN_OVEN_HOVER_SERIAL + 1
            self.smsn_oven_scrambled_lines = SMSN_oven_scramble_lines(SMSN_OVEN_HOVER_SERIAL)
        end
        return oven_hover_ref(self)
    end
end

local function oven_is_last_available_berry(berry)
    if not (berry and G.smsn_tray and berry.area == G.smsn_tray
        and berry.ability and berry.ability.set == "berry") then
        return false
    end

    local avail, found = 0, false
    for _, tray_berry in ipairs(G.smsn_tray.cards or {}) do
        if tray_berry.ability and tray_berry.ability.set == "berry"
            and not tray_berry.REMOVED and not tray_berry.getting_sliced
            and not (type(tray_berry.ability.extra) == "table" and tray_berry.ability.extra.in_use) then
            avail = avail + 1
            if tray_berry == berry then found = true end
        end
    end
    return found and avail == 1
end

SMODS.Joker {
    key = "oven",
    attributes = { "generation", "consumable" },
    name = "Why Do They Call It Oven When",
    pools = { shitpost = true },
    atlas = "jokers",
    pos = { x = 0, y = 17 },
    config = { extra = { berries = 2, armed = false, used_this_round = false } },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    unlocked = true,
    discovered = true,
    eternal_compat = true,
    perishable_compat = true,
    demicolon_compat = true,

    loc_vars = function(self, info_queue, card)
        if SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled() then
            oven_set_runtime_description(
                (card and card.smsn_oven_scrambled_lines) or SMSN_oven_scramble_lines(SMSN_OVEN_HOVER_SERIAL + 1)
            )
            return { key = "j_smsn_oven" }
        end
        return {
            key = "j_smsn_oven_informative",
            vars = { card and card.ability.extra.berries or self.config.extra.berries },
        }
    end,

    calculate = function(self, card, context)
        if context.setting_blind and not context.blueprint then
            card.ability.extra.armed = false
            card.ability.extra.used_this_round = false
        end

        if context.using_consumeable and not context.blueprint
            and not card.ability.extra.used_this_round and not card.ability.extra.armed
            and oven_is_last_available_berry(context.consumeable) then
            card.ability.extra.armed = true
        end

        if context.after and not context.blueprint and card.ability.extra.armed
            and not card.ability.extra.used_this_round then
            card.ability.extra.armed = false
            card.ability.extra.used_this_round = true
            local amount = card.ability.extra.berries
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.25,
                func = function()
                    local created = 0
                    for i = 1, amount do
                        if not SMSN_create_random_berry("oven_" .. i) then break end
                        created = created + 1
                    end
                    if created > 0 then
                        play_sound("timpani")
                        card:juice_up(0.3, 0.5)
                        card_eval_status_text(card, "extra", nil, nil, nil, {
                            message = localize { type = "variable", key = "k_smsn_plus_berries", vars = { created } },
                            colour = G.C.DARK_EDITION,
                        })
                    end
                    return true
                end,
            }))
            return {
                message = localize("k_smsn_preheated"),
                colour = G.C.ORANGE,
            }
        end
    end,
    credits = { idea = "sappy" },
}
