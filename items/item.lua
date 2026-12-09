SMODS.Consumable {
    key = 'retinalbloom',
    attributes = { "seals", "modify_card" },
    set = 'Spectral',
    atlas = 'spectrals',
    pos = { x = 0, y = 0 },
    config = { extra = { seal = 'smsn_freshness' }, max_highlighted = 1 },

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_SEALS[card.ability.extra.seal]
        return { vars = { card.ability.max_highlighted } }
    end,

    use = function(self, card, area, copier)
        local conv_card = G.hand.highlighted[1]
        G.E_MANAGER:add_event(Event({
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end,
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.1,
            func = function()
                conv_card:set_seal(card.ability.extra.seal, nil, true)
                return true
            end,
        }))

        delay(0.5)
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.2,
            func = function()
                G.hand:unhighlight_all()
                return true
            end,
        }))
    end,
}

SMODS.Consumable {
    key = "rebrand",
    attributes = { "editions", "modify_card", "joker" },
    set = "Spectral",
    atlas = "spectrals",
    pos = { x = 2, y = 0 },
    config = { max_highlighted = 2 },

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.e_smsn_rambunctious
        return { vars = { card.ability.max_highlighted } }
    end,

    can_use = function(self, card)
        return ((G.jokers and #G.jokers.highlighted or 0) == 1 and (G.hand and #G.hand.highlighted or 0) == 0)
            or ((G.jokers and #G.jokers.highlighted or 0) == 0
                and (G.hand and #G.hand.highlighted or 0) >= 1
                and (G.hand and #G.hand.highlighted or 0) <= card.ability.max_highlighted)
    end,

    use = function(self, card, area, copier)
        local used_card = copier or card
        local targets = {}
        if G.jokers and #G.jokers.highlighted == 1 then
            targets[1] = G.jokers.highlighted[1]
        else
            for _, playing_card in ipairs(G.hand.highlighted) do
                targets[#targets + 1] = playing_card
            end
        end

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.4,
            func = function()
                play_sound("tarot1")
                used_card:juice_up(0.3, 0.5)
                return true
            end,
        }))

        for i, target in ipairs(targets) do
            local pitch = 1.15 - (i - 1) * 0.15
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    target:flip()
                    play_sound("card1", pitch)
                    target:juice_up(0.3, 0.3)
                    return true
                end,
            }))
        end

        delay(0.2)
        for _, target in ipairs(targets) do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.1,
                func = function()
                    target:set_edition("e_smsn_rambunctious", true, true)
                    return true
                end,
            }))
        end

        for i, target in ipairs(targets) do
            local pitch = 0.85 + (i - 1) * 0.15
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    target:flip()
                    play_sound("tarot2", pitch, 0.6)
                    target:juice_up(0.3, 0.3)
                    return true
                end,
            }))
        end

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            func = function()
                if G.hand then G.hand:unhighlight_all() end
                if G.jokers then G.jokers:unhighlight_all() end
                if SMSN_rambley_companion_event then
                    SMSN_rambley_companion_event("rebrand", true)
                end
                return true
            end,
        }))
    end,
}

local function smsn_card_has_glaze(playing_card)
    return playing_card and playing_card.edition and playing_card.edition.key
        and G.P_CENTERS[playing_card.edition.key]
        and G.P_CENTERS[playing_card.edition.key].pools
        and G.P_CENTERS[playing_card.edition.key].pools.Glaze
end

SMODS.Consumable {
    key = 'cloying',
    attributes = { "editions", "modify_card", "full_deck" },
    set = 'Spectral',
    atlas = 'spectrals',
    pos = { x = 1, y = 0 },
    config = { extra = {} },

    loc_vars = function(self, info_queue, card)
        return { vars = {} }
    end,

    in_pool = function(self, args)
        for _, v in ipairs(G.playing_cards or {}) do
            if smsn_card_has_glaze(v) then return true end
        end
        return false
    end,

    can_use = function(self, card)
        for _, v in ipairs(G.playing_cards or {}) do
            if smsn_card_has_glaze(v) then return true end
        end
        return false
    end,

    use = function(self, card, area, copier)
        G.E_MANAGER:add_event(Event({
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end,
        }))

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.2,
            func = function()
                for _, v in ipairs(G.playing_cards) do
                    if smsn_card_has_glaze(v) then
                        v:set_edition(
                            pseudorandom_element({ 'e_foil', 'e_holo', 'e_polychrome' }, pseudoseed('cloying')),
                            true,
                            true
                        )
                        v:juice_up(0.3, 0.3)
                    end
                end
                return true
            end,
        }))
    end,
}

