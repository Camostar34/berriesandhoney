-- Vanilla Arcana totals 6.5 weight across eight art variants. Picnic Packs
-- use four definitions, so each definition carries its tier's combined share:
-- Normal 4.0, Jumbo 2.0, Mega 0.5. Bountiful multiplies that normalized
-- family weight once through the same get_weight path used by shop packs.
SMSN_PRIZE_BUBBLE_DEFAULTS = {
    "p_buffoon_jumbo_1",
    "p_spectral_jumbo_1",
    "p_smsn_berry_mega",
    "p_arcana_jumbo_1",
}

local function smsn_picnic_pack_weight(self)
    return self.weight * (G.GAME.modifiers.smsn_picnic_pack_rate or 1)
end

local function smsn_create_picnic_card(self, card, i)
    G.smsn_picnic_visible = card and card.ability and card.ability.extra or self.config.extra
    if card and card.ability and (i == 1 or type(card.ability.smsn_picnic_selected) ~= "table") then
        card.ability.smsn_picnic_selected = {}
    end
    G.smsn_picnic_selected = card and card.ability and card.ability.smsn_picnic_selected or {}
    G.smsn_picnic_berry_key = SMSN_poll_berry(
        "picnic_" .. self.key .. "_" .. tostring(i),
        {
            scoring_only = i <= math.ceil(G.smsn_picnic_visible / 2),
            excluded_keys = G.smsn_picnic_selected,
        }
    )
    if G.smsn_picnic_berry_key then G.smsn_picnic_selected[G.smsn_picnic_berry_key] = true end

    if G.smsn_picnic_berry_key == "c_smsn_rambleberry" and G and G.GAME
        and not G.GAME.smsn_picnic_rambleberry_pending then
        G.GAME.smsn_picnic_rambleberry_pending = true
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.4,
            func = function()
                if SMSN_rambley_companion_event then
                    SMSN_rambley_companion_event("picnic_rambleberry")
                end
                G.GAME.smsn_picnic_rambleberry_pending = nil
                return true
            end,
        }))
    end

    if card and card.ability and i >= G.smsn_picnic_visible then
        card.ability.smsn_picnic_selected = nil
    end
    local plentiful = pseudorandom("smsn_plentiful_pack")
        < G.P_CENTERS.e_smsn_plentiful.pack_chance
    return {
        set = "berry",
        key = G.smsn_picnic_berry_key,
        area = G.pack_cards,
        edition = plentiful and "e_smsn_plentiful" or nil,
        silent = { edition = true },
        skip_materialize = true,
        soulable = false,
        key_append = "picnic_" .. self.key,
    }
end

local function smsn_update_picnic_pack(self, card, dt)
    if not (card and card.ability) then return end
    card.ability.extra = self.config.extra + (G and G.GAME and G.GAME.used_vouchers
        and G.GAME.used_vouchers.v_smsn_season_pass and 1 or 0)
end

local function smsn_picnic_pack_loc_vars(self, info_queue, card)
    return {
        vars = {
            card and card.ability and card.ability.choose or self.config.choose,
            card and card.ability and card.ability.extra or self.config.extra,
        },
        key = self.key:gsub("_[12]$", ""),
    }
end

local function smsn_prize_bubble_kind(center)
    return center.kind or ("smsn_missing_kind_" .. center.key)
end

