local modname = "berries and honey"
local playercount = 1000000000000000
local bugs = nil
local gameplay = "fun"
local art = "really good"
local lag = false
local will_get_roffle_video = true
local jokeramount = "a lot"
local balance_decisions = "smart and very good"

Samson = {}
assert(SMODS.load_file("src/loading.lua"))()(Samson)
assert(SMODS.load_file("src/music_loops.lua"))()

SMODS.current_mod.optional_features = function()
    return {
        object_weights = true,
    }
end

Samson.load_table {
    src = { "atlas", "pool", "load_orders" },
    ui = { "$lua" },
    items = {
        "item", "scoring", "shadowconsumables", "locoroco", "berries", "recipes", "seals", "tags", "boosters",
        "blinds", "globals", "vouchers", "centers", "editions", "pokerhands", "planets", "sounds",
        "achievements", "unlocks", "challenges",
    },
}

SMODS.Shader {
    key = "tooltip_symbols",
    path = "tooltip_symbols.fs",
    send_vars = function(element)
        return {
            symbol_sheet = G.ASSET_ATLAS.smsn_tooltip_symbols.image,
            symbol_index = element.config.smsn_tooltip_symbol,
        }
    end,
}

SMSN_RAMBLEY_TOOLTIP_KEYS = {
    c_smsn_rambleberry = true,
    c_smsn_rebrand = true,
    c_smsn_indigo_orbit = true,
    tag_smsn_souvenir = true,
    v_smsn_park_ticket = true,
    v_smsn_season_pass = true,
    sleeve_smsn_defunctsleeve = true,
    e_smsn_rambunctious = true,
    bl_smsn_ringtail = true,
}

assert(SMODS.load_file("src/backgrounds.lua"))()
assert(SMODS.load_file("src/dancing_cards.lua"))()

SMSN_RARE_JOKER_DESCRIPTIONS = {
    j_smsn_sappy = "j_smsn_sappy_rare",
    j_smsn_astro = "j_smsn_astro_rare",
    j_smsn_vega = "j_smsn_vega_rare",
    j_smsn_ruby = "j_smsn_ruby_rare",
}

function SMSN_rare_joker_loc_vars(card)
    if not (card and card.smsn_rare_description_key
        and SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled()) then
        return nil
    end
    return { key = card.smsn_rare_description_key }
end

assert(SMODS.load_file("src/inquisition.lua"))()
assert(SMODS.load_file("src/runtime_events.lua"))()

if CardSleeves then
    assert(SMODS.load_file("crossmod/sleeves.lua"))()
end

if JokerDisplay then
    assert(SMODS.load_file("crossmod/jokerdisplay.lua"))()
end

for _, v in pairs({ "nflame", "starspace" }) do
    if next(SMODS.find_mod(v)) then
        assert(SMODS.load_file("crossmod/" .. v .. ".lua"))()
    end
end

SMODS.current_mod.menu_cards = function()
    return {
        key = "j_smsn_samson",
        no_edition = true,
    }
end

-- Game Over Character Overrides
G.SMSN_GAMEOVER_CHARS = {
    {
        id = "samson",
        get_center = function() return G.P_CENTERS.j_smsn_samson end,
        triggers = { "j_smsn_samson", "j_smsn_honeyjar", "j_smsn_secretsamson", "j_smsn_rivalssamson" },
        quips = { loss = 2, win = 3, endless = 2 },
    },
    {
        id = "emmy",
        get_center = function() return G.P_CENTERS.j_smsn_emmy end,
        triggers = { "j_smsn_emmy", "j_smsn_memory", "j_smsn_rivalsemmy", "j_smsn_secondhelping" },
        quips = { loss = 2, win = 2, endless = 1 },
    },
    {
        id = "rambley",
        get_center = function() return G.P_CENTERS.j_smsn_legendaryrambley end,
        triggers = { "j_smsn_commonrambley", "j_smsn_uncommonrambley", "j_smsn_rarerambley", "j_smsn_rambleydumpy", "j_smsn_legendaryrambley" },
        quips = { loss = 4, win = 3, endless = 3 },
    },
    {
        id = "hercule",
        get_center = function() return G.P_CENTERS.j_smsn_hercule end,
        triggers = { "j_smsn_hercule", "j_smsn_rivalshercule" },
        quips = { loss = 4, win = 3, endless = 3 },
    },
    {
        id = "mycom",
        get_center = function() return G.P_CENTERS.j_smsn_mycom end,
        triggers = { "j_smsn_mycom" },
        quips = { loss = 1, win = 1, endless = 2 },
    },
}

