SMODS.ConsumableType {
    key = "RambleberryShop",
    primary_colour = HEX("435AA8"),
    secondary_colour = HEX("D7A93B"),
    shop_rate = 0,
    no_collection = true,
    cards = { c_smsn_rambleberry = true },
}

SMODS.ConsumableType {
    key = "berry",
    primary_colour = HEX("A5477B"),
    secondary_colour = HEX("CF70A5"),
    shop_rate = 0,
    can_stack = false,
    can_divide = false,
    select_card = "smsn_tray",
    collection_rows = { 5, 5, 5 },
}

SMODS.UndiscoveredSprite {
    key = "berry",
    atlas = "berries",
    pos = { x = 3, y = 11 },
    no_overlay = true,
}

SMODS.Attribute { key = "smsn_berry_permanent" }
SMODS.Attribute { key = "smsn_berry_scoring" }
SMODS.Attribute { key = "smsn_berry_fermenting" }
SMODS.Attribute { key = "smsn_berry_utility" }
SMODS.Attribute { key = "smsn_berry_situational" }
SMODS.Attribute { key = "smsn_berry_scoring_oriented" }
SMODS.Attribute { key = "smsn_berry_pre" }
SMODS.Attribute { key = "smsn_berry_post" }

local SMSN_BERRY_ROLE_WEIGHTS = {
    permanent = 10,
    scoring = 15,
    fermenting = 12,
    utility = 6,
    situational = 3,
}

local SMSN_BERRY_ROLE_ATTRIBUTES = {
    smsn_berry_permanent = "permanent",
    smsn_berry_scoring = "scoring",
    smsn_berry_fermenting = "fermenting",
    smsn_berry_utility = "utility",
    smsn_berry_situational = "situational",
}

local function smsn_register_berry(definition)
    local role
    for _, attribute in ipairs(definition.attributes) do
        role = SMSN_BERRY_ROLE_ATTRIBUTES[attribute] or role
    end
    assert(role, "Missing Berry role attribute for " .. definition.key)
    definition.weight = definition.weight or SMSN_BERRY_ROLE_WEIGHTS[role]

    if role == "fermenting" then
        local berry_loc_vars = definition.loc_vars
        definition.loc_vars = function(self, info_queue, card)
            info_queue[#info_queue + 1] = { set = "Other", key = "smsn_fermentation" }
            if berry_loc_vars then
                return berry_loc_vars(self, info_queue, card)
            end
        end
    end

    local original_in_pool = definition.in_pool
    definition.in_pool = function(self, args)
        if G.GAME and G.GAME.modifiers and G.GAME.modifiers.smsn_blend_or_bust_pool
            and not (SMODS.has_attribute(self, "smsn_berry_pre")
                or SMODS.has_attribute(self, "smsn_berry_post")) then
            return false
        end
        local eligible, pool_opts = true, nil
        if original_in_pool then
            eligible, pool_opts = original_in_pool(self, args)
        end
        pool_opts = pool_opts or {}
        pool_opts.allow_duplicates = true
        return eligible, pool_opts
    end

    return SMODS.Consumable(definition)
end

function SMSN_poll_berry(key_append, opts)
    opts = opts or {}
    return SMODS.poll_object {
        type = "berry",
        seed = "smsn_berry",
        append = key_append or "random",
        guaranteed = true,
        filter = function(pool)
            local filtered = {}
            for _, candidate in ipairs(pool) do
                local center = G.P_CENTERS[candidate.key]
                local valid = not opts.scoring_only
                    or SMODS.has_attribute(center, "smsn_berry_scoring_oriented")
                if valid and opts.role then
                    valid = SMODS.has_attribute(center, "smsn_berry_" .. opts.role)
                end
                if valid and opts.exclude_role then
                    valid = not SMODS.has_attribute(center, "smsn_berry_" .. opts.exclude_role)
                end
                if valid and opts.excluded_keys then
                    valid = not opts.excluded_keys[candidate.key]
                end
                if valid then
                    filtered[#filtered + 1] = candidate
                end
            end
            return filtered
        end,
    }
end

function SMSN_has_berry_space()
    return G.smsn_tray
        and #G.smsn_tray.cards + (G.GAME.smsn_berry_buffer or 0) < G.smsn_tray.config.card_limit
end

function SMSN_create_random_berry(key_append, edition, reserved_space)
    if not reserved_space and not SMSN_has_berry_space() then return nil end

    local berry_key = SMSN_poll_berry(key_append)
    if not berry_key then return nil end

    return SMODS.add_card {
        set = "berry",
        key = berry_key,
        area = G.smsn_tray,
        key_append = key_append,
        edition = edition,
        no_edition = edition == nil,
    }
end

function SMSN_create_rambleberries(amount, key_append)
    local available = G.smsn_tray.config.card_limit
        - #G.smsn_tray.cards
        - (G.GAME.smsn_berry_buffer or 0)
    local created = math.min(amount, math.max(0, available))

    for i = 1, created do
        SMODS.add_card {
            key = "c_smsn_rambleberry",
            area = G.smsn_tray,
            key_append = key_append .. "_" .. i,
            no_edition = true,
        }
    end

    return created
end

SMSN_BERRY_AGING_FIELDS = {
    c_smsn_cranberries = { berry_mult = "add" },
    c_smsn_blueberries = { berry_chips = "add" },
    c_smsn_boysenberry = { berry_chips = "add", berry_mult = "add" },
    c_smsn_booberry = { berry_chips = "add" },
    c_smsn_frankenberry = { mult_per_card = "add" },
    c_smsn_rambleberry = { berry_xscore = "x" },
    c_smsn_raspberry = { berry_xmult = "x" },
    c_smsn_strawberry = { berry_mult = "add", berry_xmult = "x" },
    c_smsn_huckleberry = { berry_xchips = "x" },
    c_smsn_haskaps = { berry_chips = "add", berry_xchips = "x" },
    c_smsn_concord = { berry_xchips = "x", berry_xmult = "x" },
    c_smsn_donut = { multiply = "add" },
    c_smsn_baneberry = { xmult = "x" },
    c_smsn_seabuckthorn = { chips = "add" },
    c_smsn_gojiberry = { mult = "add" },
    c_smsn_mulberry = { chips = "add", mult = "add" },
    c_smsn_lingonberry = { chips = "add", mult = "add" },

    c_smsn_wineberry = { base_xmult = "x" },
    c_smsn_bilberry = { base_chips = "add" },
    c_smsn_maquiberry = { base_mult = "add" },
    c_smsn_aroniaberry = { base_chips = "add", base_mult = "add" },
    c_smsn_crowberry = { base_xchips = "x" },
    c_smsn_jostaberry = { base_chips = "add", base_mult = "add" },
    c_smsn_elderberry = { base_dollars = "add" },
}

function SMSN_can_age_berry(card)
    local center = card and card.config and card.config.center
    return center and SMSN_BERRY_AGING_FIELDS[center.key] ~= nil
end

function SMSN_get_berry_age(card)
    local age = card and card.ability and card.ability.smsn_aging_bonus or 0
    return math.max(0, math.min(1, age))
end

function SMSN_get_berry_value(card, field)
    return card.ability.extra[field] * (card.edition and card.edition.berry_double or 1)
end

function SMSN_get_aged_berry_value(card, field)
    local extra = card and card.ability and card.ability.extra
    local value = extra and extra[field] or 0
    local center = card and card.config and card.config.center
    local field_type = center and SMSN_BERRY_AGING_FIELDS[center.key] and
        SMSN_BERRY_AGING_FIELDS[center.key][field]
    local age = SMSN_get_berry_age(card)

    if field_type and age > 0 then
        if field_type == "x" then
            value = 1 + (value - 1) * (1 + age)
        else
            value = value * (1 + age)
        end
    end

    local multiplier = card.edition and card.edition.berry_double or 1
    -- Rambleberry grants an additive permanent XScore bonus.
    if field == "berry_xscore" then
        return 1 + (value - 1) * multiplier
    end
    return value * multiplier
end

local function smsn_arm_next_hand_berry(card)
    card.ability.extra.activity = "active!"
    card.ability.extra.in_use = true
    juice_card_until(card, function(c)
        return c.ability.extra.in_use and not c.REMOVED and not G.RESET_JIGGLES
    end, true)
end

local function smsn_announce_berry_activation(card)
    SMODS.calculate_context({ berry_activate = card })
end

local function smsn_activate_and_destroy_berry(card)
    smsn_announce_berry_activation(card)
    SMODS.destroy_cards(card)
end

SMODS.smsn_copy_card_ref = SMODS.smsn_copy_card_ref or SMODS.copy_card
function SMODS.copy_card(card, args)
    local copied_card = SMODS.smsn_copy_card_ref(card, args)
    if copied_card and copied_card.ability then
        copied_card.ability.smsn_aging_bonus = nil
    end
    if copied_card and copied_card.ability and copied_card.ability.extra and
        copied_card.ability.extra.max_fermentation then
        copied_card.ability.extra.fermented = 0
        copied_card.ability.extra.activity = "inactive"
        copied_card.ability.extra.in_use = false
    end
    return copied_card
end

smsn_register_berry {
    key = "cherry",
    attributes = { "smsn_berry_utility", "generation", "consumable" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 2,
        y = 1,
    },
    config = {
        extra = {
            berries = 1,
        },
    },
    
    loc_vars = function(self, info_queue, card)
        local cherry_c = G.GAME.last_used_berry and G.P_CENTERS[G.GAME.last_used_berry] or nil
        local last_used_berry = cherry_c and localize {
            type = "name_text",
            key = cherry_c.key,
            set = cherry_c.set,
        } or localize("k_none")
        
        return {
            vars = { last_used_berry, SMSN_get_berry_value(card, "berries") },
        }
    end,
    
    use = function(self, card, area, copier)
        if not G.GAME.last_used_berry then return end

        for i = 1, SMSN_get_berry_value(card, "berries") do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    if SMSN_has_berry_space() then
                        play_sound("timpani")
                        SMODS.add_card({
                            key = G.GAME.last_used_berry,
                        })
                        card:juice_up(0.3, 0.5)
                    end
                    return true
                end,
            }))
        end
        delay(0.6)
    end,
    
    can_use = function(self, card)
        if not G.GAME.last_used_berry then return false end
        return SMSN_has_berry_space() or card.area == G.smsn_tray
    end,
}