local function smsn_prize_bubble_choices(seed)
    G.smsn_pb_pool = {}
    for _, entry in ipairs(SMODS.create_poll_pool({ "Booster" }, { type = "Booster", append = "smsn_prize_bubble" })) do
        if G.P_CENTERS[entry.key] and G.P_CENTERS[entry.key].key ~= "p_smsn_prize_bubble"
            and G.P_CENTERS[entry.key].original_mod and G.P_CENTERS[entry.key].original_mod ~= SMODS.current_mod then
            G.smsn_pb_pool[#G.smsn_pb_pool + 1] = entry
        end
    end
    if #G.smsn_pb_pool == 0 then
        for _, key in ipairs(SMSN_PRIZE_BUBBLE_DEFAULTS) do
            G.smsn_pb_pool[#G.smsn_pb_pool + 1] = { key = key, type = "Booster" }
        end
    end

    G.smsn_pb_choices, G.smsn_pb_used_kinds = {}, {}
    while #G.smsn_pb_choices < 3 do
        G.smsn_pb_avail = {}
        for _, entry in ipairs(G.smsn_pb_pool) do
            if not G.smsn_pb_used_kinds[smsn_prize_bubble_kind(G.P_CENTERS[entry.key])] then
                G.smsn_pb_avail[#G.smsn_pb_avail + 1] = entry
            end
        end
        if #G.smsn_pb_avail == 0 then break end

        G.smsn_pb_picked = SMODS.poll_object {
            pool = G.smsn_pb_avail,
            seed = seed .. "_" .. tostring(#G.smsn_pb_choices + 1),
            guaranteed = true,
            source = "smsn_prize_bubble",
        }
        if not G.smsn_pb_picked then break end

        G.smsn_pb_choices[#G.smsn_pb_choices + 1] = G.smsn_pb_picked
        G.smsn_pb_used_kinds[smsn_prize_bubble_kind(G.P_CENTERS[G.smsn_pb_picked])] = true
    end

    return G.smsn_pb_choices
end

function SMSN_prepare_prize_bubble(card)
    if not (card and card.ability) or card.ability.smsn_prize_bubble_choices then return end
    card.ability.smsn_prize_bubble_choices = smsn_prize_bubble_choices(
        "smsn_prize_bubble_" .. tostring(card.sort_id or G.GAME.round_resets.ante)
    )
    card.ability.extra = math.max(1, #card.ability.smsn_prize_bubble_choices)
end

SMODS.Booster {
    key = "berry_normal_1",
    weight = 2,
    get_weight = smsn_picnic_pack_weight,
    kind = "berry",
    cost = 3,
    atlas = "boosters",
    group_key = 'k_smsn_picnic_pack',
    pos = { x = 0, y = 0 },
    config = { extra = 4, choose = 2 },
    update = smsn_update_picnic_pack,
    draw_hand = false,
    loc_vars = smsn_picnic_pack_loc_vars,
    ease_background_colour = function(self) SMSN_set_berry_background() end,
    create_card = smsn_create_picnic_card,
}

SMODS.Booster {
    key = "berry_normal_2",
    weight = 2,
    get_weight = smsn_picnic_pack_weight,
    kind = "berry",
    atlas = "boosters",
    group_key = 'k_smsn_picnic_pack',
    cost = 3,
    pos = { x = 1, y = 0 },
    config = { extra = 4, choose = 2 },
    update = smsn_update_picnic_pack,
    draw_hand = false,
    loc_vars = smsn_picnic_pack_loc_vars,
    ease_background_colour = function(self) SMSN_set_berry_background() end,
    create_card = smsn_create_picnic_card,
}

SMODS.Booster {
    key = "berry_jumbo",
    weight = 2,
    get_weight = smsn_picnic_pack_weight,
    kind = "berry",
    atlas = "boosters",
    cost = 5,
    pos = { x = 2, y = 0 },
    group_key = 'k_smsn_picnic_pack',
    config = { extra = 6, choose = 2 },
    update = smsn_update_picnic_pack,
    loc_vars = smsn_picnic_pack_loc_vars,
    draw_hand = false,
    ease_background_colour = function(self) SMSN_set_berry_background() end,
    create_card = smsn_create_picnic_card,
}

SMODS.Booster {
    key = "berry_mega",
    weight = 0.5,
    get_weight = smsn_picnic_pack_weight,
    kind = "berry",
    atlas = "boosters",
    group_key = 'k_smsn_picnic_pack',
    cost = 7,
    pos = { x = 3, y = 0 },
    config = { extra = 8, choose = 3 },
    update = smsn_update_picnic_pack,
    loc_vars = smsn_picnic_pack_loc_vars,
    draw_hand = false,
    ease_background_colour = function(self) SMSN_set_berry_background() end,
    create_card = smsn_create_picnic_card,
}

SMODS.Booster {
    key = "prize_bubble",
    atlas = "boosters",
    pos = { x = 4, y = 0 },
    kind = "Prize Bubble",
    group_key = "k_smsn_prize_bubble",
    cost = 0,
    weight = 0,
    config = { extra = 3, choose = 1 },
    unlocked = true,
    discovered = true,
    no_collection = true,
    in_pool = function() return false end,
    ease_background_colour = function(self)
        ease_colour(G.C.DYN_UI.MAIN, HEX("62666d"))
        ease_background_colour {
            new_colour = HEX("d7d9de"),
            special_colour = HEX("f3f4f6"),
            contrast = 1,
        }
    end,
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card and card.ability and card.ability.choose or self.config.choose,
                card and card.ability and card.ability.extra or self.config.extra,
            },
        }
    end,
    create_card = function(self, card, i)
        SMSN_prepare_prize_bubble(card)
        if not card.ability.smsn_prize_bubble_choices[i] then return end

        G.smsn_pb_pack = SMODS.create_card {
            key = card.ability.smsn_prize_bubble_choices[i],
            area = G.pack_cards,
            skip_materialize = true,
            bypass_discovery_center = true,
            key_append = "smsn_prize_bubble",
        }
        G.smsn_pb_pack.T.w = G.CARD_W * 1.2
        G.smsn_pb_pack.T.h = G.CARD_H * 1.2
        G.smsn_pb_pack.cost = 0
        G.smsn_pb_pack.from_tag = true
        return G.smsn_pb_pack
    end,
}

local function smsn_update_recipe_pack(self, card, dt)
    if not (card and card.ability) then return end
    card.ability.extra = math.min(self.config.extra, math.max(1, #(G.P_CENTER_POOLS.Recipe or {})))
    card.ability.choose = math.min(self.config.choose, card.ability.extra)
end

local function smsn_recipe_pack_loc_vars(self, info_queue, card)
    return {
        vars = {
            card and card.ability and card.ability.choose or self.config.choose,
            card and card.ability and card.ability.extra or self.config.extra,
        },
        key = self.key:gsub("_[12]$", ""),
    }
end

local function smsn_create_recipe_card(self, card, i)
    return {
        set = "Recipe",
        area = G.pack_cards,
        skip_materialize = true,
        soulable = false,
        key_append = "recipe_" .. self.key,
    }
end

SMODS.Booster {
    key = "recipe_normal_1",
    weight = 0.5,
    kind = "Recipe",
    cost = 4,
    atlas = "Booster",
    prefix_config = { atlas = false },
    pos = { x = 0, y = 0 },
    group_key = "k_smsn_recipe_pack",
    config = { extra = 2, choose = 1 },
    update = smsn_update_recipe_pack,
    loc_vars = smsn_recipe_pack_loc_vars,
    draw_hand = false,
    create_card = smsn_create_recipe_card,
}

SMODS.Booster {
    key = "recipe_jumbo",
    weight = 0.25,
    kind = "Recipe",
    cost = 6,
    atlas = "Booster",
    prefix_config = { atlas = false },
    pos = { x = 0, y = 2 },
    group_key = "k_smsn_recipe_pack",
    config = { extra = 4, choose = 1 },
    update = smsn_update_recipe_pack,
    loc_vars = smsn_recipe_pack_loc_vars,
    draw_hand = false,
    create_card = smsn_create_recipe_card,
}

SMODS.Booster {
    key = "recipe_mega",
    weight = 0.1,
    kind = "Recipe",
    cost = 8,
    atlas = "Booster",
    prefix_config = { atlas = false },
    pos = { x = 2, y = 2 },
    group_key = "k_smsn_recipe_pack",
    config = { extra = 5, choose = 2 },
    update = smsn_update_recipe_pack,
    loc_vars = smsn_recipe_pack_loc_vars,
    draw_hand = false,
    create_card = smsn_create_recipe_card,
}
