SMODS.Blind {
    key = "mess",
    attributes = {},
    name = "The Mess",
    dollars = 5,
    mult = 2,
    boss = { min = 1 },
    boss_colour = HEX("ffd459"),
    atlas = "blinds",
    pos = { x = 0, y = 2 },
    pools = { shitpost = true },

    in_pool = function()
        return not SMSN_shitpost_items_enabled or SMSN_shitpost_items_enabled()
    end,

    loc_vars = function()
        return { key = SMSN_silly_descriptions_enabled() and "bl_smsn_mess" or "bl_smsn_mess_informative" }
    end,

    collection_loc_vars = function()
        return { key = SMSN_silly_descriptions_enabled() and "bl_smsn_mess" or "bl_smsn_mess_informative" }
    end,
}

SMSN_HONEY_TRANSITION = 0.0

local function mess_shader_active()
    return G.STAGE == G.STAGES.RUN
        and G.STATE ~= G.STATES.GAME_OVER
        and G.GAME and G.GAME.blind
        and G.GAME.blind.config.blind.key == "bl_smsn_mess"
        and not G.GAME.blind.disabled
end

SMODS.ScreenShader {
    key = "slime",
    path = "slime.fs",

    send_vars = function(self)
        if mess_shader_active() then
            SMSN_HONEY_TRANSITION = math.min(1.0, SMSN_HONEY_TRANSITION + love.timer.getDelta() * 0.5)
        else
            SMSN_HONEY_TRANSITION = math.max(0.0, SMSN_HONEY_TRANSITION - love.timer.getDelta() * 0.5)
        end

        if G.STAGE == G.STAGES.RUN and G.STATE ~= G.STATES.GAME_OVER then
            G.PITCH_MOD = 1.0 - (SMSN_HONEY_TRANSITION * 0.4)
        elseif G.PITCH_MOD ~= 1.0 then
            SMSN_HONEY_TRANSITION = 0.0
            G.PITCH_MOD = 1.0
        end

        return {
            time = love.timer.getTime(),
            transition = SMSN_HONEY_TRANSITION * (SMSN_reduced_mess_effects_enabled() and 0.35 or 1),
        }
    end,

    should_apply = function()
        return mess_shader_active() or SMSN_HONEY_TRANSITION > 0.0
    end,
}

SMODS.Blind {
    key = "grizzly",
    attributes = { "consumable", "destroy_card", "xblindsize", "large_blind" },
    name = "The Grizzly",
    dollars = 5,
    mult = 2,
    boss = { min = 4 },
    boss_colour = HEX("c6926a"),
    atlas = "blinds",
    pos = { x = 0, y = 0 },

    set_blind = function(self)
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            blocking = false,
            delay = 0.8,
            func = function()
                if G.GAME and G.GAME.blind and not G.GAME.blind.disabled then
                    if G.consumeables and #G.consumeables.cards > 0 then
                        G.GAME.blind:wiggle()
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.1,
                            func = function()
                                for i = #G.consumeables.cards, 1, -1 do
                                    G.consumeables.cards[i]:start_dissolve()
                                end
                                G.GAME.blind.triggered = true
                                return true
                            end,
                        }))
                    else
                        G.GAME.blind:wiggle()
                        play_sound('timpani')
                        G.GAME.blind.effect.smsn_grizzly_original_chips = G.GAME.blind.chips
                        G.GAME.blind.chips = math.floor(G.GAME.blind.chips * 1.5)
                        G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
                        G.GAME.blind.triggered = true
                    end
                end
                return true
            end,
        }))
    end,

    disable = function(self)
        if G.GAME and G.GAME.blind and G.GAME.blind.effect.smsn_grizzly_original_chips then
            G.GAME.blind.chips = G.GAME.blind.effect.smsn_grizzly_original_chips
            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
            G.GAME.blind.effect.smsn_grizzly_original_chips = nil
        end
    end,
}

SMODS.Blind {
    key = "preserves",
    attributes = { "discard" },
    name = "The Preserves",
    dollars = 5,
    mult = 2,
    boss = { min = 1 },
    boss_colour = HEX("ad4826"),
    atlas = "blinds",
    pos = { x = 0, y = 1 },

    calculate = function(self, blind, context)
        if context.pre_discard and not blind.disabled then
            blind.triggered = true
        end
    end,
}

local smsn_draw_card_ref = draw_card
function draw_card(from, to, percent, dir, sort, card, delay, mute, stay_flipped, vol, discarded_only)
    if from == G.hand and to == G.discard and G.GAME and G.GAME.blind
        and G.GAME.blind.config.blind.key == "bl_smsn_preserves" and not G.GAME.blind.disabled then
        to = G.deck
        if not G.GAME.preserves_shuffle_queued then
            G.GAME.preserves_shuffle_queued = true
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.8,
                func = function()
                    G.GAME.blind:wiggle()
                    G.deck:shuffle("preserves_shuffle")
                    play_sound("paper1")
                    G.GAME.preserves_shuffle_queued = false
                    return true
                end,
            }))
        end
    end
    return smsn_draw_card_ref(from, to, percent, dir, sort, card, delay, mute, stay_flipped, vol, discarded_only)
