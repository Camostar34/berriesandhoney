-- Special thanks to Cassknows for these shaders!
local smsn_valid_glazes = {
    "e_smsn_redglaze",
    "e_smsn_blueglaze",
    "e_smsn_yellowglaze",
    "e_smsn_brownglaze",
    "e_smsn_orangeglaze",
    "e_smsn_candyglaze",
}

function smsn_apply_random_glaze(card)
    card:set_edition(pseudorandom_element(smsn_valid_glazes, pseudoseed("smsn_glaze")), true, true)
end

function smsn_apply_different_glaze(card)
    local edition = card.edition and G.P_CENTERS[card.edition.key]
    if not (edition and edition.pools and edition.pools.Glaze) then
        return smsn_apply_random_glaze(card)
    end

    local available_glazes = {}
    for _, glaze in ipairs(smsn_valid_glazes) do
        if glaze ~= card.edition.key then available_glazes[#available_glazes + 1] = glaze end
    end
    card:set_edition(pseudorandom_element(available_glazes, pseudoseed("smsn_glaze")), true, true)
end

local smsn_set_ability_ref = Card.set_ability
function Card:set_ability(center, initial, delay_sprites)
    local result = smsn_set_ability_ref(self, center, initial, delay_sprites)
    if G.GAME and G.GAME.modifiers and G.GAME.modifiers.smsn_frosted_combo
        and self.config.center.key == "m_smsn_cookie" then
        smsn_apply_random_glaze(self)
    end
    return result
end

for _, tex in ipairs({
    "redglaze", "blueglaze", "yellowglaze", "brownglaze", "orangeglaze", "greenglaze", "candyglaze",
}) do
    SMODS.Atlas { key = tex .. "_tex", path = tex .. "2x.png", px = 71, py = 95 }
    SMODS.Shader {
        key = tex,
        path = "glazed.fs",
        send_vars = function(sprite, card)
            if card and not card.asdf then card.asdf = math.random() end
            return {
                aux_img = G.ASSET_ATLAS["smsn_" .. tex .. "_tex"].image,
                aux_num = card and card.asdf or 0,
            }
        end,
    }
end

SMODS.Atlas { key = "rambunctious_tex", path = "rambunctious.png", px = 71, py = 95 }

SMODS.Shader {
    key = "plentiful",
    path = "plentiful.fs",
}

SMODS.Edition {
    key = "plentiful",
    shader = "plentiful",
    discovered = true,
    in_shop = false,
    weight = 0,
    badge_colour = HEX("C99639"),
    sound = { sound = "foil1", per = 1.3, vol = 0.5 },
    config = { berry_double = 2 },
    pack_chance = 0.05,
    in_pool = function() return false end,
}

SMODS.Shader {
    key = "rambunctious",
    path = "rambunctious.fs",
    send_vars = function()
        return { aux_img = G.ASSET_ATLAS["smsn_rambunctious_tex"].image }
    end,
}

smsn_remove_glazed = function(card)
    if card and card.edition and card.edition.key and G.GAME then
        G.GAME.smsn_activated_glazes = G.GAME.smsn_activated_glazes or {}
        G.GAME.smsn_activated_glazes[card.edition.key] = true
        check_for_unlock {
            type = "smsn_glaze_activated",
            glaze = card.edition.key,
        }
    end

    if card and not next(SMODS.find_card("j_smsn_buttercream")) then
        if G.GAME.used_vouchers and G.GAME.used_vouchers.v_smsn_lay_it_on_thick and G.P_CENTERS.v_smsn_lay_it_on_thick and
            SMODS.pseudorandom_probability(card, "smsn_lay_it_on_thick", 1,
                G.P_CENTERS.v_smsn_lay_it_on_thick.config.extra.odds) then
            card:juice_up(0.3, 0.3)
            return
        end
        local cassknows_active = next(SMODS.find_card("j_smsn_cassknows")) and not card.smsn_preserve_glaze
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
            trigger = "immediate",
            func = function()
                card:set_edition(nil, nil, true)
                if cassknows_active then
                    card.smsn_cassknows_debuff = true
                    SMODS.debuff_card(card, true, "smsn_cassknows")
                end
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
end

smsn_change_glaze = function(card)
    if card and card.edition and G.P_CENTERS[card.edition.key] and G.P_CENTERS[card.edition.key].pools
        and G.P_CENTERS[card.edition.key].pools.Glaze and next(SMODS.find_card("j_smsn_buttercream")) then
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
            trigger = "immediate",
            func = function()
                smsn_apply_different_glaze(card)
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
end

SMODS.Edition {
    key = "rambunctious",
    shader = "rambunctious",
    discovered = true,
    in_shop = false,
    weight = 0,
    badge_colour = HEX("5B45A8"),
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { playing_x_score = 1.2, joker_x_score = 1.5 },

    in_pool = function() return false end,

    loc_vars = function(self, info_queue, card)
        return { vars = { self.config.playing_x_score, self.config.joker_x_score } }
    end,

    calculate = function(self, card, context)
        if card.ability.set == "Joker" and
            (context.post_joker or (context.joker_main and context.retrigger_joker)) then
            return { rambley_xscore = card.edition.joker_x_score or self.config.joker_x_score }
        end
        if context.main_scoring and context.cardarea == G.play then
            return { rambley_xscore = card.edition.playing_x_score or self.config.playing_x_score }
        end
    end,
}

SMODS.Edition {
    key = "redglaze",
    shader = "redglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { extra = { multbonus = 2 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { self.config.extra.multbonus } }
    end,

    calculate = function(self, card, context)
        if (context.post_joker or context.main_scoring) and context.cardarea == G.play then
            return {
                xmult = (card and card.edition and card.edition.extra and card.edition.extra.multbonus) or self.config.extra.multbonus,
            }
        end
        if context.final_scoring_step and context.cardarea == G.play and card then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "blueglaze",
    shader = "blueglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { extra = { chipbonus = 125 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { self.config.extra.chipbonus } }
    end,

    calculate = function(self, card, context)
        if (context.post_joker or context.main_scoring) and context.cardarea == G.play then
            return {
                chips = (card and card.edition and card.edition.extra and card.edition.extra.chipbonus) or self.config.extra.chipbonus,
            }
        end
        if context.final_scoring_step and context.cardarea == G.play and card then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "candyglaze",
    shader = "candyglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { extra = { chipbonus = 1.5 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { self.config.extra.chipbonus } }
    end,

    calculate = function(self, card, context)
        if (context.post_joker or context.main_scoring) and context.cardarea == G.play then
            return {
                xchips = (card and card.edition and card.edition.extra and card.edition.extra.chipbonus) or self.config.extra.chipbonus,
            }
        end
        if context.final_scoring_step and context.cardarea == G.play and card then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "yellowglaze",
    shader = "yellowglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { extra = { dollarbonus = 4 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { math.floor(self.config.extra.dollarbonus) } }
    end,

    calculate = function(self, card, context)
        if (context.post_joker or context.main_scoring) and context.cardarea == G.play then
            return {
                dollars = math.floor((card and card.edition and card.edition.extra and card.edition.extra.dollarbonus) or self.config.extra.dollarbonus),
            }
        end
        if context.final_scoring_step and context.cardarea == G.play and card then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "brownglaze",
    shader = "brownglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = { card_limit = 1, extra = { areasize = 1 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { math.floor(self.config.extra.areasize) } }
    end,

    calculate = function(self, card, context)
        if (context.final_scoring_step and context.cardarea == G.play) or
            (context.discard and context.other_card == card) then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "orangeglaze",
    shader = "orangeglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },
    config = {},

    loc_vars = function(self, info_queue, card) return {} end,

    calculate = function(self, card, context)
        if context.final_scoring_step and context.cardarea == G.play and card then
            smsn_remove_glazed(card)
            smsn_change_glaze(card)
        end
    end,
}

SMODS.Edition {
    key = "greenglaze",
    shader = "greenglaze",
    pools = { Glaze = true },
    in_shop = false,
    weight = 0,
    sound = { sound = "polychrome1", per = 1.2, vol = 0.7 },

    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play and card then
            if not card.smsn_greenglaze_triggered then
                card.smsn_greenglaze_triggered = true
                smsn_remove_glazed(card)
                smsn_change_glaze(card)
            end
            return { repetitions = 1 }
        end
        if context.after and card then
            card.smsn_greenglaze_triggered = nil
        end
    end,
}