function SMSN_get_gameover_char_data()
    if not (G.SMSN_GAMEOVER_CHARS and G.jokers and G.jokers.cards) then
        return nil
    end

    for _, char_data in ipairs(G.SMSN_GAMEOVER_CHARS) do
        for _, card in ipairs(G.jokers.cards) do
            if card.config and card.config.center then
                for _, trigger in ipairs(char_data.triggers) do
                    if card.config.center.key == trigger then
                        return char_data
                    end
                end
            end
        end
    end
    return nil
end

function SMSN_roll_gameover_quip(char_data, state)
    if not char_data.quips[state] or char_data.quips[state] < 1 then
        return 1
    end

    G.smsn_go_quip_num = math.random(1, char_data.quips[state])
    if G.GAME
        and char_data.quips[state] > 1
        and G.GAME.smsn_last_gameover_char == char_data.id
        and G.GAME.smsn_last_gameover_state == state
        and G.GAME.smsn_last_gameover_quip == G.smsn_go_quip_num then
        G.smsn_go_quip_num = (G.smsn_go_quip_num % char_data.quips[state]) + 1
    end

    if G.GAME then
        G.GAME.smsn_last_gameover_char = char_data.id
        G.GAME.smsn_last_gameover_state = state
        G.GAME.smsn_last_gameover_quip = G.smsn_go_quip_num
    end
    return G.smsn_go_quip_num
end

function SMSN_build_gameover_data(is_win)
    G.smsn_go_char = SMSN_get_gameover_char_data()
    if not G.smsn_go_char then return nil end
    G.smsn_go_state = not is_win and "loss"
        or (G.GAME.round_resets.ante > G.GAME.win_ante and "endless" or "win")

    return {
        char_data = G.smsn_go_char,
        state = G.smsn_go_state,
        speech_key = "smsn_" .. G.smsn_go_char.id .. "_" .. G.smsn_go_state .. "_" .. SMSN_roll_gameover_quip(G.smsn_go_char, G.smsn_go_state),
    }
end

function SMSN_apply_gameover_character(is_win)
    local data = SMSN_build_gameover_data(is_win)
    if not data then return false end

    local character = Card_Character({
        x = 0,
        y = 5,
        center = data.char_data.get_center(),
    })
    character.smsn_character_voice = true

    local spot = G.OVERLAY_MENU:get_UIE_by_ID("jimbo_spot")
    spot.config.object:remove()
    spot.config.object = character
    character.ui_object_updated = true
    character:add_speech_bubble(data.speech_key, nil, { quip = true })
    character:say_stuff(5)

    if is_win and G.F_JAN_CTA then
        G.E_MANAGER:add_event(Event({
            func = function()
                character:add_button(localize("b_wishlist"), "wishlist_steam", G.C.DARK_EDITION, nil, true, 1.6)
                return true
            end,
        }))
    end
    return true
end

-- Credit Badges
SMSN_Credits = {
    contributors = {
        sappy = "Candycanearter07 / etherware",
        ghost = "GhostSalt",
        rambley = "UniqueGeese",
        vega = "vega_the_avali",
        kirko = "Kirko",
        ruby = "lord_ruby / crimsonseraphim",
    },
}

