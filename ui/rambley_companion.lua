SMSN_RAMBLEY_CONFIG = {
    settle_delay = 0.28,
    peek_duration = 4.7,
    slide_duration = 4.4,
    exit_duration = 0.75,
    cooldown_frequent = { min = 3, range = 5 },
    cooldown_normal = { min = 7, range = 13 },
}

SMSN_RAMBLEY_RUNTIME = {
    cooldown = 0,
    pending = nil,
    active = nil,
    character = nil,
    was_enabled = false,
}

-- Each event defines its trigger chance, line count (or explicit line keys), and voice pool.
-- Optional `line_voices` overrides the event's default voice pool for specific lines.
SMSN_RAMBLEY_EVENTS = {
    runtime_r1 = {
        chance = 1, ignore_cooldown = true, silent = true,
        lines = { "smsn_rambley_companion_empty" },
    },
    introduction = {
        chance = 1, count = 1, prefix = "smsn_rambley_companion_introduction", single = true,
        voices = { "rambley_introduction" },
    },
    shop = {
        chance = 0.45, count = 3,
        voices = { "rambley_hithere", "rambley_welllookatthat", "rambley_imrambley" },
    },
    buy_rambleberry = {
        chance = 0.95, peek = true, count = 3, prefix = "smsn_rambley_companion_buy",
        voices = { "rambley_rambleberriesfavorite", "rambley_wheredyougetthat", "rambley_congrats", "rambley_dontilookadorable" },
    },
    joker_buy = {
        chance = 1, peek = true, ignore_cooldown = true, count = 8,
        voices = { "rambley_hithere", "rambley_imrambley", "rambley_dontilookadorable", "rambley_congrats", "rambley_hooraygreatwork", "rambley_welllookatthat" },
    },
    legendary_buy = {
        chance = 1, peek = true, ignore_cooldown = true, count = 4,
        voices = { "rambley_welllookatthat", "rambley_congrats", "rambley_hooraygreatwork", "rambley_dontilookadorable", "rambley_hereyagobuddy" },
    },
    use_rambleberry = {
        chance = 0.85, peek = true, count = 3, prefix = "smsn_rambley_companion_use",
        voices = { "rambley_hereyagobuddy", "rambley_hooraygreatwork", "rambley_welllookatthat", "rambley_dontilookadorable", "rambley_congrats" },
    },
    rambleberry_pie = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_rambleberriesfavorite", "rambley_welllookatthat" },
    },
    common_rambley = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_imrambley", "rambley_hooraygreatwork" },
    },
    uncommon_rambley = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_hereyagobuddy", "rambley_congrats" },
    },
    rare_rambley = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_welllookatthat", "rambley_rambleberriesfavorite" },
    },
    dumpy_value = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_dontilookadorable", "rambley_heybuddyconcerned" },
    },
    booster = {
        chance = 0.45, count = 3,
        voices = { "rambley_welllookatthat", "rambley_dontilookadorable", "rambley_hereyagobuddy", "rambley_hithere" },
    },
    boss = {
        chance = 0.8, count = 3,
        voices = { "rambley_uhoh", "rambley_heybuddyconcerned", "rambley_hereyagobuddy" },
    },
    skip = {
        chance = 1, peek = true, ignore_cooldown = true, count = 3,
        voices = { "rambley_hereyagobuddy", "rambley_hooraygreatwork" },
    },
    boss_win = {
        chance = 1, peek = true, count = 3,
        voices = { "rambley_congrats", "rambley_hooraygreatwork", "rambley_hereyagobuddy" },
    },
    ringtail = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_welllookatthat", "rambley_imrambley", "rambley_uhoh", "rambley_heybuddyconcerned" },
        line_voices = {
            smsn_rambley_companion_ringtail_1 = { "rambley_welllookatthat", "rambley_imrambley" },
            smsn_rambley_companion_ringtail_2 = { "rambley_uhoh", "rambley_heybuddyconcerned" },
        },
    },
    ringtail_win = {
        chance = 1, peek = true, ignore_cooldown = true, count = 2,
        voices = { "rambley_congrats", "rambley_hooraygreatwork" },
    },
    special = {
        chance = 0.22, count = 4,
        voices = { "rambley_hithere", "rambley_imrambley", "rambley_welllookatthat", "rambley_heybuddyconcerned", "rambley_hereyagobuddy" },
        line_voices = {
            smsn_rambley_companion_special_4 = { "rambley_heybuddyconcerned", "rambley_hereyagobuddy" },
        },
    },
    hand = {
        chance = 0.16, count = 4,
        voices = { "rambley_hereyagobuddy", "rambley_hooraygreatwork" },
    },
    discard = {
        chance = 0.14, count = 5,
        voices = { "rambley_welllookatthat", "rambley_hithere" },
    },
    select = {
        chance = 0.035, count = 4,
        voices = { "rambley_welllookatthat", "rambley_dontilookadorable" },
    },
    fire = {
        chance = 0.7, peek = true, count = 4,
        voices = { "rambley_hooraygreatwork", "rambley_congrats" },
    },
    voucher = {
        chance = 0.75, count = 4,
        voices = { "rambley_welllookatthat", "rambley_congrats" },
    },
    least_played = {
        chance = 0.55, count = 4,
        voices = { "rambley_welllookatthat", "rambley_hereyagobuddy" },
    },
    one_hand = {
        chance = 1, peek = true, ignore_cooldown = true, count = 4,
        voices = { "rambley_congrats", "rambley_hooraygreatwork" },
    },
    no_discards = {
        chance = 1, ignore_cooldown = true, count = 4,
        voices = { "rambley_uhoh", "rambley_heybuddyconcerned" },
    },
    destroy = {
        chance = 0.45, count = 4,
        voices = { "rambley_uhoh", "rambley_welllookatthat" },
    },
    sell = {
        chance = 0.4, count = 4,
        voices = { "rambley_heybuddyconcerned", "rambley_hithere" },
    },
    rambley_sell = {
        chance = 1, ignore_cooldown = true, count = 5,
        voices = { "rambley_heybuddyconcerned", "rambley_uhoh" },
    },
    season_pass = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_congrats", "rambley_hooraygreatwork" },
    },
    ticket_legendary = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_hithere", "rambley_imrambley" },
    },
    picnic_rambleberry = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_rambleberriesfavorite", "rambley_wheredyougetthat" },
    },
    negative_rambleberry = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_welllookatthat", "rambley_dontilookadorable" },
    },
    three_rambleberries = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_rambleberriesfavorite", "rambley_congrats" },
    },
    railroad = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_hooraygreatwork", "rambley_hereyagobuddy" },
    },
    dumpy_save = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_uhoh", "rambley_hereyagobuddy" },
    },
    legendary_sell = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_hithere", "rambley_imrambley" },
    },
    two_rambleys = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_imrambley", "rambley_dontilookadorable" },
    },
    defunct_face = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_hithere", "rambley_welllookatthat" },
    },
    bee_bear = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_wheredyougetthat" },
    },
    vintage_berry = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_rambleberriesfavorite", "rambley_congrats" },
    },
    pooh_explode = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_heybuddyconcerned" },
    },
    instant_sell = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_heybuddyconcerned" },
    },
    broke = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_hithere" },
    },
    reroll_10 = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_heybuddyconcerned", "rambley_wheredyougetthat" },
    },
    exact_score = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_congrats", "rambley_hooraygreatwork" },
    },
    last_hand_win = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_congrats" },
    },
    parachute = {
        chance = 1, ignore_cooldown = true, count = 1,
        voices = { "rambley_uhoh", "rambley_hooraygreatwork" },
    },
    souvenir = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_rambleberriesfavorite", "rambley_hereyagobuddy" },
    },
    rebrand = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_congrats", "rambley_hooraygreatwork" },
    },
    indigo_orbit = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_welllookatthat", "rambley_congrats" },
    },
    critter_cuff = {
        chance = 1, ignore_cooldown = true, count = 2,
        voices = { "rambley_dontilookadorable", "rambley_welllookatthat" },
    },
}

