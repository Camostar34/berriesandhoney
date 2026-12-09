-- recycled shit from Bunco and Entropy's credit system

SMSN_MOD_UI = SMSN_MOD_UI or {}
SMSN_MOD_UI.wiki_url = "https://balatromods.miraheze.org/wiki/Berries_and_Honey"

SMSN_MOD_UI.showcase_pools = {
    honey_jokers = {
        "j_smsn_samson",
        "j_smsn_honeyjar",
        "j_smsn_beehive",
        "j_smsn_buttercream",
        "j_smsn_goldenparachute",
    },
    berry_jokers = {
        "j_smsn_airfreshener",
        "j_smsn_strawberrygirl",
        "j_smsn_moobloom",
        "j_smsn_secondhelping",
        "j_smsn_bountifuljoker",
    },
    berry_cards = {
        "c_smsn_strawberry",
        "c_smsn_blueberries",
        "c_smsn_rambleberry",
        "c_smsn_wineberry",
        "c_smsn_miraclefruit",
        "c_smsn_fruitsalad",
    },
    enhancements = {
        "m_smsn_cookie",
        "m_smsn_sourdough",
    },
}

SMSN_AUDIO_CATEGORIES = {
    character_voice = { volume_config = "character_voice_volume" },
    outside_game_music = { enabled_config = "outside_game_music" },
}

if SMODS.current_mod.config.chatty_characters == nil then
    SMODS.current_mod.config.chatty_characters = "normal"
end

function SMSN_config()
    return (SMODS.Mods.SMSN and SMODS.Mods.SMSN.config) or SMODS.current_mod.config
end

function SMSN_audio_enabled(category)
    return not (SMSN_AUDIO_CATEGORIES[category] and SMSN_AUDIO_CATEGORIES[category].enabled_config)
        or SMSN_config()[SMSN_AUDIO_CATEGORIES[category].enabled_config] ~= false
end

function SMSN_audio_volume(category)
    if not (SMSN_AUDIO_CATEGORIES[category] and SMSN_AUDIO_CATEGORIES[category].volume_config) then return 1 end
    return math.max(0, math.min(100, SMSN_config()[SMSN_AUDIO_CATEGORIES[category].volume_config] or 100)) / 100
end

function SMSN_chatty_character_mode()
    return (SMSN_config().chatty_characters == "none" or SMSN_config().chatty_characters == "frequent")
        and SMSN_config().chatty_characters or "normal"
end

function SMSN_chatty_characters_enabled()
    return SMSN_chatty_character_mode() ~= "none"
end

function SMSN_play_sound(key, category, pitch, volume)
    if not SMSN_audio_enabled(category) then return end
    play_sound(key, pitch, (volume or 1) * SMSN_audio_volume(category))
end

function SMSN_silly_descriptions_enabled()
    return SMSN_config().silly_descriptions ~= false
end

function SMSN_reduced_mess_effects_enabled()
    return SMSN_config().reduced_mess_effects == true
end

function SMSN_background_mode()
    return (SMSN_config().animated_backgrounds == "reduced" or SMSN_config().animated_backgrounds == "off")
        and SMSN_config().animated_backgrounds or "full"
end

function SMSN_shitpost_items_enabled()
    if G.GAME and G.GAME.smsn_shitpost_jokers_enabled ~= nil then
        return G.GAME.smsn_shitpost_jokers_enabled
    end
    return SMSN_config().shitpost_jokers ~= false
end

function SMSN_shitpost_jokers_enabled()
    return SMSN_shitpost_items_enabled()
end

