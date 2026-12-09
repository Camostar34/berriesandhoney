local shader_paths = {
    honey_swirl = "honey_swirl.fs",
    rambley_promo = "rambley_promo.fs",
    honeycomb = "honeycomb.fs",
    sky = "sky.fs",
}

for key, path in pairs(shader_paths) do
    SMODS.Shader { key = key, path = path }
end

local deck_colours = {
    b_smsn_cuddly = HEX("AF6088"),
    b_smsn_organic = HEX("7956A3"),
    b_smsn_sticky = HEX("B89628"),
    b_smsn_frosted = HEX("5487AB"),
    b_smsn_cellar = HEX("813E58"),
}

local rokuyo_colours = {
    HEX("A45743"), -- Senshou
    HEX("829689"), -- Tomobiki (sage)
    HEX("7B7048"), -- Senbu
    HEX("9E4938"), -- Shakku
    HEX("BD9A54"), -- Taian (ochre)
    HEX("575D4F"), -- Butsumetsu
}

local function smsn_deck_background_colour()
    local deck = G.GAME and G.GAME.selected_back_key
    if deck == "b_smsn_rokuyo" then
        return rokuyo_colours[G.GAME.rokuyo_day or 1]
    end
    return deck_colours[deck]
end

local default_background_active = false
local current_deck_colour
local ease_background_ref = ease_background_colour

function ease_background_colour(args)
    default_background_active = G.STAGE == G.STAGES.RUN
        and args.new_colour == G.C.BLIND.Small
        and not args.special_colour and not args.tertiary_colour

    if default_background_active then
        current_deck_colour = smsn_deck_background_colour() or G.C.BLIND.Small
        args.new_colour = current_deck_colour
    end

    return ease_background_ref(args)
end

SMSN_Colors = {
    honey_live = HEX("ffc800"),
    honey_base = HEX("ff7b00"),
}

local honey_palette = {
    HEX("ffc800"),
    HEX("f7b212"),
    HEX("ffaa00"),
    HEX("ffd000"),
    HEX("ffb300"),
}

function SMSN_update_honey_palette()
    local palette_time = G.TIMERS.REAL / 2.5
    local colour_count = #honey_palette
    local index = math.floor(palette_time) % colour_count + 1
    local next_index = index % colour_count + 1
    local blend = palette_time - math.floor(palette_time)
    for channel = 1, 4 do
        SMSN_Colors.honey_live[channel] = honey_palette[index][channel] * (1 - blend)
            + honey_palette[next_index][channel] * blend
    end
end

function SMSN_refresh_title_background()
    G.SPLASH_BACK:define_draw_steps({
        {
            shader = "smsn_honey_swirl",
            send = {
                { name = "time", ref_table = G.TIMERS, ref_value = "REAL_SHADER" },
                { name = "vort_speed", val = 0.5 },
                { name = "colour_1", ref_table = SMSN_Colors, ref_value = "honey_live" },
                { name = "colour_2", ref_table = SMSN_Colors, ref_value = "honey_base" },
            },
        },
    })
end

local background_layers = {
    {
        shader = "smsn_sky",
        enabled = "smsn_using_berry_bg",
        alpha = "smsn_sky_alpha",
        no_animation_mode = true,
    },
    {
        shader = "smsn_rambley_promo",
        alpha = "smsn_rambley_bg_alpha",
        target = "smsn_rambley_bg_target",
        extra = {
            scroll_time = "smsn_rambley_scroll_time",
            deck_amount = "smsn_rambley_deck_amount",
            blind_intensity = "smsn_blind_background_intensity",
        },
    },
}