-- Expand shorthand `count` definitions into explicit localization key arrays once on load
for event_key, def in pairs(SMSN_RAMBLEY_EVENTS) do
    if not def.lines then
        def.lines = {}
        local base = def.prefix or ("smsn_rambley_companion_" .. event_key)
        if def.single then
            def.lines[1] = base
        else
            for i = 1, (def.count or 1) do
                def.lines[i] = base .. "_" .. i
            end
        end
    end
end

local function rambley_is_enabled()
    return G.STAGE == G.STAGES.RUN and G.GAME.used_vouchers
        and G.GAME.used_vouchers.v_smsn_park_ticket
        and (G.GAME.smsn_runtime_r1_active or SMSN_chatty_characters_enabled())
end

local function rambley_roll(label)
    G.GAME.smsn_rambley_companion_roll = (G.GAME.smsn_rambley_companion_roll or 0) + 1
    return pseudorandom("smsn_rambley_companion_" .. label .. "_"
        .. tostring(G.GAME.smsn_rambley_companion_roll))
end

local function clear_rambley_character()
    if SMSN_RAMBLEY_RUNTIME.character then
        SMSN_RAMBLEY_RUNTIME.character:remove()
    end
    SMSN_RAMBLEY_RUNTIME.character = nil
    SMSN_RAMBLEY_RUNTIME.active = nil