end

local function restore_sticky_trap_hand_size()
    if (G.GAME.blind.effect.smsn_sticky_trap_lost_hand_size or 0) > 0 then
        G.hand:change_size(G.GAME.blind.effect.smsn_sticky_trap_lost_hand_size)
        G.GAME.blind.effect.smsn_sticky_trap_lost_hand_size = 0
    end
end

SMODS.Blind {
    key = "sticky_trap",
    attributes = { "discard", "hand_size" },
    name = "The Taffy",
    dollars = 5,
    mult = 2,
    boss = { min = 2 },
    boss_colour = HEX("c57a20"),
    atlas = "blinds",
    pos = { x = 0, y = 6 },
    config = { hand_size_loss = 1, minimum_hand_size = 5 },

    loc_vars = function(self)
        return { vars = { self.config.hand_size_loss, self.config.minimum_hand_size } }
    end,

    collection_loc_vars = function(self)
        return { vars = { self.config.hand_size_loss, self.config.minimum_hand_size } }
    end,

    calculate = function(self, blind, context)
        if context.pre_discard and not blind.disabled then
            if math.min(self.config.hand_size_loss, G.hand.config.card_limit - self.config.minimum_hand_size) > 0 then
                G.hand:change_size(-math.min(self.config.hand_size_loss, G.hand.config.card_limit - self.config.minimum_hand_size))
                blind.effect.smsn_sticky_trap_lost_hand_size =
                    (blind.effect.smsn_sticky_trap_lost_hand_size or 0) + math.min(self.config.hand_size_loss, G.hand.config.card_limit - self.config.minimum_hand_size)
                blind.triggered = true
                blind:wiggle()
            end
        end
    end,

    disable = restore_sticky_trap_hand_size,
    defeat = restore_sticky_trap_hand_size,
}

local function clear_ringtail_debuffs()
    for _, card in ipairs(G.playing_cards or {}) do
        card.smsn_ringtail_debuff = nil
        if SMODS.recalc_debuff then SMODS.recalc_debuff(card) end
    end
end

SMODS.Blind {
    key = "ringtail",
    attributes = { "debuff", "position" },
    name = "The Ringtail",
    dollars = 5,
    mult = 2,
    boss = { min = 1 },
    boss_colour = HEX("4b3f8c"),
    atlas = "blinds",
    pos = { x = 0, y = 4 },

    set_blind = function(self)
        G.GAME.blind.effect.smsn_ringtail_debuff_even = true
        if G.GAME.blind.children and G.GAME.blind.children.animatedSprite then
            G.GAME.blind.children.animatedSprite:set_sprite_pos({ x = 0, y = 4 })
        end
        for _, card in ipairs(G.playing_cards or {}) do
            card.smsn_ringtail_debuff = nil
        end
    end,

    recalc_debuff = function(self, card, from_blind)
        return not G.GAME.blind.disabled
            and card.area == G.play
            and card.smsn_ringtail_debuff == true
    end,

    calculate = function(self, blind, context)
        if context.before and context.full_hand and not blind.disabled then
            for position, card in ipairs(context.full_hand) do
                card.smsn_ringtail_debuff = (position % 2 == (blind.effect.smsn_ringtail_debuff_even ~= false and 0 or 1))
                SMODS.recalc_debuff(card)
                if card.smsn_ringtail_debuff then blind.triggered = true end
            end
        elseif context.after and context.full_hand and not blind.disabled then
            blind.effect.smsn_ringtail_debuff_even = not (blind.effect.smsn_ringtail_debuff_even ~= false)
            if blind.children and blind.children.animatedSprite then
                blind.children.animatedSprite:set_sprite_pos({
                    x = 0,
                    y = blind.effect.smsn_ringtail_debuff_even and 4 or 3,
                })
            end
            for _, card in ipairs(context.full_hand) do
                card.smsn_ringtail_debuff = nil
                SMODS.recalc_debuff(card)
            end
        end
    end,

    disable = clear_ringtail_debuffs,
    defeat = clear_ringtail_debuffs,
}

local function clear_unfathomable_cards()
    if not (SMODS.Stickers and SMODS.Stickers.smsn_unfathomable) then return end
    for _, card in ipairs(G.playing_cards or {}) do
        if card.ability and card.ability.smsn_unfathomable then
            SMODS.Stickers.smsn_unfathomable:apply(card, false)
            card:juice_up(0.2, 0.2)
        end
    end
end

