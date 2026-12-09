-- Cookie
SMODS.Enhancement {
    key = 'cookie',
    atlas = 'centers',
    pos = { x = 0, y = 0 },
    config = { bonus = 50, mult = 15, extra = { uses = 4 } },
    replace_base_card = true,
    no_rank = true,
    no_suit = true,
    always_scores = true,

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.bonus, card.ability.mult, card.ability.extra.uses } }
    end,

    calculate = function(self, card, context)
        if context.main_scoring and (context.cardarea == G.play or context.cardarea == G.hand) then
            card.ability.extra.uses = math.max(0, (card.ability.extra.uses or 0) - 1)
        end

        if context.destroy_card
            and context.cardarea == G.play
            and context.destroy_card == card
            and card.ability.extra.uses <= 0 then
            return { remove = true }
        end
    end,
}

-- the unfathomable uses a sticker for its effect, Sorry vega!
SMODS.Sticker {
    key = "unfathomable",
    badge_colour = HEX("181427"),
    hide_badge = true,
    should_apply = false,
    rate = 0,
    replace_base_card = true,
    no_rank = true,
    no_suit = true,

    draw = function() end,

    apply = function(self, card, value)
        if value then
            if not card.ability[self.key] then
                card.ability[self.key] = {
                    had_no_ui = card.no_ui ~= nil,
                    previous_no_ui = card.no_ui,
                }
            end
            card.no_ui = true
        else
            G.smsn_unfathomable_marker = card.ability[self.key]
            card.ability[self.key] = nil
            if type(G.smsn_unfathomable_marker) == "table" and G.smsn_unfathomable_marker.had_no_ui then
                card.no_ui = G.smsn_unfathomable_marker.previous_no_ui
            else
                card.no_ui = nil
            end
        end
    end,
}

-- WEAR A CRITTER CUFF!!!!!!!!!!!!
SMODS.Enhancement {
    key = 'critter',
    atlas = 'centers',
    pos = { x = 3, y = 0 },
    pools = { rambley = true },
    config = { extra = { chips_per_discard = 5 } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.chips_per_discard,
                card.ability.extra.chips_per_discard * (G.GAME and G.GAME.smsn_cards_discarded_this_round or 0),
            },
        }
    end,

    calculate = function(self, card, context)
        if context.main_scoring and context.cardarea == G.play
            and (G.GAME.smsn_cards_discarded_this_round or 0) > 0 then
            return { chips = card.ability.extra.chips_per_discard * (G.GAME.smsn_cards_discarded_this_round or 0) }
        end
    end,
}

-- omnomnom
SMODS.Enhancement {
    key = 'sourdough',
    atlas = 'centers',
    pos = { x = 2, y = 0 },
    config = { extra = { xmult = 1, xmult_gain = 0.5 } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.xmult,
                card.ability.extra.xmult_gain,
                card.ability.extra.xmult + card.ability.extra.xmult_gain * (G.GAME and G.GAME.smsn_sourdough_destroyed or 0),
                G.GAME and G.GAME.smsn_sourdough_destroyed or 0,
            },
        }
    end,

    calculate = function(self, card, context)
        if context.main_scoring and context.cardarea == G.play then
            return {
                xmult = card.ability.extra.xmult + card.ability.extra.xmult_gain * (G.GAME.smsn_sourdough_destroyed or 0),
            }
        end
    end,
}