if not SMSN_mod_ui_hooks_installed then
    SMSN_mod_ui_hooks_installed = true
    SMSN_VOICE_DEPTH = 0
    SMSN_SPEED_INDEPENDENT_VOICE_DEPTH = 0

    local card_character_say_stuff_ref = Card_Character.say_stuff
    function Card_Character:say_stuff(...)
        if self.smsn_character_voice then SMSN_VOICE_DEPTH = SMSN_VOICE_DEPTH + 1 end
        if self.smsn_voice_ignores_game_speed then
            SMSN_SPEED_INDEPENDENT_VOICE_DEPTH = SMSN_SPEED_INDEPENDENT_VOICE_DEPTH + 1
        end
        G.smsn_say_stuff_ret = card_character_say_stuff_ref(self, ...)
        if self.smsn_character_voice then SMSN_VOICE_DEPTH = SMSN_VOICE_DEPTH - 1 end
        if self.smsn_voice_ignores_game_speed then
            SMSN_SPEED_INDEPENDENT_VOICE_DEPTH = SMSN_SPEED_INDEPENDENT_VOICE_DEPTH - 1
        end
        return G.smsn_say_stuff_ret
    end

    local play_sound_ref = play_sound
    function play_sound(code, pitch, volume, ...)
        if SMSN_VOICE_DEPTH > 0 then
            volume = (volume or 1) * SMSN_audio_volume("character_voice")
        end
        if SMSN_SPEED_INDEPENDENT_VOICE_DEPTH > 0 and pitch then
            pitch = pitch / math.max(G.SPEEDFACTOR or 1, 0.01)
        end
        return play_sound_ref(code, pitch, volume, ...)
    end

    local reset_game_globals_ref = SMODS.current_mod.reset_game_globals
    function SMODS.current_mod.reset_game_globals(run_start)
        if reset_game_globals_ref then reset_game_globals_ref(run_start) end
        if run_start and G.GAME and G.GAME.smsn_shitpost_jokers_enabled == nil then
            G.GAME.smsn_shitpost_jokers_enabled = SMSN_config().shitpost_jokers ~= false
        end
    end

    local add_to_pool_ref = SMODS.add_to_pool
    function SMODS.add_to_pool(center, args)
        if center and center.pools and center.pools.shitpost and not SMSN_shitpost_items_enabled() then
            return false
        end
        return add_to_pool_ref(center, args)
    end

end