local function make_random_hand_card_unfathomable(blind)
    if not (SMODS.Stickers and SMODS.Stickers.smsn_unfathomable) then return false end

    G.smsn_unfathomable_candidates = {}
    for _, card in ipairs(G.hand and G.hand.cards or {}) do
        if card.ability and not card.ability.smsn_unfathomable and
            not (SMODS.has_no_rank(card) and SMODS.has_no_suit(card)) then
            G.smsn_unfathomable_candidates[#G.smsn_unfathomable_candidates + 1] = card
        end
    end
    if #G.smsn_unfathomable_candidates == 0 then return false end

    blind.effect.smsn_unfathomable_cards = (blind.effect.smsn_unfathomable_cards or 0) + 1
    G.smsn_unfathomable_target = pseudorandom_element(
        G.smsn_unfathomable_candidates,
        pseudoseed("smsn_unfathomable_" .. blind.effect.smsn_unfathomable_cards)
    )
    SMODS.Stickers.smsn_unfathomable:apply(G.smsn_unfathomable_target, true)
    G.smsn_unfathomable_target:juice_up(0.5, 0.5)
    blind.triggered = true
    blind:wiggle()
    play_sound("tarot1", 1, 0.65)
    return true
end

SMODS.Blind {
    key = "unfathomable",
    attributes = { "rank", "suit", "modify_card", "discard" },
    name = "The Unfathomable",
    dollars = 5,
    mult = 2,
    boss = { min = 2 },
    boss_colour = HEX("181427"),
    atlas = "blinds",
    pos = { x = 0, y = 5 },

    set_blind = function(self)
        clear_unfathomable_cards()
        G.GAME.blind.effect.smsn_unfathomable_pending = 1
        G.GAME.blind.effect.smsn_unfathomable_cards = 0
        G.GAME.blind.chip_text = localize("k_smsn_one_bajillion")
    end,

    calculate = function(self, blind, context)
        if context.pre_discard and not context.hook and not blind.disabled then
            blind.effect.smsn_unfathomable_pending = (blind.effect.smsn_unfathomable_pending or 0) + 1
        end
    end,

    drawn_to_hand = function(self)
        if G.GAME.blind.disabled then return end
        while (G.GAME.blind.effect.smsn_unfathomable_pending or 0) > 0 do
            make_random_hand_card_unfathomable(G.GAME.blind)
            G.GAME.blind.effect.smsn_unfathomable_pending = G.GAME.blind.effect.smsn_unfathomable_pending - 1
        end
    end,

    disable = clear_unfathomable_cards,
    defeat = clear_unfathomable_cards,
}

SMODS.Blind {
    key = "ochre_hive",
    attributes = { "blindsize", "discard", "scaling", "large_blind" },
    name = "Ochre Hive",
    dollars = 8,
    mult = 2,
    boss = { min = 2, showdown = true },
    boss_colour = HEX("d89219"),
    atlas = "blinds",
    pos = { x = 0, y = 7 },
    config = { increase = 0.1 },

    loc_vars = function(self)
        return { vars = { self.config.increase * 100 } }
    end,

    collection_loc_vars = function(self)
        return { vars = { self.config.increase * 100 } }
    end,

    calculate = function(self, blind, context)
        if context.discard and context.other_card and not blind.disabled then
            blind.effect.smsn_ochre_original_chips = blind.effect.smsn_ochre_original_chips or blind.chips
            blind.effect.smsn_ochre_discarded = (blind.effect.smsn_ochre_discarded or 0) + 1
            blind.chips = math.floor(blind.effect.smsn_ochre_original_chips *
                (1 + self.config.increase * blind.effect.smsn_ochre_discarded))
            blind.chip_text = number_format(blind.chips)
            blind.triggered = true
            blind:wiggle()
        end
    end,

    disable = function(self)
        if G.GAME.blind.effect.smsn_ochre_original_chips then
            G.GAME.blind.chips = G.GAME.blind.effect.smsn_ochre_original_chips
            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
        end
    end,
}

SMODS.Blind {
    key = "ivory_inquisition",
    attributes = { "blindsize", "hands", "scaling", "large_blind" },
    name = "Ivory Inquisition",
    dollars = 8,
    mult = 2,
    boss = { min = 2, showdown = true },
    boss_colour = HEX("eee2bf"),
    atlas = "blinds",
    pos = { x = 0, y = 8 },
    config = { penalty = 0.25 },

    loc_vars = function(self)
        return { vars = { self.config.penalty * 100 } }
    end,

    collection_loc_vars = function(self)
        return { vars = { self.config.penalty * 100 } }
    end,

    set_blind = function(self)
        if SMSN_reset_inquisition_session then SMSN_reset_inquisition_session() end
        G.GAME.blind.effect.smsn_inquisition_original_chips = G.GAME.blind.chips
        G.GAME.blind.effect.smsn_inquisition_penalties = 0
    end,

    disable = function(self)
        if SMSN_close_inquisition then SMSN_close_inquisition(false) end
        if G.GAME.blind.effect.smsn_inquisition_original_chips then
            G.GAME.blind.chips = G.GAME.blind.effect.smsn_inquisition_original_chips
            G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
        end
    end,

    defeat = function(self)
        if SMSN_close_inquisition then SMSN_close_inquisition(false) end
    end,
}
