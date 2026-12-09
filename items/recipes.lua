SMSN_RECIPE_CONFIG = SMSN_RECIPE_CONFIG or { shop_rate = 0.5 }
SMSN_RECIPE_BASE_VALUES = {}

SMODS.ConsumableType {
    key = "Recipe",
    primary_colour = HEX("D98245"),
    secondary_colour = HEX("F2C66D"),
    shop_rate = SMSN_RECIPE_CONFIG.shop_rate,
    collection_rows = { 6, 5 },
}

local function recipe_path(path)
    return type(path) == "table" and path or { path }
end

local function recipe_read(root, path)
    G.smsn_rec_val = root
    for _, key in ipairs(recipe_path(path)) do
        G.smsn_rec_val = G.smsn_rec_val and G.smsn_rec_val[key]
    end
    return G.smsn_rec_val
end

local function recipe_write(root, path, value)
    G.smsn_rec_keys = recipe_path(path)
    G.smsn_rec_parent = root
    for i = 1, #G.smsn_rec_keys - 1 do
        if type(G.smsn_rec_parent[G.smsn_rec_keys[i]]) ~= "table" then
            G.smsn_rec_parent[G.smsn_rec_keys[i]] = {}
        end
        G.smsn_rec_parent = G.smsn_rec_parent[G.smsn_rec_keys[i]]
    end
    G.smsn_rec_parent[G.smsn_rec_keys[#G.smsn_rec_keys]] = value
end

local function recipe_upgrade_id(upgrade, index)
    return upgrade.id or (table.concat(recipe_path(upgrade.center_path or upgrade.target), ".") .. "_" .. index)
end

local function recipe_base_value(recipe_center, upgrade, index)
    G.smsn_rec_uid = recipe_center.key .. ":" .. recipe_upgrade_id(upgrade, index)
    if SMSN_RECIPE_BASE_VALUES[G.smsn_rec_uid] == nil then
        G.smsn_rec_raw = G.P_CENTERS[recipe_center.recipe.enhancement]
            and recipe_read(G.P_CENTERS[recipe_center.recipe.enhancement].config, upgrade.center_path or upgrade.target)
        SMSN_RECIPE_BASE_VALUES[G.smsn_rec_uid] = type(G.smsn_rec_raw) == "number" and G.smsn_rec_raw or upgrade.base or 0
    end
    return SMSN_RECIPE_BASE_VALUES[G.smsn_rec_uid]
end

local function recipe_centers()
    G.smsn_rec_list = {}
    for _, center in ipairs(G.P_CENTER_POOLS.Recipe or {}) do
        if center.recipe and center.recipe.enhancement and center.recipe.upgrades then
            G.smsn_rec_list[#G.smsn_rec_list + 1] = center
        end
    end
    return G.smsn_rec_list
end

function SMSN_get_recipe_level(enhancement_key)
    return G.GAME and G.GAME.smsn_recipe_levels and G.GAME.smsn_recipe_levels[enhancement_key] or 1
end

local function sync_recipe_center(recipe_center)
    if not G.P_CENTERS[recipe_center.recipe.enhancement] then return end
    G.smsn_rec_ledger = G.GAME and G.GAME.smsn_recipe_upgrades and G.GAME.smsn_recipe_upgrades[recipe_center.key] or {}
    for index, upgrade in ipairs(recipe_center.recipe.upgrades) do
        recipe_write(
            G.P_CENTERS[recipe_center.recipe.enhancement].config,
            upgrade.center_path or upgrade.target,
            recipe_base_value(recipe_center, upgrade, index) + (G.smsn_rec_ledger[recipe_upgrade_id(upgrade, index)] or 0)
        )
    end
    if recipe_center.recipe.sync then
        recipe_center.recipe.sync(recipe_center, G.P_CENTERS[recipe_center.recipe.enhancement], G.smsn_rec_ledger)
    end
end

local function reset_recipe_centers()
    for _, recipe_center in ipairs(recipe_centers()) do
        if G.P_CENTERS[recipe_center.recipe.enhancement] then
            for index, upgrade in ipairs(recipe_center.recipe.upgrades) do
                recipe_write(
                    G.P_CENTERS[recipe_center.recipe.enhancement].config,
                    upgrade.center_path or upgrade.target,
                    recipe_base_value(recipe_center, upgrade, index)
                )
            end
        end
    end
end

local function apply_recipe_upgrade(recipe_center, upgrade, index)
    if not G.P_CENTERS[recipe_center.recipe.enhancement] then return false end

    G.GAME.smsn_recipe_upgrades = G.GAME.smsn_recipe_upgrades or {}
    G.GAME.smsn_recipe_upgrades[recipe_center.key] = G.GAME.smsn_recipe_upgrades[recipe_center.key] or {}
    G.GAME.smsn_recipe_upgrades[recipe_center.key][recipe_upgrade_id(upgrade, index)] =
        (G.GAME.smsn_recipe_upgrades[recipe_center.key][recipe_upgrade_id(upgrade, index)] or 0) + upgrade.amount
    sync_recipe_center(recipe_center)

    for _, playing_card in ipairs(G.playing_cards or {}) do
        if playing_card.config and playing_card.config.center
            and playing_card.config.center.key == recipe_center.recipe.enhancement then
            G.smsn_rec_card_val = recipe_read(playing_card.ability, upgrade.card_path or upgrade.center_path or upgrade.target)
            recipe_write(
                playing_card.ability,
                upgrade.card_path or upgrade.center_path or upgrade.target,
                (type(G.smsn_rec_card_val) == "number" and G.smsn_rec_card_val or (upgrade.card_base ~= nil and upgrade.card_base or (upgrade.base or 0))) + upgrade.amount
            )
        end
    end
    return true
end

function SMSN_level_recipe(recipe_center, amount)
    recipe_center = type(recipe_center) == "string" and G.P_CENTERS[recipe_center] or recipe_center
    if not (recipe_center and recipe_center.recipe and G.GAME and G.P_CENTERS[recipe_center.recipe.enhancement]) then
        return false
    end

    G.GAME.smsn_recipe_levels = G.GAME.smsn_recipe_levels or {}
    for _ = 1, (amount or 1) do
        if recipe_center.recipe.random_upgrade then
            G.smsn_rec_chosen = pseudorandom_element(recipe_center.recipe.upgrades, "smsn_recipe_" .. recipe_center.key)
            for index, upgrade in ipairs(recipe_center.recipe.upgrades) do
                if upgrade == G.smsn_rec_chosen then
                    apply_recipe_upgrade(recipe_center, upgrade, index)
                    break
                end
            end
        else
            for index, upgrade in ipairs(recipe_center.recipe.upgrades) do
                apply_recipe_upgrade(recipe_center, upgrade, index)
            end
        end
    end

    G.GAME.smsn_recipe_levels[recipe_center.recipe.enhancement] =
        SMSN_get_recipe_level(recipe_center.recipe.enhancement) + (amount or 1)
    if recipe_center.recipe.level_up then
        recipe_center.recipe.level_up(recipe_center, amount or 1)
    end
    return true
end

function SMSN_level_recipe_enhancement(enhancement_key, amount)
    for _, center in ipairs(recipe_centers()) do
        if center.recipe.enhancement == enhancement_key then
            return SMSN_level_recipe(center, amount)
        end
    end
    return false
end

function SMSN_recipe_loc_vars(self, info_queue)
    if G.P_CENTERS[self.recipe.enhancement] then
        info_queue[#info_queue + 1] = G.P_CENTERS[self.recipe.enhancement]
    end
    G.smsn_rec_vars = { SMSN_get_recipe_level(self.recipe.enhancement) }
    for _, upgrade in ipairs(self.recipe.upgrades) do
        G.smsn_rec_vars[#G.smsn_rec_vars + 1] = upgrade.amount
    end
    return { vars = G.smsn_rec_vars }
end

function SMSN_use_recipe(self, card, area, copier)
    local used_card = copier or card
    local levels = card.ability.extra.levels

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = 0.2,
        func = function()
            if not SMSN_level_recipe(self, levels) then return true end
            play_sound("tarot1")
            used_card:juice_up(0.8, 0.5)
            card_eval_status_text(used_card, "extra", nil, nil, nil, {
                message = localize("k_level_up_ex"),
                colour = G.C.SECONDARY_SET.Enhanced,
            })
            if card.config.center.key == "c_smsn_rambleberry_pie" and SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("rambleberry_pie", true)
            end
            return true
        end,
    }))

    delay(0.6)
    G.E_MANAGER:add_event(Event({
        func = function()
            play_sound("button", 0.9, 0.7)
            return true
        end,
    }))
end

if not SMSN_recipe_hooks_installed then
    SMSN_recipe_hooks_installed = true

    local recipe_init_game_object_ref = Game.init_game_object
    function Game:init_game_object()
        local game = recipe_init_game_object_ref(self)
        game.smsn_recipe_levels = {}
        game.smsn_recipe_upgrades = {}
        for _, center in ipairs(recipe_centers()) do
            game.smsn_recipe_levels[center.recipe.enhancement] = 1
        end
        return game
    end

    local recipe_start_run_ref = Game.start_run
    function Game:start_run(args)
        args = args or {}
        if not args.savetext then reset_recipe_centers() end
        local result = recipe_start_run_ref(self, args)
        for _, recipe_center in ipairs(recipe_centers()) do
            sync_recipe_center(recipe_center)
        end
        return result
    end

    local recipe_delete_run_ref = Game.delete_run
    function Game:delete_run(...)
        reset_recipe_centers()
        return recipe_delete_run_ref(self, ...)
    end
end

function SMSN_register_recipe(definition)
    definition.set = "Recipe"
    definition.atlas = definition.atlas or "camostar_recipies"
    definition.config = definition.config or { extra = { levels = 1 } }
    definition.loc_vars = definition.loc_vars or SMSN_recipe_loc_vars
    definition.can_use = definition.can_use or function(self)
        return not not G.P_CENTERS[self.recipe.enhancement]
    end
    definition.in_pool = definition.in_pool or function(self)
        return not not G.P_CENTERS[self.recipe.enhancement]
    end
    definition.use = definition.use or SMSN_use_recipe
    SMODS.Consumable(definition)
end

SMSN_register_recipe {
    key = "energy_bar",
    attributes = { "enhancements", "modify_card", "chips" },
    pos = { x = 1, y = 0 },
    recipe = {
        enhancement = "m_bonus",
        upgrades = { { center_path = "bonus", card_path = "bonus", amount = 30 } },
    },
}

SMSN_register_recipe {
    key = "secret_sauce",
    attributes = { "enhancements", "modify_card", "mult" },
    pos = { x = 2, y = 0 },
    recipe = {
        enhancement = "m_mult",
        upgrades = { { center_path = "mult", card_path = "mult", amount = 4 } },
    },
}

SMSN_register_recipe {
    key = "everything_seasoning",
    attributes = { "enhancements", "modify_card", "chips", "mult", "xmult", "economy" },
    pos = { x = 2, y = 1 },
    recipe = {
        enhancement = "m_wild",
        random_upgrade = true,
        upgrades = {
            { center_path = "bonus", card_path = "bonus", amount = 30 },
            { center_path = "mult", card_path = "mult", amount = 4 },
            { center_path = "Xmult", card_path = "x_mult", amount = 0.25, base = 1, card_base = 1 },
            { center_path = "p_dollars", card_path = "p_dollars", amount = 1 },
        },
    },
}

SMSN_register_recipe {
    key = "fortune_cookie",
    attributes = { "enhancements", "modify_card", "mult", "economy" },
    pos = { x = 3, y = 0 },
    recipe = {
        enhancement = "m_lucky",
        upgrades = {
            { center_path = "mult", card_path = "mult", amount = 10 },
            { center_path = "p_dollars", card_path = "p_dollars", amount = 10 },
        },
    },
}

SMSN_register_recipe {
    key = "tempered_sugar",
    attributes = { "enhancements", "modify_card", "xmult" },
    pos = { x = 1, y = 1 },
    recipe = {
        enhancement = "m_glass",
        upgrades = { { center_path = "Xmult", card_path = "x_mult", amount = 0.5, base = 1, card_base = 1 } },
    },
}

SMSN_register_recipe {
    key = "skillet_steak",
    attributes = { "enhancements", "modify_card", "xmult" },
    pos = { x = 0, y = 2 },
    recipe = {
        enhancement = "m_steel",
        upgrades = { { center_path = "h_x_mult", card_path = "h_x_mult", amount = 0.25, base = 1, card_base = 1 } },
    },
}

SMSN_register_recipe {
    key = "stone_soup",
    attributes = { "enhancements", "modify_card", "chips" },
    pos = { x = 0, y = 1 },
    recipe = {
        enhancement = "m_stone",
        upgrades = { { center_path = "bonus", card_path = "bonus", amount = 75 } },
    },
}

SMSN_register_recipe {
    key = "golden_custard",
    attributes = { "enhancements", "modify_card", "mult" },
    pos = { x = 3, y = 1 },
    recipe = {
        enhancement = "m_gold",
        upgrades = { { center_path = "h_mult", card_path = "h_mult", amount = 15 } },
    },
}

SMSN_register_recipe {
    key = "shortbread_crumble",
    attributes = { "enhancements", "modify_card" },
    pos = { x = 2, y = 2 },
    recipe = {
        enhancement = "m_smsn_cookie",
        upgrades = { { center_path = { "extra", "uses" }, card_path = { "extra", "uses" }, amount = 2 } },
    },
}

SMSN_register_recipe {
    key = "rambleberry_pie",
    attributes = { "enhancements", "modify_card", "chips", "discard" },
    pos = { x = 1, y = 2 },
    pools = { rambley = true },
    recipe = {
        enhancement = "m_smsn_critter",
        upgrades = {
            {
                center_path = { "extra", "chips_per_discard" },
                card_path = { "extra", "chips_per_discard" },
                amount = 15,
            },
        },
    },
}

SMSN_register_recipe {
    key = "sourdough_starter",
    attributes = { "enhancements", "modify_card", "xmult" },
    pos = { x = 3, y = 2 },
    recipe = {
        enhancement = "m_smsn_sourdough",
        upgrades = { { center_path = { "extra", "xmult" }, card_path = { "extra", "xmult" }, amount = 0.75 } },
    },
}