function SMSN_refresh_run_background()
    if not G.SPLASH_BACK then return end

    local steps = { {
        shader = "background",
        send = {
            { name = "time", ref_table = G.TIMERS, ref_value = "REAL_SHADER" },
            { name = "spin_time", ref_table = G.TIMERS, ref_value = "BACKGROUND" },
            { name = "colour_1", ref_table = G.C.BACKGROUND, ref_value = "C" },
            { name = "colour_2", ref_table = G.C.BACKGROUND, ref_value = "L" },
            { name = "colour_3", ref_table = G.C.BACKGROUND, ref_value = "D" },
            { name = "contrast", ref_table = G.C.BACKGROUND, ref_value = "contrast" },
            { name = "spin_amount", ref_table = G.ARGS.spin, ref_value = "amount" },
        },
    } }

    G.GAME.smsn_background_time = G.GAME.smsn_background_time or 0
    G.GAME.smsn_rambley_scroll_time = G.GAME.smsn_rambley_scroll_time or 0
    G.GAME.smsn_background_animation_mode = SMSN_background_mode() == "full" and 2 or 1

    if SMSN_background_mode() == "off" then
        G.SPLASH_BACK:define_draw_steps(steps)
        return
    end

    for _, layer in ipairs(background_layers) do
        local active = layer.enabled and G.GAME[layer.enabled]
            or not layer.enabled and ((G.GAME[layer.alpha] or 0) > 0 or G.GAME[layer.target] == 1)
        if active then
            local send = {
                { name = "time", ref_table = G.GAME, ref_value = "smsn_background_time" },
                { name = "bg_alpha", ref_table = G.GAME, ref_value = layer.alpha },
            }
            if not layer.no_animation_mode then
                send[#send + 1] = {
                    name = "animation_mode",
                    ref_table = G.GAME,
                    ref_value = "smsn_background_animation_mode",
                }
            end
            if layer.extra then
                for uniform, game_value in pairs(layer.extra) do
                    send[#send + 1] = { name = uniform, ref_table = G.GAME, ref_value = game_value }
                end
            end
            steps[#steps + 1] = { shader = layer.shader, send = send }
        end
    end

    G.SPLASH_BACK:define_draw_steps(steps)
end

function SMSN_enable_rambley_background()
    G.GAME.smsn_rambley_bg_alpha = G.GAME.smsn_rambley_bg_alpha or 0
    G.GAME.smsn_rambley_bg_target = 1
    G.GAME.smsn_rambley_deck_amount = 1
    G.GAME.smsn_rambley_transition_speed = 1.25
    SMSN_refresh_run_background()
end

function SMSN_set_berry_background()
    G.GAME.smsn_berry_bg_transition = (G.GAME.smsn_berry_bg_transition or 0) + 1
    G.GAME.smsn_restoring_berry_bg = nil
    G.GAME.smsn_sky_alpha = 0
    G.GAME.smsn_using_berry_bg = true
    SMSN_refresh_run_background()

    G.E_MANAGER:add_event(Event({
        trigger = "ease",
        ref_table = G.GAME,
        ref_value = "smsn_sky_alpha",
        ease_to = 1,
        delay = 0.5,
        func = function(t) return t end,
    }))
end

function SMSN_berry_pack_open()
    return G.STATE == G.STATES.TAROT_PACK
        or G.STATE == G.STATES.SMODS_BOOSTER_OPENED
            and SMODS.OPENED_BOOSTER
            and SMODS.OPENED_BOOSTER.config.center.kind == "berry"
end

function SMSN_restore_run_background()
    if not G.GAME.smsn_using_berry_bg or G.GAME.smsn_restoring_berry_bg then return end

    G.GAME.smsn_restoring_berry_bg = true
    G.GAME.smsn_berry_bg_transition = G.GAME.smsn_berry_bg_transition + 1
    local transition = G.GAME.smsn_berry_bg_transition

    G.E_MANAGER:add_event(Event({
        trigger = "ease",
        ref_table = G.GAME,
        ref_value = "smsn_sky_alpha",
        ease_to = 0,
        delay = 0.5,
        func = function(t) return t end,
    }))

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = 0.5,
        func = function()
            if G.GAME.smsn_berry_bg_transition == transition then
                G.GAME.smsn_using_berry_bg = nil
                G.GAME.smsn_restoring_berry_bg = nil
                SMSN_refresh_run_background()
            end
            return true
        end,
    }))
end

local smsn_special_background_splash
local smsn_background_transition_speed = 1 / 3

local function smsn_approach(value, target, amount)
    if value < target then return math.min(target, value + amount) end
    if value > target then return math.max(target, value - amount) end
    return value