end

local function reset_rambley_runtime()
    clear_rambley_character()
    SMSN_RAMBLEY_RUNTIME.cooldown = 0
    SMSN_RAMBLEY_RUNTIME.pending = nil
end

local function pick_rambley_line(event_key, def)
    local available = {}
    for _, key in ipairs(def.lines) do
        if key ~= G.GAME.smsn_rambley_companion_last_line then
            available[#available + 1] = key
        end
    end
    if #available == 0 then available = def.lines end

    local picked = available[math.min(math.floor(rambley_roll(event_key .. "_line") * #available) + 1, #available)]
    G.GAME.smsn_rambley_companion_last_line = picked
    return picked
end

local function pick_rambley_voice(event_key, def, line)
    local voices = (def.line_voices and def.line_voices[line]) or def.voices
    if not voices or #voices == 0 then return nil end
    return voices[math.min(math.floor(rambley_roll(event_key .. "_voice") * #voices) + 1, #voices)]
end

function SMSN_rambley_companion_event(event_key, force)
    if not rambley_is_enabled() then return end
    if (G.GAME.smsn_runtime_r1_active or G.GAME.smsn_runtime_r1_mute)
        and event_key ~= "runtime_r1" then return end

    local def = SMSN_RAMBLEY_EVENTS[event_key]
    if not def then return end
    if SMSN_RAMBLEY_RUNTIME.cooldown > 0 and not force and not def.ignore_cooldown then return end
    if not force and rambley_roll(event_key .. "_chance") > def.chance then return end
    if (SMSN_RAMBLEY_RUNTIME.active or SMSN_RAMBLEY_RUNTIME.pending) and not force then return end

    if force then clear_rambley_character() end

    local line = pick_rambley_line(event_key, def)
    SMSN_RAMBLEY_RUNTIME.pending = {
        event_key = event_key,
        peek = def.peek,
        line = line,
        voice = not def.silent and pick_rambley_voice(event_key, def, line) or nil,
    }
end

function SMSN_rambley_companion_introduction()
    if SMSN_chatty_characters_enabled() then
        G.GAME.smsn_rambley_companion_introduction_pending = true
    end
end

local function rambley_can_speak()
    if G.OVERLAY_MENU or G.OVERLAY_TUTORIAL or G.smsn_berry_tutorial_active then return false end
    return G.STATE == G.STATES.SHOP
        or G.STATE == G.STATES.BLIND_SELECT
        or G.STATE == G.STATES.SELECTING_HAND
        or G.STATE == G.STATES.ROUND_EVAL
end

local function build_indigo_speech_bubble(text_key)
    local definition = G.UIDEF.speech_bubble(text_key, { quip = true })
    local function center_nodes(node)
        if node.config and (node.config.align == "cl" or node.config.align == "cr") then
            node.config.align = "cm"
        end
        if node.nodes then
            for _, child in ipairs(node.nodes) do center_nodes(child) end
        end
    end
    center_nodes(definition)

    definition.config.colour = HEX("D7A93B")
    definition.config.r = 0.08
    definition.config.padding = 0.06
    definition.nodes[1].config.colour = HEX("24194F")
    definition.nodes[1].config.r = 0.06
    definition.nodes[1].config.padding = 0.08
    definition.nodes[1].nodes[1].config.colour = HEX("32256B")
    definition.nodes[1].nodes[1].config.r = 0.04
    return definition
end

local function align_rambley_character(character, peek, position, hard)
    local offset
    if peek then
        offset = position == "hidden" and { x = -0.22, y = 3.0 }
            or position == "overshoot" and { x = -0.22, y = -0.22 }
            or { x = -0.22, y = -0.06 }
    else
        offset = position == "hidden" and { x = 5.5, y = 1.15 }
            or position == "overshoot" and { x = -0.58, y = 1.15 }
            or { x = -0.38, y = 1.15 }
    end

    character:set_alignment {
        major = G.ROOM_ATTACH,
        type = peek and "bri" or "cri",
        offset = offset,
    }
    if hard then character:hard_set_VT() end
end

local function spawn_rambley_comment(comment)
    local character = Card_Character {
        x = G.ROOM.T.x + G.ROOM.T.w,
        y = G.ROOM.T.y + G.ROOM.T.h / 2,
        center = G.P_CENTERS.j_smsn_legendaryrambley,
        particle_colours = { HEX("435AA8"), HEX("D7A93B"), HEX("F4E8C7") },
    }
    character.children.particles:remove()
    character.children.particles = nil
    character.smsn_character_voice = true
    character.smsn_voice_ignores_game_speed = true
    character.states.collide.can = false
    character.children.card.states.collide.can = false
    character.children.card.states.focus.can = false
    character.children.card.states.hover.can = false
    character.children.card.states.drag.can = false

    align_rambley_character(character, comment.peek, "hidden", true)
    character.config.speech_bubble_align = {
        align = "cl",
        offset = { x = -0.10, y = 0 },
        parent = character,
    }

    character.children.speech_bubble = UIBox {
        definition = build_indigo_speech_bubble(comment.line),
        config = character.config.speech_bubble_align,
    }
    character.children.speech_bubble:set_role {
        role_type = "Minor",
        xy_bond = "Weak",
        r_bond = "Strong",
        major = character,
    }

    align_rambley_character(character, comment.peek, "overshoot", false)
    character.children.speech_bubble.states.visible = true
    character.children.card:juice_up(0.25, 0.15)
    if comment.voice then
        SMSN_play_sound("smsn_" .. comment.voice, "character_voice")
    end

    SMSN_RAMBLEY_RUNTIME.character = character
    SMSN_RAMBLEY_RUNTIME.active = {
        event_key = comment.event_key,
        elapsed = 0,
        duration = comment.peek and SMSN_RAMBLEY_CONFIG.peek_duration or SMSN_RAMBLEY_CONFIG.slide_duration,
        peek = comment.peek,
        settled = false,
        leaving = false,
    }

    local cd = (SMSN_chatty_character_mode and SMSN_chatty_character_mode() == "frequent")
        and SMSN_RAMBLEY_CONFIG.cooldown_frequent or SMSN_RAMBLEY_CONFIG.cooldown_normal
    SMSN_RAMBLEY_RUNTIME.cooldown = cd.min + rambley_roll("cooldown") * cd.range
end

function SMSN_clear_runtime_companion()
    if SMSN_RAMBLEY_RUNTIME.pending and SMSN_RAMBLEY_RUNTIME.pending.event_key == "runtime_r1" then
        SMSN_RAMBLEY_RUNTIME.pending = nil
    end
    if SMSN_RAMBLEY_RUNTIME.active and SMSN_RAMBLEY_RUNTIME.active.event_key == "runtime_r1" then
        clear_rambley_character()
    end
end

function SMSN_update_rambley_companion(dt)
    if not rambley_is_enabled() then
        if SMSN_RAMBLEY_RUNTIME.was_enabled or SMSN_RAMBLEY_RUNTIME.character then
            reset_rambley_runtime()
        end
        SMSN_RAMBLEY_RUNTIME.was_enabled = false
        return
    end
    SMSN_RAMBLEY_RUNTIME.was_enabled = true

    if G.GAME.smsn_rambley_companion_introduction_pending then
        G.GAME.smsn_rambley_companion_introduction_pending = nil
        SMSN_RAMBLEY_RUNTIME.cooldown = 0
        SMSN_rambley_companion_event("introduction", true)
    end

    local step = math.max(0, math.min(dt, 0.1))
    SMSN_RAMBLEY_RUNTIME.cooldown = math.max(0, SMSN_RAMBLEY_RUNTIME.cooldown - step)

    if SMSN_RAMBLEY_RUNTIME.active then
        if SMSN_RAMBLEY_RUNTIME.character.REMOVED then
            clear_rambley_character()
            return
        end

        local active = SMSN_RAMBLEY_RUNTIME.active
        active.elapsed = active.elapsed + step

        if not active.settled and active.elapsed >= SMSN_RAMBLEY_CONFIG.settle_delay then
            active.settled = true
            align_rambley_character(SMSN_RAMBLEY_RUNTIME.character, active.peek, "visible", false)
        end
        if not active.leaving and active.elapsed >= active.duration then
            active.leaving = true
            SMSN_RAMBLEY_RUNTIME.character.children.speech_bubble.states.visible = false
            align_rambley_character(SMSN_RAMBLEY_RUNTIME.character, active.peek, "hidden", false)
        end
        if active.elapsed >= active.duration + SMSN_RAMBLEY_CONFIG.exit_duration then
            clear_rambley_character()
        end
        return
    end

    if SMSN_RAMBLEY_RUNTIME.pending and rambley_can_speak() then
        spawn_rambley_comment(SMSN_RAMBLEY_RUNTIME.pending)
        SMSN_RAMBLEY_RUNTIME.pending = nil
    end
end
