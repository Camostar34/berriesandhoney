SMSN_CONTENT_MOD_COUNT_CACHE = nil

local function content_mod_count()
    if SMSN_CONTENT_MOD_COUNT_CACHE then return SMSN_CONTENT_MOD_COUNT_CACHE end

    G.smsn_mod_pools = {
        G.P_CENTER_POOLS.Joker or {},
        G.P_CENTER_POOLS.Back or {},
        G.P_CENTER_POOLS.Voucher or {},
        G.P_CENTER_POOLS.Enhanced or {},
        G.P_CENTER_POOLS.Seal or {},
        G.P_CENTER_POOLS.Edition or {},
        G.P_CENTER_POOLS.Booster or {},
        G.P_TAGS or {},
        G.P_BLINDS or {},
        SMODS.Stickers or {},
        SMODS.PokerHands or {},
    }
    for _, key in ipairs(SMODS.ConsumableType.visible_buffer or {}) do
        G.smsn_mod_pools[#G.smsn_mod_pools + 1] = G.P_CENTER_POOLS[key] or {}
    end

    G.smsn_content_mods = {}
    for _, pool in ipairs(G.smsn_mod_pools) do
        for _, object in pairs(pool) do
            if object.mod and object.mod.id and not SMODS.hide_from_collection(object) then
                G.smsn_content_mods[object.mod.id] = true
            end
        end
    end
    for _, mod in pairs(SMODS.Mods or {}) do
        if mod.can_load and not mod.disabled and type(mod.custom_collection_tabs) == "function" then
            G.smsn_content_mods[mod.id] = true
        end
    end

    SMSN_CONTENT_MOD_COUNT_CACHE = 0
    for _ in pairs(G.smsn_content_mods) do
        SMSN_CONTENT_MOD_COUNT_CACHE = SMSN_CONTENT_MOD_COUNT_CACHE + 1
    end
    return SMSN_CONTENT_MOD_COUNT_CACHE
end

local function most_recent_hand()
    return G.GAME and G.GAME.last_hand_played and G.GAME.hands and G.GAME.hands[G.GAME.last_hand_played]
        and G.GAME.last_hand_played or nil
end

local function level_most_recent(card, copier, levels)
    if most_recent_hand() then
        SMODS.smart_level_up_hand(copier or card, most_recent_hand(), false, levels)
    end
end

local function craftworld_levels()
    return math.max(1, math.floor(math.log(content_mod_count() + 1) / math.log(2)))
end

local function craft_moon_bonus()
    return 5 * craftworld_levels(), craftworld_levels()
end

local function qualifying_planet(center)
    if not (center and center.set == "Planet" and center.key ~= "c_smsn_craft_moon"
        and center.config and center.config.hand_type) then
        return nil
    end
    if G.GAME and G.GAME.hands and G.GAME.hands[center.config.hand_type]
        and type(G.GAME.hands[center.config.hand_type].l_chips) == "number"
        and type(G.GAME.hands[center.config.hand_type].l_mult) == "number" then
        return G.GAME.hands[center.config.hand_type]
    end
end

local function planet_upgrade(center)
    return G.GAME and G.GAME.smsn_planet_upgrades and center and G.GAME.smsn_planet_upgrades[center.key]
end

function SMSN_track_guest_oc_joker(card)
    if not (G.GAME and card and card.config and card.config.center
        and card.config.center.set == "Joker" and card.config.center.pools
        and (card.config.center.pools.guest or card.config.center.pools.oc)) then
        return
    end
    G.GAME.smsn_guest_oc_owned = G.GAME.smsn_guest_oc_owned or {}
    G.GAME.smsn_guest_oc_owned[card.config.center.key] = true
end

local function guest_oc_levels()
    if not G.GAME then return 0 end
    for _, joker in ipairs(G.jokers and G.jokers.cards or {}) do
        SMSN_track_guest_oc_joker(joker)
    end
    G.smsn_guest_oc_count = 0
    for _ in pairs(G.GAME.smsn_guest_oc_owned or {}) do
        G.smsn_guest_oc_count = G.smsn_guest_oc_count + 1
    end
    return G.smsn_guest_oc_count
end

local function ripple_star_levels()
    G.smsn_ripple_enhancements = {}
    for _, playing_card in ipairs(G.playing_cards or {}) do
        if playing_card.config and playing_card.config.center and playing_card.config.center.set == "Enhanced" then
            G.smsn_ripple_enhancements[playing_card.config.center.key] = true
        end
    end
    G.smsn_ripple_count = 0
    for _ in pairs(G.smsn_ripple_enhancements) do
        G.smsn_ripple_count = G.smsn_ripple_count + 1
    end
    return math.floor(G.smsn_ripple_count / 3), G.smsn_ripple_count
end

if not SMSN_planet_hooks_installed then
    SMSN_planet_hooks_installed = true

    local use_consumeable_ref = Card.use_consumeable
    function Card:use_consumeable(area, copier)
        local hand_data = not self.debuff and qualifying_planet(self.config and self.config.center)
        if not hand_data then return use_consumeable_ref(self, area, copier) end

        G.GAME.smsn_planet_upgrades = G.GAME.smsn_planet_upgrades or {}
        if G.GAME.smsn_craft_moon_pending then
            G.GAME.smsn_planet_upgrades[self.config.center.key] =
                G.GAME.smsn_planet_upgrades[self.config.center.key] or { chips = 0, mult = 0 }
            G.GAME.smsn_planet_upgrades[self.config.center.key].chips =
                G.GAME.smsn_planet_upgrades[self.config.center.key].chips + G.GAME.smsn_craft_moon_pending.chips
            G.GAME.smsn_planet_upgrades[self.config.center.key].mult =
                G.GAME.smsn_planet_upgrades[self.config.center.key].mult + G.GAME.smsn_craft_moon_pending.mult
            G.GAME.smsn_craft_moon_pending = nil
        end

        local upgrade = planet_upgrade(self.config and self.config.center)
        if not upgrade then return use_consumeable_ref(self, area, copier) end

        hand_data.l_chips = hand_data.l_chips + upgrade.chips
        hand_data.l_mult = hand_data.l_mult + upgrade.mult
        local result = use_consumeable_ref(self, area, copier)
        hand_data.l_chips = hand_data.l_chips - upgrade.chips
        hand_data.l_mult = hand_data.l_mult - upgrade.mult
        return result
    end

    local ability_ui_ref = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(vars_only)
        local hand_data = qualifying_planet(self.config and self.config.center)
        local upgrade = hand_data and planet_upgrade(self.config and self.config.center)
        if not upgrade then return ability_ui_ref(self, vars_only) end

        hand_data.l_chips = hand_data.l_chips + upgrade.chips
        hand_data.l_mult = hand_data.l_mult + upgrade.mult
        local result, main_start, main_end = ability_ui_ref(self, vars_only)
        hand_data.l_chips = hand_data.l_chips - upgrade.chips
        hand_data.l_mult = hand_data.l_mult - upgrade.mult
        return result, main_start, main_end
    end
end

SMODS.Consumable {
    key = "craftworld",
    attributes = { "space", "hand_type", "hand_level" },
    set = "Planet",
    atlas = "bos_submission",
    pos = { x = 1, y = 0 },
    pools = { littlebigplanet = true },

    loc_vars = function()
        return { vars = { craftworld_levels(), content_mod_count() } }
    end,

    can_use = function() return most_recent_hand() ~= nil end,
    use = function(self, card, area, copier)
        level_most_recent(card, copier, craftworld_levels())
    end,
}

SMODS.Consumable {
    key = "craft_moon",
    attributes = { "planet", "space", "consumable", "chips", "mult", "scaling" },
    set = "Planet",
    atlas = "bos_submission",
    pos = { x = 0, y = 0 },
    pools = { littlebigplanet = true },

    loc_vars = function()
        G.smsn_cm_chips, G.smsn_cm_mult = craft_moon_bonus()
        return {
            vars = {
                G.smsn_cm_chips,
                G.smsn_cm_mult,
                G.GAME and G.GAME.smsn_craft_moon_pending and G.GAME.smsn_craft_moon_pending.chips or 0,
                G.GAME and G.GAME.smsn_craft_moon_pending and G.GAME.smsn_craft_moon_pending.mult or 0,
            },
        }
    end,

    can_use = function() return true end,
    use = function(self, card, area, copier)
        G.smsn_cm_chips, G.smsn_cm_mult = craft_moon_bonus()
        G.GAME.smsn_craft_moon_pending = G.GAME.smsn_craft_moon_pending or { chips = 0, mult = 0 }
        G.GAME.smsn_craft_moon_pending.chips = G.GAME.smsn_craft_moon_pending.chips + G.smsn_cm_chips
        G.GAME.smsn_craft_moon_pending.mult = G.GAME.smsn_craft_moon_pending.mult + G.smsn_cm_mult
        card_eval_status_text(copier or card, "extra", nil, nil, nil, {
            message = localize("k_smsn_planet_prepared_ex"),
            colour = G.C.SECONDARY_SET.Planet,
        })
    end,
}

SMODS.Consumable {
    key = "space_mushroom",
    attributes = { "space", "hand_type", "hand_level", "joker" },
    set = "Planet",
    atlas = "bos_submission",
    pos = { x = 2, y = 0 },
    pools = { katamari = true },

    loc_vars = function()
        return { vars = { guest_oc_levels() } }
    end,

    in_pool = function()
        return guest_oc_levels() >= 1
    end,

    can_use = function() return most_recent_hand() ~= nil end,
    use = function(self, card, area, copier)
        level_most_recent(card, copier, guest_oc_levels())
    end,
}

SMODS.Consumable {
    key = "ripple_star",
    attributes = { "space", "hand_type", "hand_level", "enhancements", "full_deck" },
    set = "Planet",
    atlas = "bos_submission",
    pos = { x = 4, y = 0 },
    pools = { kirby = true },

    loc_vars = function()
        return { vars = { (ripple_star_levels()) } }
    end,

    in_pool = function()
        G.smsn_rs_lvl, G.smsn_rs_cnt = ripple_star_levels()
        return G.smsn_rs_cnt >= 3
    end,

    can_use = function() return most_recent_hand() ~= nil end,
    use = function(self, card, area, copier)
        level_most_recent(card, copier, (ripple_star_levels()))
    end,
}

SMODS.Consumable {
    key = "sneezy_moon",
    attributes = { "space", "hand_type", "hand_level", "chance" },
    set = "Planet",
    atlas = "bos_submission",
    pos = { x = 5, y = 0 },
    pools = { rhythmheaven = true },
    config = { extra = { odds = 4, bonus_levels = 3 } },

    loc_vars = function(self, info_queue, card)
        G.smsn_sm_num, G.smsn_sm_den = SMODS.get_probability_vars(
            card, 1, card.ability.extra.odds, "smsn_sneezy_moon"
        )
        return { vars = { G.smsn_sm_num, G.smsn_sm_den, card.ability.extra.bonus_levels } }
    end,

    can_use = function() return most_recent_hand() ~= nil end,
    use = function(self, card, area, copier)
        local used_card = copier or card
        local hand = most_recent_hand()
        local bonus_levels = card.ability.extra.bonus_levels
        SMODS.smart_level_up_hand(used_card, hand, false, 1)

        local sneezed = SMODS.pseudorandom_probability(
            card, "smsn_sneezy_moon", 1, card.ability.extra.odds
        )
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.25,
            func = function()
                local in_pack = G.STATE == G.STATES.TAROT_PACK
                    or G.STATE == G.STATES.SPECTRAL_PACK
                    or G.STATE == G.STATES.SMODS_BOOSTER_OPENED
                attention_text({
                    text = localize(sneezed and "k_smsn_achoo_ex" or "k_nope_ex"),
                    scale = 1.3,
                    hold = 1.0,
                    major = used_card,
                    backdrop_colour = G.C.SECONDARY_SET.Planet,
                    align = in_pack and "tm" or "cm",
                    offset = { x = 0, y = in_pack and -0.2 or 0 },
                    silent = true,
                })
                play_sound("tarot2", sneezed and 1.12 or 0.76, 0.5)
                used_card:juice_up(sneezed and 0.6 or 0.3, 0.5)
                if sneezed then
                    SMODS.smart_level_up_hand(used_card, hand, false, bonus_levels)
                end
                return true
            end,
        }))
    end,
}