local function localized_lines(keys)
    G.smsn_tmp_lines = {}
    for _, key in ipairs(keys or {}) do
        G.smsn_tmp_lines[#G.smsn_tmp_lines + 1] = localize(key)
    end
    return G.smsn_tmp_lines
end

local function runtime_description(name, lines)
    G.smsn_tmp_desc = { name = name or "", text = lines, text_parsed = {} }
    for _, line in ipairs(lines) do
        G.smsn_tmp_parsed_line = loc_parse_string(line)
        for _, part in ipairs(G.smsn_tmp_parsed_line or {}) do
            part.control = part.control or {}
            if not part.control.C then part.control.C = "white" end
        end
        G.smsn_tmp_desc.text_parsed[#G.smsn_tmp_desc.text_parsed + 1] = G.smsn_tmp_parsed_line
    end
    if name and name ~= "" then
        G.smsn_tmp_desc.name_parsed = loc_parse_string(name)
    end
    return G.smsn_tmp_desc
end

local function random_centers(pool, count)
    G.smsn_tmp_avail = {}
    for _, key in ipairs(pool) do
        if G.P_CENTERS[key] then G.smsn_tmp_avail[#G.smsn_tmp_avail + 1] = key end
    end

    G.smsn_tmp_chosen = {}
    for _ = 1, math.min(count, #G.smsn_tmp_avail) do
        G.smsn_tmp_chosen[#G.smsn_tmp_chosen + 1] = table.remove(G.smsn_tmp_avail, math.random(#G.smsn_tmp_avail))
    end
    return G.smsn_tmp_chosen
end

local function make_showcase_card(area, center)
    local card = Card(area.T.x + area.T.w / 2, area.T.y, G.CARD_W, G.CARD_H,
        G.P_CARDS.empty, center, { bypass_discovery_center = true, bypass_discovery_ui = true })
    area:emplace(card)
    card.states.drag.can = false

    card.no_ui = true
    card.states.hover.can = false
    card.states.click.can = false

    card:juice_up(0.2, 0.15)
    return card
end

SMODS.current_mod.description_loc_vars = function()
    return {
        key = "SMSN",
        background_colour = G.C.CLEAR,
        text_colour = G.C.WHITE,
        scale = 1.05,
        shadow = true,
    }
end

G.FUNCS.smsn_wiki_page = function()
    love.system.openURL(SMSN_MOD_UI.wiki_url)
end

SMODS.current_mod.custom_ui = function(mod_nodes)
    G.smsn_showcase_keys = {}
    for _, key in ipairs(random_centers(SMSN_MOD_UI.showcase_pools.honey_jokers, 2)) do G.smsn_showcase_keys[#G.smsn_showcase_keys + 1] = key end
    for _, key in ipairs(random_centers(SMSN_MOD_UI.showcase_pools.berry_jokers, 2)) do G.smsn_showcase_keys[#G.smsn_showcase_keys + 1] = key end
    for _, key in ipairs(random_centers(SMSN_MOD_UI.showcase_pools.berry_cards, 1)) do G.smsn_showcase_keys[#G.smsn_showcase_keys + 1] = key end
    for _, key in ipairs(random_centers(SMSN_MOD_UI.showcase_pools.enhancements, 1)) do G.smsn_showcase_keys[#G.smsn_showcase_keys + 1] = key end

    G.smsn_mod_showcase = CardArea(G.ROOM.T.x + G.ROOM.T.w / 2, G.ROOM.T.h,
        5.4 * G.CARD_W, 0.95 * G.CARD_H,
        { card_limit = #G.smsn_showcase_keys, type = "title", highlight_limit = 0, collection = true })

    for _, key in ipairs(G.smsn_showcase_keys) do make_showcase_card(G.smsn_mod_showcase, G.P_CENTERS[key]) end

    mod_nodes[#mod_nodes + 1] = {
        n = G.UIT.R,
        config = { align = "cm", padding = 0.05, no_fill = true },
        nodes = { { n = G.UIT.O, config = { object = G.smsn_mod_showcase } } },
    }
    mod_nodes[#mod_nodes + 1] = {
        n = G.UIT.R,
        config = { align = "cm", padding = 0.05 },
        nodes = {
            UIBox_button({
                colour = G.C.RED,
                button = "smsn_wiki_page",
                label = { localize("b_smsn_wiki_page") },
                minw = 4.75,
            }),
        },
    }
end

local function styled_info_row(info_keys, localization_key, max_width)
    G.localization.descriptions.Other[localization_key] = runtime_description("", localized_lines(info_keys))
    G.smsn_tmp_desc_nodes = {}
    localize({
        type = "descriptions",
        set = "Other",
        key = localization_key,
        nodes = G.smsn_tmp_desc_nodes,
        vars = {},
    })

    return {
        n = G.UIT.R,
        config = { align = "cm", padding = 0.03 },
        nodes = { desc_from_rows(G.smsn_tmp_desc_nodes, true, max_width or 4.62) },
    }
end

local function toggle_panel(label_key, info_keys, ref_value, panel_w)
    return {
        n = G.UIT.R,
        config = {
            align = "cm", r = 0.1, emboss = 0.08, outline = 1,
            padding = 0.1, minw = panel_w or 5.05, minh = 2.15,
        },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cm" },
                nodes = {
                    create_toggle({
                        label = localize(label_key),
                        label_scale = 0.4,
                        w = 3.45,
                        ref_table = SMSN_config(),
                        ref_value = ref_value,
                        callback = function() SMODS.save_mod_config(SMODS.Mods.SMSN or SMODS.current_mod) end,
                    }),
                    styled_info_row(info_keys, "smsn_ui_" .. ref_value),
                },
            },
        },
    }
end

G.FUNCS.smsn_save_config = function()
    SMODS.save_mod_config(SMODS.Mods.SMSN or SMODS.current_mod)
end

G.FUNCS.smsn_change_animated_backgrounds = function(args)
    SMSN_config().animated_backgrounds = ({ "full", "reduced", "off" })[args.to_key] or "full"
    G.FUNCS.smsn_save_config()
    if G and G.STAGES and G.STAGE == G.STAGES.RUN then
        if SMSN_refresh_run_background then SMSN_refresh_run_background() end
    elseif SMSN_refresh_title_background then
        SMSN_refresh_title_background()
    end
end

G.FUNCS.smsn_change_chatty_characters = function(args)
    SMSN_config().chatty_characters = ({ "none", "normal", "frequent" })[args.to_key] or "normal"
    G.FUNCS.smsn_save_config()
end

local function cycle_control(label_key, option_keys, current_option, callback_name, cycle_w, info_keys, info_id)
    G.smsn_tmp_opts = {}
    for _, key in ipairs(option_keys) do G.smsn_tmp_opts[#G.smsn_tmp_opts + 1] = localize(key) end
    return {
        n = G.UIT.C,
        config = { align = "cm", padding = 0.04 },
        nodes = {
            create_option_cycle({
                label = localize(label_key),
                options = G.smsn_tmp_opts,
                current_option = current_option,
                opt_callback = callback_name,
                w = cycle_w,
                scale = 0.7,
            }),
            styled_info_row(info_keys, info_id),
        },
    }
end

local function config_grid_cell(panel)
    return {
        n = G.UIT.C,
        config = { align = "cm", minw = 5.25, minh = 2.25, padding = 0.05 },
        nodes = panel and { panel } or { { n = G.UIT.B, config = { w = 5.05, h = 2.15 } } },
    }
end

local function config_tab()
    return {
        n = G.UIT.ROOT,
        config = { r = 0.1, minw = 10.3, align = "tm", padding = 0.15, colour = G.C.BLACK },
        nodes = {
            {
                n = G.UIT.R,
                config = { align = "cm" },
                nodes = {
                    config_grid_cell(toggle_panel("k_smsn_shitpost_items", {
                        "k_smsn_shitpost_items_desc_1", "k_smsn_shitpost_items_desc_2", "k_smsn_shitpost_items_desc_3",
                    }, "shitpost_jokers")),
                    config_grid_cell(toggle_panel("k_smsn_silly_descriptions", {
                        "k_smsn_silly_descriptions_desc_1", "k_smsn_silly_descriptions_desc_2", "k_smsn_silly_descriptions_desc_3",
                    }, "silly_descriptions")),
                },
            },
            {
                n = G.UIT.R,
                config = { align = "cm" },
                nodes = {
                    config_grid_cell(toggle_panel("k_smsn_reduced_mess_effects", {
                        "k_smsn_reduced_mess_effects_desc_1", "k_smsn_reduced_mess_effects_desc_2",
                    }, "reduced_mess_effects")),
                    config_grid_cell({
                        n = G.UIT.R,
                        config = { align = "cm", r = 0.1, emboss = 0.08, outline = 1, padding = 0.1, minw = 5.05, minh = 2.15 },
                        nodes = {
                            cycle_control(
                                "k_smsn_animated_backgrounds",
                                { "k_smsn_background_full", "k_smsn_background_reduced", "k_smsn_background_off" },
                                SMSN_background_mode() == "reduced" and 2 or (SMSN_background_mode() == "off" and 3 or 1),
                                "smsn_change_animated_backgrounds", 3.55,
                                { "k_smsn_animated_backgrounds_desc_1", "k_smsn_animated_backgrounds_desc_2", "k_smsn_animated_backgrounds_desc_3" },
                                "smsn_ui_animated_backgrounds"
                            ),
                        },
                    }),
                },
            },
        },
    }
end

local function audio_tab()
    return {
        n = G.UIT.ROOT,
        config = { r = 0.1, minw = 8.4, align = "tm", padding = 0.15, colour = G.C.BLACK },
        nodes = {
            {
                n = G.UIT.R,
                config = { align = "cm", r = 0.1, emboss = 0.08, outline = 1, padding = 0.1, minw = 8.1, minh = 1.7 },
                nodes = {
                    {
                        n = G.UIT.C,
                        config = { align = "cm" },
                        nodes = {
                            create_slider({
                                label = localize("k_smsn_character_voice_volume"),
                                w = 5, h = 0.4,
                                ref_table = SMSN_config(), ref_value = "character_voice_volume",
                                min = 0, max = 100, callback = "smsn_save_config",
                            }),
                            styled_info_row({
                                "k_smsn_character_voice_desc_1", "k_smsn_character_voice_desc_2",
                            }, "smsn_ui_character_voice_volume"),
                        },
                    },
                },
            },
            {
                n = G.UIT.R,
                config = { align = "cm", r = 0.1, emboss = 0.08, outline = 1, padding = 0.1, minw = 8.1, minh = 1.65 },
                nodes = {
                    cycle_control(
                        "k_smsn_chatty_characters",
                        { "k_smsn_chatty_none", "k_smsn_chatty_normal", "k_smsn_chatty_frequent" },
                        SMSN_chatty_character_mode() == "none" and 1 or (SMSN_chatty_character_mode() == "frequent" and 3 or 2),
                        "smsn_change_chatty_characters", 4.2,
                        { "k_smsn_chatty_characters_desc_1", "k_smsn_chatty_characters_desc_2" },
                        "smsn_ui_chatty_characters"
                    ),
                },
            },
            toggle_panel("k_smsn_outside_game_music", {
                "k_smsn_outside_game_music_desc_1", "k_smsn_outside_game_music_desc_2",
            }, "outside_game_music", 8.1),
            toggle_panel("k_smsn_dancing_cards", {
                "k_smsn_dancing_cards_desc_1", "k_smsn_dancing_cards_desc_2",
            }, "dancing_cards", 8.1),
        },
    }
end

SMODS.current_mod.extra_tabs = function()
    return {
        { label = localize("b_config"), tab_definition_function = config_tab },
        { label = localize("b_set_audio"), tab_definition_function = audio_tab },
    }
end