smsn_register_berry {
    key = "cranberries",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "mult" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 0,
        y = 0,
     },

    config = {
        extra = {
            berry_mult = 20,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "berry_mult"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                mult = SMSN_get_aged_berry_value(card, "berry_mult"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "blueberries",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 2,
        y = 0,
     },

    config = {
        extra = {
            berry_chips = 150,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "berry_chips"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                chips = SMSN_get_aged_berry_value(card, "berry_chips"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "boysenberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 3,
        y = 0,
     },

    config = {
        extra = {
            berry_chips = 75,
            berry_mult = 10,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "berry_chips"),
                SMSN_get_aged_berry_value(card, "berry_mult"),
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                chips = SMSN_get_aged_berry_value(card, "berry_chips"),
                mult = SMSN_get_aged_berry_value(card, "berry_mult"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "grapes",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_post", "mod_chance" },
    set = "berry", 
    atlas = "berries",
    pos = {
        x = 0,
        y = 6,
    },
    config = {
        extra = {
            luck = 1,
            activity = "inactive",
            in_use = 0, 
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "luck"), 3 - (card.ability.smsn_grapes_uses or 0), card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.mod_probability and card.ability.extra.in_use > 0 then
            return {
                numerator = context.numerator + (SMSN_get_berry_value(card, "luck") * card.ability.extra.in_use)
            }
        end

        if context.after and card.ability.extra.in_use > 0 then
            card.ability.extra.in_use = 0
            card.ability.extra.activity = "inactive"

            if (card.ability.smsn_grapes_uses or 0) >= 3 then
                smsn_activate_and_destroy_berry(card)
            end
            SMSN_finish_post_scoring_berry(card)
        end
    end,

    can_use = function(self, card) return (card.ability.smsn_grapes_uses or 0) < 3 end,

    use = function(self, card, area)
        card.ability.extra.activity = "active!"
        card.ability.extra.in_use = card.ability.extra.in_use + 1
        card.ability.smsn_grapes_uses = (card.ability.smsn_grapes_uses or 0) + 1
        card.children.center:set_sprite_pos({ x = card.ability.smsn_grapes_uses, y = 6 })
        
        if card.ability.extra.in_use == 1 then
            juice_card_until(card, function(c) return c.ability.extra.in_use > 0 and not c.REMOVED and not G.RESET_JIGGLES end, true)
        end
    end,

    set_ability = function(self, card, initial, delay_sprites)
        card.ability.smsn_grapes_uses = card.ability.smsn_grapes_uses or 0
        if card.children.center then
            card.children.center:set_sprite_pos({ x = card.ability.smsn_grapes_uses, y = 6 })
        end
    end
}

smsn_register_berry {
    key = "yew",
    attributes = { "smsn_berry_situational", "smsn_berry_post", "hand_type" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 1,
        y = 2,
    },
    config = {
        extra = {
            activity = "inactive",
            in_use = false,
            top_hand = 'High Card' 
        },
    },

    loc_vars = function(self, info_queue, card)
        if G.GAME and G.GAME.hands then
            card.ability.extra.top_hand = 'High Card'
            for k, v in pairs(G.GAME.hands) do
                if v.played > G.GAME.hands[card.ability.extra.top_hand].played then
                    card.ability.extra.top_hand = k
                end
            end
        end

        return {
            vars = { card.ability.extra.activity, localize(card.ability.extra.top_hand, 'poker_hands') },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.evaluate_poker_hand and card.ability.extra.in_use then
            return {
                replace_scoring_name = card.ability.extra.top_hand,
                replace_display_name = localize(card.ability.extra.top_hand, 'poker_hands'),
                replace_poker_hands = { 
                    [card.ability.extra.top_hand] = { context.full_hand } 
                }
            }
        end

        if context.after and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            SMSN_finish_post_scoring_berry(card)
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area)
        if G.GAME and G.GAME.hands then
            card.ability.extra.top_hand = 'High Card'
            for k, v in pairs(G.GAME.hands) do
                if v.played > G.GAME.hands[card.ability.extra.top_hand].played then
                    card.ability.extra.top_hand = k
                end
            end
        end
        
        card.ability.extra.activity = "active!"
        card.ability.extra.in_use = true
        juice_card_until(card, function(c) return c.ability.extra.in_use and not c.REMOVED end, true)
    end,
}

local function smsn_distribute_unscored_pool(context, total, ability_field)
    local scoring_cards = {}
    for _, scoring_card in ipairs(context.scoring_hand or {}) do
        scoring_cards[scoring_card] = true
    end

    local targets = {}
    for _, played_card in ipairs(context.full_hand or {}) do
        if not scoring_cards[played_card] then
            targets[#targets + 1] = played_card
        end
    end

    if #targets == 0 then return 0 end

    total = math.max(0, math.floor(total or 0))
    local share = math.floor(total / #targets)
    local remainder = total - share * #targets
    for index, target in ipairs(targets) do
        local amount = share + (index <= remainder and 1 or 0)
        target.ability[ability_field] = (target.ability[ability_field] or 0) + amount
        target:juice_up(0.15, 0.15)
    end

    return #targets
end

smsn_register_berry {
    key = "booberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "perma_bonus", "modify_card" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 1,
        y = 4,
     },
     soul_pos = {
        x = 2,
        y = 4,
     },

    config = {
        extra = {
            berry_chips = 60,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "berry_chips"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_announce_berry_activation(card)
            local target_count = smsn_distribute_unscored_pool(
                context,
                SMSN_get_aged_berry_value(card, "berry_chips"),
                "perma_bonus"
            )
            SMODS.destroy_cards(card)
            if target_count > 0 then
                return { message = localize("k_upgrade_ex"), colour = G.C.CHIPS }
            end
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    set_ability = function(self, card, initial, delay_sprites)
       if initial and not card.edition then
            card:set_edition({ negative = true }, true, true)
        end
    end,
    credits = {
        code = "ghost"
    }
}

smsn_register_berry {
    key = "frankenberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "mult", "perma_bonus", "modify_card" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 3,
        y = 3,
     },
     soul_pos = {
        x = 0,
        y = 4,
     },

    config = {
        extra = {
            mult_per_card = 8,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "mult_per_card"),
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_announce_berry_activation(card)
            local target_count = smsn_distribute_unscored_pool(
                context,
                SMSN_get_aged_berry_value(card, "mult_per_card"),
                "perma_mult"
            )
            SMODS.destroy_cards(card)
            if target_count > 0 then
                return { message = localize("k_upgrade_ex"), colour = G.C.MULT }
            end
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    set_ability = function(self, card, initial, delay_sprites)
       if initial and not card.edition then
            card:set_edition({ negative = true }, true, true)
        end
    end,
    credits = {
        code = "ghost"
    }
}

smsn_register_berry {
    key = "cuberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_post", "retrigger" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 0,
        y = 3,
    },
    config = {
        extra = {
            retriggers = 3,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "retriggers"), card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play and card.ability.extra.in_use then
            for i = 1, math.min(SMSN_get_berry_value(card, "retriggers"), #context.scoring_hand) do
                if context.scoring_hand[i] == context.other_card then
                    return {
                        message = localize('k_again_ex'),
                        repetitions = 1,
                        card = card
                    }
                end
            end
        end

        if context.after and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            SMSN_finish_post_scoring_berry(card)
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "rambleberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xscore", "perma_bonus", "modify_card" },
    set = "berry",
    weight = 0.5,

    atlas = "berries",
    pos = {
        x = 0,
        y = 2,
     },

    config = {
        extra = {
            berry_xscore = 1.15,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "berry_xscore") - 1,
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    in_pool = function(self, args)
        return G and G.GAME and G.GAME.used_vouchers
            and G.GAME.used_vouchers.v_smsn_park_ticket or false
    end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            local target = context.scoring_hand and context.scoring_hand[1]
            smsn_activate_and_destroy_berry(card)

            if not target then return end
            target.ability.smsn_perma_rambley_xscore = (target.ability.smsn_perma_rambley_xscore or 0) +
                SMSN_get_aged_berry_value(card, "berry_xscore") - 1
            target:juice_up(0.3, 0.3)
            return {
                message = localize("k_upgrade_ex"),
                message_card = target,
                colour = G.C.DARK_EDITION,
            }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "raspberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xmult" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 1,
        y = 0,
     },

    config = {
        extra = {
            berry_xmult = 2,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "berry_xmult"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                Xmult_mod = SMSN_get_aged_berry_value(card, "berry_xmult"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "strawberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "mult", "xmult" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 3,
        y = 1,
     },

    config = {
        extra = {
            berry_mult = 10,
            berry_xmult = 1.5,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "berry_mult"),
                SMSN_get_aged_berry_value(card, "berry_xmult"),
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_announce_berry_activation(card)
            G.GAME.strawberries_used = (G.GAME.strawberries_used or 0) + 1
            SMODS.destroy_cards(card)
            return {
                mult = SMSN_get_aged_berry_value(card, "berry_mult"),
                Xmult_mod = SMSN_get_aged_berry_value(card, "berry_xmult"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "huckleberry",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xchips" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 1,
        y = 3,
     },

    config = {
        extra = {
            berry_xchips = 1.5,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "berry_xchips"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                xchips = SMSN_get_aged_berry_value(card, "berry_xchips"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "haskaps",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "xchips" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 2,
        y = 2,
     },

    config = {
        extra = {
            berry_xchips = 1.25,
            berry_chips = 75,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "berry_chips"),
                SMSN_get_aged_berry_value(card, "berry_xchips"),
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                chips = SMSN_get_aged_berry_value(card, "berry_chips"),
                xchips = SMSN_get_aged_berry_value(card, "berry_xchips"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "concord",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xchips", "xmult" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 3,
        y = 2,
     },

    config = {
        extra = {
            berry_xchips = 1.25,
            berry_xmult = 1.25,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "berry_xchips"),
                SMSN_get_aged_berry_value(card, "berry_xmult"),
                card.ability.extra.activity,
            },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                xchips = SMSN_get_aged_berry_value(card, "berry_xchips"),
                xmult = SMSN_get_aged_berry_value(card, "berry_xmult"),
             }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "cloudberry",
    attributes = { "smsn_berry_situational", "economy" },
    set = "berry",

    atlas = "berries",
    pos = {
        x = 0,
        y = 1,
     },

    config = {
        extra = {
            berry_money = 5,
            activity = "inactive",
            in_use = false,
         },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "berry_money"), card.ability.extra.activity },
         }
    end,

    keep_on_use = function(self, card) return true end,

    calc_dollar_bonus = function(self, card)
        if card.ability.extra.in_use then
            SMSN_begin_tray_sequence('cloudberry_payout', 0.7)
            card.smsn_cloudberry_payout_pending = true
            smsn_activate_and_destroy_berry(card)
            return SMSN_get_berry_value(card, "berry_money")
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "blackberry",
    attributes = { "smsn_berry_utility" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 1,
        y = 1,
    },
    config = {
        extra = {
            draw_cards = 3,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "draw_cards"), card.ability.extra.activity },
        }
    end,

    can_use = function(self, card) 
        return G.STATE == G.STATES.SELECTING_HAND 
    end,

    use = function(self, card, area)
        SMODS.calculate_context({
            berry_activate = card,
        })
        local hand_space = math.min(#G.deck.cards, SMSN_get_berry_value(card, "draw_cards"))
        for i = 1, hand_space do 
            draw_card(G.deck, G.hand, i * 100 / hand_space, "up", true) 
        end
    end,
}

smsn_register_berry {
    key = "crepes",
    attributes = { "smsn_berry_utility", "economy", "shop", "reroll" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 1,
        y = 5,
    },
    config = {
        extra = {
            free = 1,
            activity = "inactive",
            in_use = 0,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "free"), card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) 
        if G.shop then return false end
        return true 
    end,

    can_use = function(self, card) return true end,

    use = function(self, card, area)
        card.ability.extra.in_use = card.ability.extra.in_use + 1

        if G.shop then
            SMODS.calculate_context({ berry_activate = card })
            G.E_MANAGER:add_event(Event({
                func = function()
                    G.GAME.current_round.free_rerolls = G.GAME.current_round.free_rerolls + (SMSN_get_berry_value(card, "free") * card.ability.extra.in_use)
                    calculate_reroll_cost(true)
                    return true
                end
            }))
            return
        end

        card.ability.extra.activity = "active!"
        if card.ability.extra.in_use == 1 then
            juice_card_until(card, function(c) return c.ability.extra.in_use > 0 and not c.REMOVED end, true)
        end
    end,
}

local uidef_shop_ref = G.UIDEF.shop
G.UIDEF.shop = function()
    local shop_ui = uidef_shop_ref()
    
    if G.smsn_tray then
        for i = #G.smsn_tray.cards, 1, -1 do
            local berry = G.smsn_tray.cards[i]
            if berry.config.center.key == 'c_smsn_crepes' and berry.ability.extra.in_use > 0 then
                G.GAME.current_round.free_rerolls = G.GAME.current_round.free_rerolls
                    + SMSN_get_berry_value(berry, "free") * berry.ability.extra.in_use
                SMODS.calculate_context({ berry_activate = berry })
                berry:start_dissolve()
            end
        end
    end
    
    calculate_reroll_cost(true)
    
    return shop_ui
end

smsn_register_berry {
    key = "picnicbasket",
    attributes = { "smsn_berry_utility", "generation", "joker", "food" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 2, 
        y = 5,
    },
    config = {
        extra = {
            jokers = 1,
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "jokers") },
        }
    end,
    
    can_use = function(self, card)
        return G.jokers and #G.jokers.cards < G.jokers.config.card_limit
    end,
    
    use = function(self, card, area, copier)
        SMODS.calculate_context({ berry_activate = card })
        
        for i = 1, math.min(SMSN_get_berry_value(card, "jokers"), G.jokers.config.card_limit - #G.jokers.cards) do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    if G.jokers.config.card_limit > #G.jokers.cards then
                        play_sound("timpani")
                        local new_joker = create_card('Food', G.jokers, nil, nil, nil, nil, nil, 'picnicbasket')
                        new_joker:add_to_deck()
                        G.jokers:emplace(new_joker)
                        card:juice_up(0.3, 0.5)
                    end
                    return true
                end,
            }))
        end
        delay(0.6)
    end,
}

smsn_register_berry {
    key = "fruitsalad",
    attributes = { "smsn_berry_utility", "generation", "consumable" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 3,
        y = 5,
     },
    config = {
        extra = {
            berries = 2,
         },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "berries") },
         }
    end,
    use = function(self, card, area, copier)
        SMODS.calculate_context({
            berry_activate = card,
        })
        for i = 1, SMSN_get_berry_value(card, "berries") do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    if SMSN_has_berry_space() then
                        play_sound("timpani")
                        SMODS.add_card({
                            set = "berry",
                         })
                        card:juice_up(0.3, 0.5)
                    end
                    return true
                end,
            }))
        end
        delay(0.6)
    end,
    can_use = function(self, card)
        return SMSN_has_berry_space() or card.area == G.smsn_tray
    end,
}

smsn_register_berry {
    key = "donut",
    attributes = { "smsn_berry_scoring", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 3,
        y = 4,
    },
    config = {
        extra = {
            multiply = 3,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_aged_berry_value(card, "multiply"), card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)
            return {
                chips = G.GAME.hands[context.scoring_name].l_chips *
                    SMSN_get_aged_berry_value(card, "multiply"),
                mult = G.GAME.hands[context.scoring_name].l_mult *
                    SMSN_get_aged_berry_value(card, "multiply"),
            }
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "riceball",
    attributes = { "smsn_berry_utility", "smsn_berry_pre", "generation", "consumable", "planet" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 0,
        y = 5,
    },
    config = {
        extra = {
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.initial_scoring_step and card.ability.extra.in_use then
            smsn_activate_and_destroy_berry(card)

            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1

                local planet_key
                for _, v in pairs(G.P_CENTER_POOLS.Planet) do
                    if v.config.hand_type == context.scoring_name then
                        planet_key = v.key
                        break
                    end
                end

                G.E_MANAGER:add_event(Event({
                    func = function()
                        local planet = create_card('Planet', G.consumeables, nil, nil, nil, nil, planet_key, 'riceball')
                        planet:add_to_deck()
                        G.consumeables:emplace(planet)
                        G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                        return true
                    end
                }))

                return {
                    message = localize('k_plus_planet'),
                    colour = G.C.SECONDARY_SET.Planet
                }
            end
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "miraclefruit",
    attributes = { "smsn_berry_situational", "smsn_berry_post", "debuff" },
    set = "berry",
    atlas = "berries",
    pos = {
        x = 0, 
        y = 7,
    },
    config = {
        extra = {
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,

    calculate = function(self, card, context)
        if context.modify_scoring_hand and card.ability.extra.in_use then
            return {
                add_to_hand = true,
            }
        end

        if context.before and card.ability.extra.in_use then
            smsn_announce_berry_activation(card)

            for _, played_card in ipairs(context.full_hand) do
                local was_debuffed = played_card.debuff
                if not played_card.smsn_forbiddenfruit_suppressed then
                    SMODS.debuff_card(played_card, "prevent_debuff", "smsn_miraclefruit", true)
                end
                if was_debuffed then
                    played_card:juice_up(0.3, 0.3)
                end
            end

            return {
                message = localize("k_active_ex"),
                colour = G.C.FILTER,
            }
        end

        if context.after and card.ability.extra.in_use then
            for _, played_card in ipairs(context.full_hand) do
                if not played_card.REMOVED then
                    SMODS.debuff_card(played_card, false, "smsn_miraclefruit", true)
                end
            end
            SMODS.destroy_cards(card)
            SMSN_finish_post_scoring_berry(card)
        end
    end,

    can_use = function(self, card) return not card.ability.extra.in_use end,

    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,
}

smsn_register_berry {
    key = "oberry",
    attributes = { "smsn_berry_utility", "smsn_berry_scoring_oriented", "smsn_berry_post", "generation", "economy", "consumable", "joker", "tag", "playing_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 0, y = 12 },
    config = { extra = { activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.activity } }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if not (context.after and card.ability.extra.in_use) then return end

        local suits = {}
        local suit_count = 0
        for _, scoring_card in ipairs(context.scoring_hand or {}) do
            if SMODS.has_enhancement(scoring_card, "m_wild") then
                suit_count = suit_count + 1
            elseif not SMODS.has_no_suit(scoring_card) and scoring_card.base and
                scoring_card.base.suit and not suits[scoring_card.base.suit] then
                suits[scoring_card.base.suit] = true
                suit_count = suit_count + 1
            end
        end

        card.ability.extra.in_use = false
        card.ability.extra.activity = "inactive"
        smsn_announce_berry_activation(card)

        local tier = math.min(suit_count, 5)
        local seed = "smsn_oberry_" .. tostring(card.sort_id or 0) .. "_" ..
            tostring(G.GAME.round_resets.ante) .. "_" ..
            tostring(G.GAME.current_round.hands_played or 0)
        local consumable_room = G.consumeables and
            #G.consumeables.cards + (G.GAME.consumeable_buffer or 0) < G.consumeables.config.card_limit
        local joker_room = G.jokers and
            #G.jokers.cards + (G.GAME.joker_buffer or 0) < G.jokers.config.card_limit
        local berry_room = SMSN_has_berry_space() or card.area == G.smsn_tray
        local rewards = {}

        if tier == 1 then
            rewards[#rewards + 1] = { kind = "money", amount = 3 }
            if berry_room then
                local berry_key = SMSN_poll_berry(seed .. "_berry")
                if berry_key then
                    rewards[#rewards + 1] = { kind = "berry", key = berry_key, suffix = "berry" }
                end
            end
            rewards[#rewards + 1] = { kind = "ace", suffix = "ace" }
            if consumable_room then
                rewards[#rewards + 1] = { kind = "consumable", set = "Tarot", suffix = "tarot" }
            end
        elseif tier == 2 then
            rewards[#rewards + 1] = { kind = "money", amount = 5 }
            if consumable_room then
                rewards[#rewards + 1] = { kind = "consumable", set = "Tarot", suffix = "tarot" }
                rewards[#rewards + 1] = { kind = "consumable", set = "Planet", suffix = "planet" }
            end
            if berry_room then
                local berry_key = SMSN_poll_berry(seed .. "_permanent", { role = "permanent" })
                if berry_key then
                    rewards[#rewards + 1] = { kind = "berry", key = berry_key, suffix = "permanent" }
                end
            end
            rewards[#rewards + 1] = { kind = "ace", enhanced = true, suffix = "enhanced_ace" }
        elseif tier == 3 then
            rewards[#rewards + 1] = { kind = "money", amount = 7 }
            if consumable_room then
                rewards[#rewards + 1] = { kind = "consumable", set = "Recipe", suffix = "recipe" }

                local hand = G.GAME.current_round and G.GAME.current_round.most_played_poker_hand
                local planet_candidates = {}
                for _, center in ipairs(G.P_CENTER_POOLS.Planet or {}) do
                    if center.config and center.config.hand_type == hand and
                        not (G.GAME.banned_keys and G.GAME.banned_keys[center.key]) then
                        planet_candidates[#planet_candidates + 1] = center.key
                    end
                end
                local planet_key = pseudorandom_element(planet_candidates, pseudoseed(seed .. "_most_played"))
                if planet_key then
                    rewards[#rewards + 1] = {
                        kind = "consumable", set = "Planet", key = planet_key, suffix = "most_played",
                    }
                end
                rewards[#rewards + 1] = { kind = "consumable", set = "Tarot", suffix = "tarot" }
            end
            rewards[#rewards + 1] = { kind = "tag", suffix = "tag" }
            rewards[#rewards + 1] = { kind = "ace", enhanced = true, sealed = true, suffix = "sealed_ace" }
        elseif tier == 4 then
            rewards[#rewards + 1] = { kind = "money", amount = 10 }
            if joker_room then
                rewards[#rewards + 1] = { kind = "joker", suffix = "uncommon" }
            end
            if consumable_room then
                rewards[#rewards + 1] = { kind = "consumable", set = "Recipe", suffix = "recipe" }
                rewards[#rewards + 1] = { kind = "consumable", set = "Spectral", suffix = "spectral" }
                rewards[#rewards + 1] = { kind = "consumable", set = "Tarot", suffix = "tarot" }
                rewards[#rewards + 1] = {
                    kind = "consumable", set = "Tarot", key = "c_hermit", suffix = "hermit",
                }
            end
            rewards[#rewards + 1] = {
                kind = "ace", enhanced = true, sealed = true, editioned = true, suffix = "edition_ace",
            }
            rewards[#rewards + 1] = { kind = "tag", suffix = "tag" }
        elseif tier == 5 then
            rewards[#rewards + 1] = { kind = "money", amount = 12 }
            if joker_room then
                rewards[#rewards + 1] = { kind = "joker", edition = "e_negative", suffix = "negative_uncommon" }
            end
            if consumable_room then
                rewards[#rewards + 1] = {
                    kind = "consumable", set = "Spectral", edition = "e_negative", suffix = "negative_spectral",
                }
                rewards[#rewards + 1] = {
                    kind = "consumable", set = "Recipe", edition = "e_negative", suffix = "negative_recipe",
                }
                rewards[#rewards + 1] = {
                    kind = "consumable", set = "Tarot", key = "c_hermit", suffix = "hermit",
                }
            end
            rewards[#rewards + 1] = {
                kind = "tag", key = "tag_smsn_prize_bubble", suffix = "prize_bubble",
            }
            rewards[#rewards + 1] = { kind = "tag", key = "tag_voucher", suffix = "voucher" }
        end

        local reward = #rewards > 0 and
            pseudorandom_element(rewards, pseudoseed(seed .. "_reward")) or nil
        if reward then
            if reward.kind == "consumable" then
                G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + 1
            elseif reward.kind == "berry" then
                G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
            elseif reward.kind == "joker" then
                G.GAME.joker_buffer = (G.GAME.joker_buffer or 0) + 1
            end

            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    if reward.kind == "money" then
                        ease_dollars(reward.amount)
                    elseif reward.kind == "consumable" then
                        SMODS.add_card {
                            set = reward.set,
                            key = reward.key,
                            area = G.consumeables,
                            edition = reward.edition,
                            no_edition = reward.edition == nil,
                            key_append = seed .. "_" .. reward.suffix,
                        }
                        G.GAME.consumeable_buffer = math.max(0, (G.GAME.consumeable_buffer or 1) - 1)
                    elseif reward.kind == "berry" then
                        SMODS.add_card {
                            set = "berry",
                            key = reward.key,
                            area = G.smsn_tray,
                            no_edition = true,
                            key_append = seed .. "_" .. reward.suffix,
                        }
                        G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                    elseif reward.kind == "joker" then
                        SMODS.add_card {
                            set = "Joker",
                            area = G.jokers,
                            rarity = 2,
                            edition = reward.edition,
                            no_edition = reward.edition == nil,
                            key_append = seed .. "_" .. reward.suffix,
                        }
                        G.GAME.joker_buffer = math.max(0, (G.GAME.joker_buffer or 1) - 1)
                    elseif reward.kind == "ace" then
                        local reward_seed = seed .. "_" .. reward.suffix
                        local seal = reward.sealed and SMODS.poll_seal {
                            guaranteed = true,
                            key = reward_seed .. "_seal",
                            type_key = reward_seed .. "_seal_type",
                        } or nil
                        local edition = reward.editioned and SMODS.poll_edition {
                            guaranteed = true,
                            no_negative = true,
                            key = reward_seed .. "_edition",
                        } or nil
                        local ace = SMODS.add_card {
                            set = reward.enhanced and "Enhanced" or "Base",
                            area = G.hand,
                            rank = "Ace",
                            seal = seal,
                            edition = edition,
                            no_edition = not reward.editioned,
                            key_append = reward_seed,
                        }
                        SMODS.calculate_context({ playing_card_added = true, cards = { ace } })
                    elseif reward.kind == "tag" then
                        local tag_key = reward.key or get_next_tag_key(seed .. "_" .. reward.suffix)
                        add_tag(Tag(tag_key))
                    end
                    return true
                end,
            }))
        end

        SMODS.destroy_cards(card)
        SMSN_finish_post_scoring_berry(card)

        if tier == 0 then
            return { message = localize("k_smsn_oberry_no_reward"), colour = G.C.INACTIVE }
        end
        return {
            message = localize {
                type = "variable",
                key = "a_smsn_oberry_reward",
                vars = { suit_count >= 5 and "5+" or tostring(suit_count) },
            },
            colour = G.C.SECONDARY_SET.berry,
        }
    end,
}

local function smsn_ferment_berry(card, context)
    local extra = card.ability.extra
    if context.end_of_round and context.main_eval and not context.game_over and
        card.area == G.smsn_tray and not extra.in_use and extra.fermented < extra.max_fermentation then
        if not G.smsn_ferment_sequence_pending then
            local pending = 0
            for _, tray_berry in ipairs(G.smsn_tray.cards) do
                local tray_extra = tray_berry.ability and tray_berry.ability.extra
                if tray_extra and tray_extra.max_fermentation and not tray_extra.in_use and
                    tray_extra.fermented < tray_extra.max_fermentation then
                    pending = pending + 1
                end
            end
            G.smsn_ferment_sequence_pending = pending
            SMSN_begin_tray_sequence('fermentation', 0.7)
        end

        extra.fermented = extra.fermented + 1
        return {
            message = localize("k_smsn_fermented"),
            colour = G.C.DARK_EDITION,
            func = function()
                G.smsn_ferment_sequence_pending =
                    math.max(0, (G.smsn_ferment_sequence_pending or 1) - 1)
                if G.smsn_ferment_sequence_pending == 0 then
                    G.smsn_ferment_sequence_pending = nil
                    SMSN_release_tray_after('fermentation', 0.6)
                end
            end,
        }
    end
end

smsn_register_berry {
    key = "baneberry",
    attributes = { "smsn_berry_situational", "smsn_berry_post", "xmult", "destroy_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 2, y = 8 },
    config = {
        extra = {
            xmult = 2,
            activity = "inactive",
            in_use = false,
            activation_announced = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "xmult"),
                card.ability.extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area)
        card.ability.extra.activity = "active!"
        card.ability.extra.in_use = true
        card.ability.extra.activation_announced = false
        card.smsn_baneberry_target = nil
        juice_card_until(card, function(c)
            return c.ability.extra.in_use and not c.REMOVED and not G.RESET_JIGGLES
        end, true)
    end,

    calculate = function(self, card, context)
        local extra = card.ability.extra

        if context.before and extra.in_use then
            card.smsn_baneberry_target = context.scoring_hand and
                context.scoring_hand[#context.scoring_hand] or nil
            if not extra.activation_announced then
                extra.activation_announced = true
                smsn_announce_berry_activation(card)
            end
        end

        if context.individual and context.cardarea == G.play and extra.in_use and
            context.other_card == card.smsn_baneberry_target then
            return {
                xmult = SMSN_get_aged_berry_value(card, "xmult"),
                card = context.other_card,
            }
        end

        if context.after and extra.in_use then
            local target = card.smsn_baneberry_target
            extra.in_use = false
            extra.activity = "inactive"
            extra.activation_announced = false
            card.smsn_baneberry_target = nil

            if target and not target.REMOVED and not target.destroyed then
                SMODS.destroy_cards({ target })
            end
            SMODS.destroy_cards(card)
            SMSN_finish_post_scoring_berry(card)
        end
    end,
}

smsn_register_berry {
    key = "pokeberry",
    attributes = { "smsn_berry_situational", "smsn_berry_post", "destroy_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 2, y = 9 },
    config = {
        extra = {
            cards = 2,
            activity = "inactive",
            in_use = false,
            activation_announced = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_berry_value(card, "cards"),
                card.ability.extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area)
        card.ability.extra.activity = "active!"
        card.ability.extra.in_use = true
        card.ability.extra.activation_announced = false
        juice_card_until(card, function(c)
            return c.ability.extra.in_use and not c.REMOVED and not G.RESET_JIGGLES
        end, true)
    end,

    calculate = function(self, card, context)
        local extra = card.ability.extra

        if context.before and extra.in_use and not extra.activation_announced then
            extra.activation_announced = true
            smsn_announce_berry_activation(card)
        end

        if context.after and extra.in_use then
            local candidates = {}
            for _, scoring_card in ipairs(context.scoring_hand or {}) do
                if not scoring_card.REMOVED and not scoring_card.destroyed then
                    candidates[#candidates + 1] = scoring_card
                end
            end

            local targets = {}
            for i = 1, math.min(SMSN_get_berry_value(card, "cards"), #candidates) do
                local target = pseudorandom_element(candidates, pseudoseed("smsn_pokeberry"))
                targets[#targets + 1] = target
                for candidate_index, candidate in ipairs(candidates) do
                    if candidate == target then
                        table.remove(candidates, candidate_index)
                        break
                    end
                end
            end

            extra.in_use = false
            extra.activity = "inactive"
            extra.activation_announced = false

            if #targets > 0 then
                SMODS.destroy_cards(targets)
            end
            SMODS.destroy_cards(card)
            SMSN_finish_post_scoring_berry(card)
        end
    end,
}

smsn_register_berry {
    key = "seabuckthorn",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "perma_bonus", "modify_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 2, y = 3 },
    config = { extra = { chips = 5, activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        return { vars = { SMSN_get_aged_berry_value(card, "chips"), card.ability.extra.activity } }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            for _, played_card in ipairs(context.full_hand or {}) do
                played_card.ability.perma_bonus =
                    (played_card.ability.perma_bonus or 0) + SMSN_get_aged_berry_value(card, "chips")
                played_card:juice_up(0.15, 0.15)
            end
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.CHIPS }
        end
    end,
}

smsn_register_berry {
    key = "goldenberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "economy", "enhancements", "modify_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 2, y = 7 },
    config = { extra = { activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
        return { vars = { card.ability.extra.activity } }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            local target = context.scoring_hand and context.scoring_hand[1]
            if not target then
                smsn_activate_and_destroy_berry(card)
                return
            end

            SMODS.calculate_context({ berry_activate = card })

            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    target:flip()
                    play_sound('card1', 1.15)
                    target:juice_up(0.3, 0.3)
                    return true
                end,
            }))
            delay(0.2)

            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.1,
                func = function()
                    target:set_ability(G.P_CENTERS.m_gold, nil, true)
                    return true
                end,
            }))

            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.15,
                func = function()
                    target:flip()
                    play_sound('tarot2', 0.85, 0.6)
                    target:juice_up(0.3, 0.3)
                    return true
                end,
            }))

            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.2,
                func = function()
                    SMODS.destroy_cards(card)
                    return true
                end,
            }))
            delay(0.5)

            return { message = localize("k_upgrade_ex"), colour = G.C.MONEY }
        end
    end,
}

smsn_register_berry {
    key = "gojiberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "mult", "perma_bonus", "modify_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 9 },
    config = { extra = { mult = 1, activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        return { vars = { SMSN_get_aged_berry_value(card, "mult"), card.ability.extra.activity } }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            for _, played_card in ipairs(context.full_hand) do
                played_card.ability.perma_mult =
                    (played_card.ability.perma_mult or 0) + SMSN_get_aged_berry_value(card, "mult")
                played_card:juice_up(0.15, 0.15)
            end
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.MULT }
        end
    end,
}

smsn_register_berry {
    key = "serviceberry",
    attributes = { "smsn_berry_utility", "sell_value", "joker" },
    set = "berry",
    atlas = "berries",
    pos = { x = 0, y = 10 },
    config = { extra = { sell_value = 3 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { SMSN_get_berry_value(card, "sell_value") } }
    end,

    can_use = function(self, card)
        return G.jokers and #G.jokers.cards > 0
    end,

    use = function(self, card, area)
        local leftmost_joker = G.jokers.cards[1]
        if not leftmost_joker then return end
        SMODS.calculate_context({ berry_activate = card })
        leftmost_joker.ability.extra_value =
            (leftmost_joker.ability.extra_value or 0) + SMSN_get_berry_value(card, "sell_value")
        leftmost_joker:set_cost()
        leftmost_joker:juice_up(0.3, 0.3)
    end,
}

smsn_register_berry {
    key = "locorocoberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "joker", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 7 },
    config = { extra = { growth = 1.2 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { SMSN_get_berry_value(card, "growth") } }
    end,

    can_use = function(self, card)
        return G.jokers and #G.jokers.cards > 0
    end,

    use = function(self, card, area)
        local target = pseudorandom_element(G.jokers.cards, pseudoseed("smsn_locoroco_berry"))
        if not target then return end

        SMODS.calculate_context({ berry_activate = card })
        SMSN_apply_locoroco_growth(target, SMSN_get_berry_value(card, "growth"))

        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.15,
            func = function()
                if target.REMOVED then return true end
                play_sound("tarot1")
                target:juice_up(0.8, 0.5)
                card_eval_status_text(target, "extra", nil, nil, nil, {
                    message = localize("k_smsn_locoroco_growth"),
                    colour = G.C.SECONDARY_SET.berry or G.C.FILTER,
                })
                return true
            end,
        }))
        delay(0.4)
    end,
}

smsn_register_berry {
    key = "mulberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult", "perma_bonus", "modify_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 3, y = 9 },
    config = { extra = { chips = 15, mult = 2, activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "chips"),
                SMSN_get_aged_berry_value(card, "mult"),
                card.ability.extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            local target = context.scoring_hand and context.scoring_hand[1]
            if target then
                target.ability.perma_bonus =
                    (target.ability.perma_bonus or 0) + SMSN_get_aged_berry_value(card, "chips")
                target.ability.perma_mult =
                    (target.ability.perma_mult or 0) + SMSN_get_aged_berry_value(card, "mult")
                target:juice_up(0.3, 0.3)
            end
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.FILTER }
        end
    end,
}

smsn_register_berry {
    key = "lingonberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult", "hand_level" },
    set = "berry",
    atlas = "berries",
    pos = { x = 3, y = 8 },
    config = { extra = { chips = 10, mult = 2, activity = "inactive", in_use = false } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "chips"),
                SMSN_get_aged_berry_value(card, "mult"),
                card.ability.extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            local hand = G.GAME.hands[context.scoring_name]
            hand.chips = hand.chips + SMSN_get_aged_berry_value(card, "chips")
            hand.mult = hand.mult + SMSN_get_aged_berry_value(card, "mult")
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.FILTER }
        end
    end,
}

local function smsn_selected_shop_item()
    local selected
    local selected_count = 0
    for _, shop_area in pairs({ G.shop_jokers, G.shop_booster, G.shop_vouchers }) do
        if shop_area and shop_area.highlighted then
            selected_count = selected_count + #shop_area.highlighted
            selected = selected or shop_area.highlighted[1]
        end
    end
    return selected_count == 1 and selected or nil
end

smsn_register_berry {
    key = "gooseberry",
    attributes = { "smsn_berry_fermenting", "economy", "shop", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 8 },
    config = {
        extra = {
            base_discount = 10,
            discount_per_round = 10,
            fermented = 0,
            max_fermentation = 4,
            max_discount = 50,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                math.min(SMSN_get_berry_value(card, "max_discount"),
                    SMSN_get_berry_value(card, "base_discount") + SMSN_get_berry_value(card, "discount_per_round") * extra.fermented),
                SMSN_get_berry_value(card, "discount_per_round"),
                SMSN_get_berry_value(card, "max_discount"),
            },
        }
    end,

    can_use = function(self, card)
        return G.STATE == G.STATES.SHOP and smsn_selected_shop_item() ~= nil
    end,

    use = function(self, card)
        local target = smsn_selected_shop_item()
        if not target then return end

        local extra = card.ability.extra
        local discount = math.min(SMSN_get_berry_value(card, "max_discount"),
            SMSN_get_berry_value(card, "base_discount") + SMSN_get_berry_value(card, "discount_per_round") * extra.fermented)
        if target.cost > 0 then
            target.cost = discount >= 100 and 0 or math.max(1, math.floor(target.cost * (100 - discount) / 100))
        end
        if target.area then target.area:unhighlight_all() end
        target:juice_up(0.3, 0.3)
        play_sound("coin2")
        smsn_announce_berry_activation(card)
    end,

    calculate = function(self, card, context)
        return smsn_ferment_berry(card, context)
    end,
}

smsn_register_berry {
    key = "wineberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xmult", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 3, y = 7 },
    config = {
        extra = {
            base_xmult = 1.25,
            xmult_per_round = 0.5,
            fermented = 0,
            max_fermentation = 4,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_xmult"),
                SMSN_get_berry_value(card, "xmult_per_round"),
                extra.fermented,
                extra.max_fermentation,
                SMSN_get_aged_berry_value(card, "base_xmult") +
                    SMSN_get_berry_value(card, "xmult_per_round") * extra.fermented,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.initial_scoring_step and card.ability.extra.in_use then
            local extra = card.ability.extra
            local xmult = SMSN_get_aged_berry_value(card, "base_xmult") +
                SMSN_get_berry_value(card, "xmult_per_round") * extra.fermented
            smsn_activate_and_destroy_berry(card)
            return { xmult = xmult }
        end
    end,
}

smsn_register_berry {
    key = "bilberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 2, y = 10 },
    config = {
        extra = {
            base_chips = 3,
            chips_per_round = 3,
            fermented = 0,
            max_fermentation = 4,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_chips"),
                SMSN_get_berry_value(card, "chips_per_round"),
                extra.fermented,
                extra.max_fermentation,
                SMSN_get_aged_berry_value(card, "base_chips") +
                    SMSN_get_berry_value(card, "chips_per_round") * extra.fermented,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.before and card.ability.extra.in_use then
            local extra = card.ability.extra
            local chips = SMSN_get_aged_berry_value(card, "base_chips") +
                SMSN_get_berry_value(card, "chips_per_round") * extra.fermented
            for _, played_card in ipairs(context.full_hand) do
                played_card.ability.perma_bonus = (played_card.ability.perma_bonus or 0) + chips
                played_card:juice_up(0.15, 0.15)
            end
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.CHIPS }
        end
    end,
}

smsn_register_berry {
    key = "maquiberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "mult", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 3, y = 10 },
    config = {
        extra = {
            base_mult = 1,
            mult_per_round = 1,
            fermented = 0,
            max_fermentation = 4,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_mult"),
                SMSN_get_berry_value(card, "mult_per_round"),
                extra.fermented,
                extra.max_fermentation,
                SMSN_get_aged_berry_value(card, "base_mult") +
                    SMSN_get_berry_value(card, "mult_per_round") * extra.fermented,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.before and card.ability.extra.in_use then
            local extra = card.ability.extra
            local mult = SMSN_get_aged_berry_value(card, "base_mult") +
                SMSN_get_berry_value(card, "mult_per_round") * extra.fermented
            for _, played_card in ipairs(context.full_hand) do
                played_card.ability.perma_mult = (played_card.ability.perma_mult or 0) + mult
                played_card:juice_up(0.15, 0.15)
            end
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.MULT }
        end
    end,
}

smsn_register_berry {
    key = "aroniaberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 0, y = 8 },
    config = {
        extra = {
            base_chips = 2,
            base_mult = 1,
            chips_per_round = 3,
            mult_per_round = 1,
            fermented = 0,
            max_fermentation = 3,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_chips"),
                SMSN_get_aged_berry_value(card, "base_mult"),
                SMSN_get_berry_value(card, "chips_per_round"),
                SMSN_get_berry_value(card, "mult_per_round"),
                extra.fermented,
                extra.max_fermentation,
                SMSN_get_aged_berry_value(card, "base_chips") +
                    SMSN_get_berry_value(card, "chips_per_round") * extra.fermented,
                SMSN_get_aged_berry_value(card, "base_mult") +
                    SMSN_get_berry_value(card, "mult_per_round") * extra.fermented,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.before and card.ability.extra.in_use then
            local extra = card.ability.extra
            local chips = SMSN_get_aged_berry_value(card, "base_chips") +
                SMSN_get_berry_value(card, "chips_per_round") * extra.fermented
            local mult = SMSN_get_aged_berry_value(card, "base_mult") +
                SMSN_get_berry_value(card, "mult_per_round") * extra.fermented
            local hand = G.GAME.hands[context.scoring_name]
            hand.chips = hand.chips + chips
            hand.mult = hand.mult + mult
            smsn_activate_and_destroy_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.FILTER }
        end
    end,
}

smsn_register_berry {
    key = "crowberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "xchips", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 10 },
    config = {
        extra = {
            base_xchips = 1.25,
            xchips_per_round = 0.25,
            fermented = 0,
            max_fermentation = 4,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_xchips"),
                SMSN_get_berry_value(card, "xchips_per_round"),
                extra.fermented,
                extra.max_fermentation,
                SMSN_get_aged_berry_value(card, "base_xchips") +
                    SMSN_get_berry_value(card, "xchips_per_round") * extra.fermented,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.initial_scoring_step and card.ability.extra.in_use then
            local extra = card.ability.extra
            local xchips = SMSN_get_aged_berry_value(card, "base_xchips") +
                SMSN_get_berry_value(card, "xchips_per_round") * extra.fermented
            smsn_activate_and_destroy_berry(card)
            return { xchips = xchips }
        end
    end,
}

smsn_register_berry {
    key = "jostaberry",
    attributes = { "smsn_berry_fermenting", "smsn_berry_scoring_oriented", "smsn_berry_pre", "chips", "mult", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 0, y = 11 },
    config = {
        extra = {
            base_chips = 50,
            base_mult = 3,
            chips_per_round = 20,
            mult_per_round = 3,
            fermented = 0,
            max_fermentation = 4,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_chips") +
                    SMSN_get_berry_value(card, "chips_per_round") * extra.fermented,
                SMSN_get_aged_berry_value(card, "base_mult") +
                    SMSN_get_berry_value(card, "mult_per_round") * extra.fermented,
                SMSN_get_berry_value(card, "chips_per_round"),
                SMSN_get_berry_value(card, "mult_per_round"),
                extra.fermented,
                extra.max_fermentation,
                extra.activity,
            },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local fermented = smsn_ferment_berry(card, context)
        if fermented then return fermented end

        if context.initial_scoring_step and card.ability.extra.in_use then
            local extra = card.ability.extra
            smsn_activate_and_destroy_berry(card)
            return {
                chips = SMSN_get_aged_berry_value(card, "base_chips") +
                    SMSN_get_berry_value(card, "chips_per_round") * extra.fermented,
                mult = SMSN_get_aged_berry_value(card, "base_mult") +
                    SMSN_get_berry_value(card, "mult_per_round") * extra.fermented,
            }
        end
    end,
}

smsn_register_berry {
    key = "elderberry",
    attributes = { "smsn_berry_fermenting", "economy", "scaling" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 11 },
    config = {
        extra = {
            base_dollars = 1,
            payout_multiplier = 2,
            fermented = 0,
            max_fermentation = 4,
        },
    },

    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {
            vars = {
                SMSN_get_aged_berry_value(card, "base_dollars") *
                    extra.payout_multiplier ^ extra.fermented,
                extra.payout_multiplier,
                extra.fermented,
                extra.max_fermentation,
            },
        }
    end,

    can_use = function(self, card) return true end,
    use = function(self, card, area)
        local extra = card.ability.extra
        SMODS.calculate_context({ berry_activate = card })
        ease_dollars(SMSN_get_aged_berry_value(card, "base_dollars") *
            extra.payout_multiplier ^ extra.fermented)
    end,

    calculate = function(self, card, context)
        return smsn_ferment_berry(card, context)
    end,
}

smsn_register_berry {
    key = "sloeberry",
    attributes = { "smsn_berry_permanent", "smsn_berry_scoring_oriented", "smsn_berry_pre", "economy", "perma_bonus", "modify_card" },
    set = "berry",
    atlas = "berries",
    pos = { x = 0, y = 9 },
    config = {
        extra = {
            dollars = 1,
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = { SMSN_get_berry_value(card, "dollars"), card.ability.extra.activity },
        }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        if context.before and card.ability.extra.in_use then
            local scoring_hand = context.scoring_hand or {}
            local target = #scoring_hand > 0 and pseudorandom_element(
                scoring_hand, pseudoseed("smsn_sloeberry")
            ) or nil

            if target then
                target.ability.perma_p_dollars =
                    (target.ability.perma_p_dollars or 0) + SMSN_get_berry_value(card, "dollars")
                target:juice_up(0.3, 0.3)
            end

            smsn_activate_and_destroy_berry(card)
            if target then
                return {
                    message = localize("k_upgrade_ex"),
                    message_card = target,
                    colour = G.C.MONEY,
                }
            end
        end
    end,
}

smsn_register_berry {
    key = "forbiddenfruit",
    attributes = { "smsn_berry_situational", "smsn_berry_post", "enhancements", "modify_card" },
    set = "berry",
    weight = 0.25,
    atlas = "berries",
    pos = { x = 2, y = 11 },
    config = {
        extra = {
            activity = "inactive",
            in_use = false,
        },
    },

    loc_vars = function(self, info_queue, card)
        if not (SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled()) then
            return {
                key = "c_smsn_forbiddenfruit_informative",
                vars = { card.ability.extra.activity },
            }
        end
        return { vars = { card.ability.extra.activity } }
    end,

    keep_on_use = function(self, card) return true end,
    can_use = function(self, card) return not card.ability.extra.in_use end,
    use = function(self, card, area) smsn_arm_next_hand_berry(card) end,

    calculate = function(self, card, context)
        local extra = card.ability.extra

        if context.before and extra.in_use then
            card.smsn_forbiddenfruit_targets = {}
            for _, scoring_card in ipairs(context.scoring_hand or {}) do
                card.smsn_forbiddenfruit_targets[#card.smsn_forbiddenfruit_targets + 1] = scoring_card
                scoring_card.smsn_forbiddenfruit_suppressed = true

                SMODS.debuff_card(scoring_card, false, "smsn_miraclefruit")
                SMODS.debuff_card(scoring_card, true, "smsn_forbiddenfruit", true)
            end

            smsn_announce_berry_activation(card)
            return { message = localize("k_active_ex"), colour = G.C.FILTER }
        end

        if context.after and extra.in_use then
            local targets = card.smsn_forbiddenfruit_targets or {}
            extra.in_use = false
            extra.activity = "inactive"
            card.smsn_forbiddenfruit_targets = nil

            for index, scoring_card in ipairs(targets) do
                if not scoring_card.REMOVED and not scoring_card.destroyed then
                    scoring_card.smsn_forbiddenfruit_suppressed = nil
                    SMODS.debuff_card(scoring_card, false, "smsn_forbiddenfruit", true)
                    local enhancement = SMODS.poll_enhancement {
                        guaranteed = true,
                        key = "smsn_forbiddenfruit_" .. index,
                    }
                    if enhancement and G.P_CENTERS[enhancement] then
                        scoring_card:set_ability(G.P_CENTERS[enhancement], nil, true)
                        scoring_card:juice_up(0.3, 0.3)
                    end
                end
            end

            SMODS.destroy_cards(card)
            SMSN_finish_post_scoring_berry(card)
            return { message = localize("k_upgrade_ex"), colour = G.C.FILTER }
        end
    end,
}

smsn_register_berry {
    key = "blueraspberry",
    attributes = { "smsn_berry_utility", "generation", "tag" },
    set = "berry",
    atlas = "berries",
    pos = { x = 1, y = 12 },

    can_use = function(self, card)
        local blind_type = G.GAME.blind_on_deck
        return blind_type ~= "Boss" and G.GAME.round_resets.blind_tags[blind_type] ~= nil
    end,

    use = function(self, card, area, copier)
        add_tag(Tag(G.GAME.round_resets.blind_tags[G.GAME.blind_on_deck]))
    end,
}