end

local function smsn_owns_rambley()
    return next(SMODS.find_card("j_smsn_legendaryrambley")) ~= nil
end

function SMSN_update_run_background(dt)
    if G.STAGE == G.STAGES.RUN then
        if default_background_active then
            local colour = smsn_deck_background_colour() or G.C.BLIND.Small
            if current_deck_colour ~= colour then
                current_deck_colour = colour
                ease_background_ref { new_colour = colour, contrast = 1 }
            end
        end

        local background_mode = SMSN_background_mode()
        local time_scale = background_mode == "reduced" and 0.25 or 1
        local real_time = G.TIMERS.REAL_SHADER or G.TIMERS.REAL
        local previous_real_time = G.GAME.smsn_background_real_time or real_time
        local background_dt = math.max(0, math.min(real_time - previous_real_time, 0.1))
        local motion_dt = background_dt * time_scale
        G.GAME.smsn_background_real_time = real_time
        G.GAME.smsn_background_animation_mode = background_mode == "full" and 2 or 1
        G.GAME.smsn_background_time = (G.GAME.smsn_background_time or 0) + motion_dt

        local selected_back = G.GAME.selected_back.effect.center.key
        local uses_defunct_deck = selected_back == "b_smsn_defunct"
        local owns_park_ticket = G.GAME.used_vouchers.v_smsn_park_ticket
        local owns_rambley = smsn_owns_rambley()

        local rambley_target = (uses_defunct_deck or owns_park_ticket or owns_rambley) and 1 or 0
        local previous_rambley_target = G.GAME.smsn_rambley_bg_target
        local previous_rambley_alpha = G.GAME.smsn_rambley_bg_alpha or 0

        G.GAME.smsn_rambley_bg_target = rambley_target

        G.GAME.smsn_rambley_bg_alpha = uses_defunct_deck and 1 or smsn_approach(
            previous_rambley_alpha,
            rambley_target,
            background_dt * (G.GAME.smsn_rambley_transition_speed or smsn_background_transition_speed)
        )
        if G.GAME.smsn_rambley_bg_alpha == rambley_target then
            G.GAME.smsn_rambley_transition_speed = nil
        end
        G.GAME.smsn_rambley_deck_amount = (uses_defunct_deck or owns_park_ticket) and 1 or 0

        local in_shop = G.shop and not G.shop.REMOVED
        local on_boss = not in_shop and G.GAME.blind and G.GAME.blind.boss
        local blind_center = on_boss and G.GAME.blind.config.blind
        local on_showdown = blind_center and blind_center.boss.showdown
        local blind_target = on_showdown and 1 or (on_boss and 0.6 or 0)

        G.GAME.smsn_blind_background_intensity = smsn_approach(
            G.GAME.smsn_blind_background_intensity or 0,
            blind_target,
            background_dt * smsn_background_transition_speed
        )
        local blind_motion = math.max(0, math.min(G.GAME.smsn_blind_background_intensity, 1))
        G.GAME.smsn_rambley_scroll_time = (G.GAME.smsn_rambley_scroll_time or 0)
            + motion_dt * (0.012 + blind_motion * 0.014)

        local splash_changed = smsn_special_background_splash ~= G.SPLASH_BACK
        local target_changed = previous_rambley_target ~= rambley_target
        local rambley_finished_fading = previous_rambley_alpha > 0 and G.GAME.smsn_rambley_bg_alpha == 0
        if splash_changed or target_changed or rambley_finished_fading then
            SMSN_refresh_run_background()
            smsn_special_background_splash = G.SPLASH_BACK
        end
    end

    if G.GAME and G.GAME.smsn_using_berry_bg and not SMSN_berry_pack_open() then
        SMSN_restore_run_background()
    end
end

local ease_bg_ref = ease_background_colour_blind
function ease_background_colour_blind(state, override_colour)
    if G.GAME and G.GAME.smsn_using_berry_bg and not SMSN_berry_pack_open() then
        SMSN_restore_run_background()
    end
    ease_bg_ref(state, override_colour)
end