SMODS.Consumable {
    key = 'snack',
    attributes = { "enhancements", "modify_card" },
    set = 'Tarot',
    pos = { x = 2, y = 0 },
    atlas = "tarots",
    config = { max_highlighted = 2, mod_conv = 'm_smsn_cookie' },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS[card.ability.mod_conv]
        return { vars = { card.ability.max_highlighted, localize { type = 'name_text', set = 'Enhanced', key = card.ability.mod_conv } } }
    end,
}

local function mystery_shroom_pool(target)
    G.smsn_shroom_eligible, G.smsn_shroom_added = {}, {}
    for _, pool_key in ipairs({ "oc", "guest" }) do
        for _, center in ipairs(G.P_CENTER_POOLS[pool_key] or {}) do
            if target:is_rarity(center.rarity) and center.key ~= target.config.center.key
                and not G.smsn_shroom_added[center.key] and center.unlocked ~= false
                and SMODS.add_to_pool(center, { source = "smsn_mystery_shroom" }) then
                G.smsn_shroom_eligible[#G.smsn_shroom_eligible + 1] = center
                G.smsn_shroom_added[center.key] = true
            end
        end
    end
    return G.smsn_shroom_eligible
end

SMODS.Consumable {
    key = "mystery_shroom",
    attributes = { "joker", "rarity" },
    set = "Tarot",
    atlas = "cuff",
    pos = { x = 2, y = 2 },
    config = { max_highlighted = 1 },

    can_use = function(self, card)
        if not (G.jokers and #G.jokers.highlighted == card.ability.max_highlighted) then return false end
        return next(mystery_shroom_pool(G.jokers.highlighted[1])) ~= nil
    end,

    use = function(self, card, area, copier)
        local used_card = copier or card
        local target = G.jokers.highlighted[1]
        local replacement = pseudorandom_element(
            mystery_shroom_pool(target),
            pseudoseed("smsn_mystery_shroom")
        )

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.4,
            func = function()
                used_card:juice_up(0.3, 0.5)
                target:flip()
                play_sound("tarot1")
                return true
            end,
        }))

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            func = function()
                target:set_ability(replacement)
                target:set_cost()
                return true
            end,
        }))

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            func = function()
                target:flip()
                target:juice_up(0.3, 0.3)
                play_sound("tarot2", 1, 0.6)
                G.jokers:unhighlight_all()
                return true
            end,
        }))
    end,
    credits = { idea = "sappy" },
}

SMODS.Consumable {
    key = 'cuff',
    attributes = { "enhancements", "modify_card" },
    set = 'Tarot',
    pos = { x = 2, y = 2 },
    atlas = 'cuff',
    pools = { rambley = true },
    config = { max_highlighted = 1, mod_conv = 'm_smsn_critter' },
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS[card.ability.mod_conv]
        return {
            vars = {
                card.ability.max_highlighted,
                localize { type = 'name_text', set = 'Enhanced', key = card.ability.mod_conv },
            },
        }
    end,
}

SMODS.Consumable {
    key = 'page_of_sweets',
    attributes = { "editions", "modify_card" },
    set = 'Tarot',
    pos = { x = 0, y = 0 },
    atlas = "tarots",

    loc_vars = function(self, info_queue, card)
        return { vars = {} }
    end,

    use = function(self, card, area, copier)
        local eligible_cards = {}
        for i = 1, #G.hand.cards do
            if not G.hand.cards[i].edition then
                eligible_cards[#eligible_cards + 1] = G.hand.cards[i]
            end
        end

        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('tarot1')
                card:juice_up(0.3, 0.5)
                return true
            end,
        }))

        for i = 1, #eligible_cards do
            local percent = 1.15 - (i - 0.999) / (#eligible_cards - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    eligible_cards[i]:flip()
                    play_sound('card1', percent)
                    eligible_cards[i]:juice_up(0.3, 0.3)
                    return true
                end,
            }))
        end

        delay(0.2)

        for i = 1, #eligible_cards do
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.1,
                func = function()
                    smsn_apply_random_glaze(eligible_cards[i])
                    return true
                end,
            }))
        end

        for i = 1, #eligible_cards do
            local percent = 0.85 + (i - 0.999) / (#eligible_cards - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    eligible_cards[i]:flip()
                    play_sound('tarot2', percent, 0.6)
                    eligible_cards[i]:juice_up(0.3, 0.3)
                    return true
                end,
            }))
        end

        delay(0.5)
    end,

    can_use = function(self, card)
        if not G.hand then return false end
        for i = 1, #G.hand.cards do
            if not G.hand.cards[i].edition then return true end
        end
        return false
    end,
}