function SMSN_Credits.get_lines(obj)
    G.smsn_cred_strings = {}
    if not obj.credits then return G.smsn_cred_strings end

    for _, role in ipairs({ "art", "idea", "code", "character" }) do
        if obj.credits[role] then
            G.smsn_cred_authors = type(obj.credits[role]) == "table" and obj.credits[role] or { obj.credits[role] }
            G.smsn_cred_display = {}
            for i, author in ipairs(G.smsn_cred_authors) do
                G.smsn_cred_display[i] = SMSN_Credits.contributors[author] or author
            end
            G.smsn_cred_loc = localize({
                type = "variable",
                key = "a_" .. role,
                vars = { table.concat(G.smsn_cred_display, " / ") },
            })
            if type(G.smsn_cred_loc) == "table" and type(G.smsn_cred_loc[1]) == "string" and G.smsn_cred_loc[1] ~= "" then
                G.smsn_cred_strings[#G.smsn_cred_strings + 1] = G.smsn_cred_loc[1]
            end
        end
    end
    return G.smsn_cred_strings
end

local function calc_badge_scale_fac(text)
    G.smsn_badge_font = G.LANG.font
    G.smsn_badge_max_w = 2 - 2 * 0.05 - 4 * 0.03 * 0.9 - 2 * 0.03
    G.smsn_badge_calced_w = 0
    for _, c in utf8.chars(text) do
        G.smsn_badge_calced_w = G.smsn_badge_calced_w
            + (G.smsn_badge_font.FONT:getWidth(c) * (0.33 * 0.9) * G.TILESCALE * G.smsn_badge_font.FONTSCALE
            + 2.7 * G.TILESCALE * G.smsn_badge_font.FONTSCALE) / (G.TILESIZE * G.TILESCALE)
    end
    return G.smsn_badge_calced_w > G.smsn_badge_max_w and G.smsn_badge_max_w / G.smsn_badge_calced_w or 1
end

-- Core Hooks (guarded against reload stacking)
if not SMSN_main_hooks_installed then
    SMSN_main_hooks_installed = true

    local card_h_popup_ref = G.UIDEF.card_h_popup
    function G.UIDEF.card_h_popup(card)
        G.smsn_popup = card_h_popup_ref(card)
        G.smsn_popup_center = card.config and (card.config.center or card.config.tag or card.config)
        G.smsn_symbol_idx = nil

        if G.smsn_popup_center and G.smsn_popup_center.key == "j_smsn_ruby" then
            G.smsn_symbol_idx = 0
        elseif G.smsn_popup_center and ((G.smsn_popup_center.pools and G.smsn_popup_center.pools.rambley)
            or SMSN_RAMBLEY_TOOLTIP_KEYS[G.smsn_popup_center.key]) then
            G.smsn_symbol_idx = 1
        end

        if G.smsn_symbol_idx and G.smsn_popup and G.smsn_popup.nodes and G.smsn_popup.nodes[1]
            and G.smsn_popup.nodes[1].nodes and G.smsn_popup.nodes[1].nodes[1]
            and G.smsn_popup.nodes[1].nodes[1].nodes and G.smsn_popup.nodes[1].nodes[1].nodes[1] then
            G.smsn_popup.nodes[1].nodes[1].nodes[1].config.shader = "smsn_tooltip_symbols"
            G.smsn_popup.nodes[1].nodes[1].nodes[1].config.smsn_tooltip_symbol = G.smsn_symbol_idx
        end

        return G.smsn_popup
    end

    local rare_description_hover_ref = Card.hover
    function Card:hover()
        if not self.smsn_rare_description_checked then
            self.smsn_rare_description_checked = true
            self.smsn_rare_description_key = nil

            G.smsn_rare_desc_key = self.config and self.config.center
                and SMSN_RARE_JOKER_DESCRIPTIONS[self.config.center.key]
            if G.smsn_rare_desc_key and SMSN_silly_descriptions_enabled and SMSN_silly_descriptions_enabled()
                and ((love and love.math and love.math.random or math.random)(1000) == 1) then
                self.smsn_rare_description_key = G.smsn_rare_desc_key
            end
        end
        return rare_description_hover_ref(self)
    end

    local rare_description_stop_hover_ref = Card.stop_hover
    function Card:stop_hover()
        G.smsn_stop_hover_ret = rare_description_stop_hover_ref(self)
        self.smsn_rare_description_checked = nil
        self.smsn_rare_description_key = nil
        return G.smsn_stop_hover_ret
    end

    local ref_update = Game.update
    function Game:update(dt)
        ref_update(self, dt)
        if SMSN_update_run_background then SMSN_update_run_background(dt) end
        if SMSN_update_title_splash then SMSN_update_title_splash() end
        if SMSN_update_honey_palette then SMSN_update_honey_palette() end
        if SMSN_update_music_beat then SMSN_update_music_beat() end
        if SMSN_update_inquisition then SMSN_update_inquisition(dt) end
        if SMSN_update_berry_tutorial then SMSN_update_berry_tutorial() end
        if SMSN_update_rambley_companion then SMSN_update_rambley_companion(dt) end
        if SMSN_update_runtime_events then SMSN_update_runtime_events(dt) end
    end

    local oldfunc = Game.main_menu
    Game.main_menu = function(change_context)
        G.smsn_menu_ret = oldfunc(change_context)
        SMSN_refresh_title_background()
        if SMSN_create_title_splash then SMSN_create_title_splash() end
        return G.smsn_menu_ret
    end

    local create_mod_badges_ref = SMODS.create_mod_badges
    ---@diagnostic disable-next-line: duplicate-set-field
    function SMODS.create_mod_badges(obj, badges)
        create_mod_badges_ref(obj, badges)
        if not obj or not obj.credits then return end

        G.smsn_badge_strings = SMSN_Credits.get_lines(obj)
        if #G.smsn_badge_strings == 0 then return end

        G.smsn_badge_bg = HEX("FF0000")
        G.smsn_badge_fg = G.C.WHITE
        if obj.original_mod and SMODS.Mods[obj.original_mod.id] then
            G.smsn_badge_bg = SMODS.Mods[obj.original_mod.id].badge_colour or G.smsn_badge_bg
            G.smsn_badge_fg = SMODS.Mods[obj.original_mod.id].badge_text_colour or G.smsn_badge_fg
        end

        G.smsn_badge_min_scale = 1
        G.smsn_badge_ct = {}
        for i = 1, #G.smsn_badge_strings do
            G.smsn_badge_min_scale = math.min(G.smsn_badge_min_scale, calc_badge_scale_fac(G.smsn_badge_strings[i]))
            G.smsn_badge_ct[i] = { string = G.smsn_badge_strings[i] }
        end

        badges[#badges + 1] = {
            n = G.UIT.R,
            config = { align = "cm" },
            nodes = { {
                n = G.UIT.R,
                config = {
                    align = "cm",
                    colour = G.smsn_badge_bg,
                    r = 0.1,
                    minw = 2 / G.smsn_badge_min_scale,
                    minh = 0.36,
                    emboss = 0.05,
                    padding = 0.03 * 0.9,
                },
                nodes = {
                    { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                    {
                        n = G.UIT.O,
                        config = {
                            object = DynaText({
                                string = G.smsn_badge_ct,
                                colours = { G.smsn_badge_fg },
                                silent = true,
                                float = true,
                                shadow = true,
                                offset_y = -0.03,
                                spacing = 1,
                                scale = 0.33 * 0.9,
                            }),
                        },
                    },
                    { n = G.UIT.B, config = { h = 0.1, w = 0.03 } },
                },
            } },
        }
    end
end

return SMSN_Credits
