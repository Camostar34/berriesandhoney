SMSN_RUNTIME_STATE = {
    profile = nil,
    background_visible = nil,
    e1 = nil,
    r1_art = nil,
    r1_flash = nil,
    r1_sound_timer = nil,
    r1_visual_timer = nil,
    r1_audio_pause = nil,
    e1_audio_pause = nil,
    audio_paused = nil,
    r1_text_timer = nil,
    r1_text_glitch = nil,
    r1_text_time = nil,
}

SMSN_R1_GLITCH_CHARS = "!\"#$%&'()+-*,./\\:;<=>?[]^_~"
SMSN_LEGACY_PROFILE_FLAGS = {
    r1 = "smsn_hidden_incident_1_complete",
    e1 = "smsn_hidden_incident_2",
}

local function current_profile()
    return G and G.SETTINGS and G.PROFILES and G.PROFILES[G.SETTINGS.profile]
end

local function save_profile()
    if G.save_progress then G:save_progress() end
    if G.FILE_HANDLER then G.FILE_HANDLER.force = true end
end

local function runtime_completed(id)
    if not current_profile() then return false end
    current_profile().smsn_runtime_flags = current_profile().smsn_runtime_flags or {}
    if current_profile().smsn_runtime_flags[id] then
        if SMSN_LEGACY_PROFILE_FLAGS[id] and current_profile()[SMSN_LEGACY_PROFILE_FLAGS[id]] then
            current_profile()[SMSN_LEGACY_PROFILE_FLAGS[id]] = nil
            save_profile()
        end
        return true
    end
    if SMSN_LEGACY_PROFILE_FLAGS[id] and current_profile()[SMSN_LEGACY_PROFILE_FLAGS[id]] then
        current_profile().smsn_runtime_flags[id] = true
        current_profile()[SMSN_LEGACY_PROFILE_FLAGS[id]] = nil
        save_profile()
        return true
    end
    return false
end

local function mark_runtime(id)
    if not current_profile() or runtime_completed(id) then return false end
    current_profile().smsn_runtime_flags[id] = true
    save_profile()
    return true
end

local function sync_profile_flags()
    if not current_profile() or SMSN_RUNTIME_STATE.profile == current_profile() then return end
    SMSN_RUNTIME_STATE.profile = current_profile()
    for id in pairs(SMSN_LEGACY_PROFILE_FLAGS) do runtime_completed(id) end
end

local function update_runtime_audio()
    if (SMSN_RUNTIME_STATE.r1_audio_pause or SMSN_RUNTIME_STATE.e1_audio_pause) == SMSN_RUNTIME_STATE.audio_paused then
        return
    end
    love.thread.getChannel("sound_request"):push({
        type = (SMSN_RUNTIME_STATE.r1_audio_pause or SMSN_RUNTIME_STATE.e1_audio_pause)
            and "smsn_pause_music" or "smsn_resume_music",
    })
    SMSN_RUNTIME_STATE.audio_paused = (SMSN_RUNTIME_STATE.r1_audio_pause or SMSN_RUNTIME_STATE.e1_audio_pause) or nil
end

local function restore_r1_text()
    for _, entry in ipairs(SMSN_RUNTIME_STATE.r1_text_glitch or {}) do
        if entry.ref[entry.key] == entry.glitched then
            entry.ref[entry.key] = entry.original
        end
    end
    SMSN_RUNTIME_STATE.r1_text_glitch = nil
    SMSN_RUNTIME_STATE.r1_text_time = nil
end

local function clear_r1_runtime()
    restore_r1_text()
    SMSN_RUNTIME_STATE.r1_audio_pause = nil
    update_runtime_audio()
    if SMSN_RUNTIME_STATE.background_visible ~= nil
        and G and G.SPLASH_BACK and G.SPLASH_BACK.states then
        G.SPLASH_BACK.states.visible = SMSN_RUNTIME_STATE.background_visible ~= false
    end
    SMSN_RUNTIME_STATE.background_visible = nil
    SMSN_RUNTIME_STATE.r1_art = nil
    SMSN_RUNTIME_STATE.r1_flash = nil
    SMSN_RUNTIME_STATE.r1_sound_timer = nil
    SMSN_RUNTIME_STATE.r1_visual_timer = nil
    SMSN_RUNTIME_STATE.r1_text_timer = nil
end

function SMSN_runtime_audio_suppressed()
    return SMSN_RUNTIME_STATE.e1 ~= nil
        or (G and G.GAME and G.GAME.smsn_runtime_r1_active == true)
end

local function has_pending_berry()
    for _, area in ipairs({ G and G.smsn_tray, G and G.consumeables }) do
        for _, card in ipairs(area and area.cards or {}) do
            if card.ability and card.ability.set == "berry" and card.ability.extra and card.ability.extra.in_use then
                return true
            end
        end
    end
    return false
end

local function restore_e1()
    if not SMSN_RUNTIME_STATE.e1 then return end
    if G and G.SETTINGS then G.SETTINGS.paused = SMSN_RUNTIME_STATE.e1.was_paused or false end
    if G and G.CONTROLLER then G.CONTROLLER.locked = SMSN_RUNTIME_STATE.e1.was_locked or false end
    if G and G.GAME then G.GAME.smsn_runtime_e1_active = nil end
    SMSN_RUNTIME_STATE.e1 = nil
    SMSN_RUNTIME_STATE.e1_audio_pause = nil
    update_runtime_audio()
end

function SMSN_start_runtime_r1()
    if not mark_runtime("r1") then
        G.GAME.smsn_runtime_r1_pending = nil
        return
    end
    G.GAME.smsn_runtime_r1_pending = nil
    G.GAME.smsn_runtime_r1_active = true
    SMSN_RUNTIME_STATE.r1_sound_timer = 2.2 + math.random() * 1.6
    SMSN_RUNTIME_STATE.r1_visual_timer = 5 + math.random() * 4
    SMSN_RUNTIME_STATE.r1_text_timer = 0.5 + math.random()
    SMSN_RUNTIME_STATE.r1_flash = nil
    if G.SPLASH_BACK and G.SPLASH_BACK.states then
        SMSN_RUNTIME_STATE.background_visible = G.SPLASH_BACK.states.visible
        G.SPLASH_BACK.states.visible = false
    end
    SMSN_RUNTIME_STATE.r1_audio_pause = true
    update_runtime_audio()
    if G.GAME.used_vouchers and G.GAME.used_vouchers.v_smsn_park_ticket
        and SMSN_rambley_companion_event then
        SMSN_rambley_companion_event("runtime_r1", true)
    end
end

local function end_r1()
    if not (G and G.GAME and G.GAME.smsn_runtime_r1_active) then return end
    clear_r1_runtime()
    G.GAME.smsn_runtime_r1_active = nil
    G.GAME.smsn_runtime_r1_mute = true
    if SMSN_clear_runtime_companion then SMSN_clear_runtime_companion() end
end

function SMSN_runtime_event_context(context)
    if not (G and G.GAME) then return end
    if context.setting_blind and G.GAME.smsn_runtime_r1_pending then
        SMSN_start_runtime_r1()
    elseif context.end_of_round and context.main_eval and G.GAME.smsn_runtime_r1_active then
        end_r1()
    end
end

function SMSN_update_runtime_events(dt)
    sync_profile_flags()
    if not (G and G.STAGE == G.STAGES.RUN and G.GAME) then
        restore_e1()
        clear_r1_runtime()
        return
    end

    G.GAME.smsn_runtime_r1_mute = nil

    if G.GAME.smsn_runtime_r1_active and not SMSN_RUNTIME_STATE.r1_sound_timer then
        end_r1()
        return
    end

    if G.GAME.smsn_runtime_r1_active then
        if G.SPLASH_BACK and G.SPLASH_BACK.states then
            G.SPLASH_BACK.states.visible = false
        end

        SMSN_RUNTIME_STATE.r1_sound_timer = (SMSN_RUNTIME_STATE.r1_sound_timer or 0) - math.max(0, dt or 0)
        if SMSN_RUNTIME_STATE.r1_sound_timer <= 0 then
            play_sound("slice1", 0.9 + math.random() * 0.18)
            SMSN_RUNTIME_STATE.r1_sound_timer = 2.2 + math.random() * 1.6
        end

        SMSN_RUNTIME_STATE.r1_visual_timer = (SMSN_RUNTIME_STATE.r1_visual_timer or 0) - math.max(0, dt or 0)
        if SMSN_RUNTIME_STATE.r1_visual_timer <= 0 then
            SMSN_RUNTIME_STATE.r1_visual_timer = 8 + math.random() * 6
            if SMSN_RUNTIME_STATE.r1_art and love and love.graphics then
                G.smsn_r1_sw, G.smsn_r1_sh = love.graphics.getDimensions()
                G.smsn_r1_scale = math.max(1, G.smsn_r1_sh * 0.16 / SMSN_RUNTIME_STATE.r1_art.height)
                G.smsn_r1_hw = SMSN_RUNTIME_STATE.r1_art.width * G.smsn_r1_scale * 0.5
                G.smsn_r1_hh = SMSN_RUNTIME_STATE.r1_art.height * G.smsn_r1_scale * 0.5
                SMSN_RUNTIME_STATE.r1_flash = {
                    x = G.smsn_r1_hw + math.random() * math.max(1, G.smsn_r1_sw - G.smsn_r1_hw * 2),
                    y = G.smsn_r1_hh + math.random() * math.max(1, G.smsn_r1_sh - G.smsn_r1_hh * 2),
                    scale = G.smsn_r1_scale,
                    time = 0.07 + math.random() * 0.06,
                }
            end
        end

        if SMSN_RUNTIME_STATE.r1_flash then
            SMSN_RUNTIME_STATE.r1_flash.time = SMSN_RUNTIME_STATE.r1_flash.time - math.max(0, dt or 0)
            if SMSN_RUNTIME_STATE.r1_flash.time <= 0 then
                SMSN_RUNTIME_STATE.r1_flash = nil
            end
        end

        if SMSN_RUNTIME_STATE.r1_text_glitch then
            SMSN_RUNTIME_STATE.r1_text_time = SMSN_RUNTIME_STATE.r1_text_time - math.max(0, dt or 0)
            if SMSN_RUNTIME_STATE.r1_text_time <= 0 then restore_r1_text() end
        else
            SMSN_RUNTIME_STATE.r1_text_timer = (SMSN_RUNTIME_STATE.r1_text_timer or 0) - math.max(0, dt or 0)
            if SMSN_RUNTIME_STATE.r1_text_timer <= 0 then
                G.smsn_r1_candidates = {}
                if G.GAME.blind then
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.blind, key = "loc_name" }
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.blind, key = "chip_text" }
                end
                G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME, key = "chips_text" }
                if G.GAME.current_round and G.GAME.current_round.current_hand then
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.current_round.current_hand, key = "handname_text" }
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.current_round.current_hand, key = "chip_text" }
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.current_round.current_hand, key = "mult_text" }
                    G.smsn_r1_candidates[#G.smsn_r1_candidates + 1] = { ref = G.GAME.current_round.current_hand, key = "chip_total_text" }
                end

                SMSN_RUNTIME_STATE.r1_text_glitch = {}
                for _ = 1, math.min(#G.smsn_r1_candidates, math.random(1, 3)) do
                    G.smsn_r1_target = table.remove(G.smsn_r1_candidates, math.random(#G.smsn_r1_candidates))
                    G.smsn_r1_orig = G.smsn_r1_target.ref[G.smsn_r1_target.key]
                    if type(G.smsn_r1_orig) == "string" and G.smsn_r1_orig ~= "" then
                        G.smsn_r1_chars = {}
                        for i = 1, #G.smsn_r1_orig do
                            if G.smsn_r1_orig:sub(i, i):match("%s") then
                                G.smsn_r1_chars[i] = G.smsn_r1_orig:sub(i, i)
                            else
                                G.smsn_r1_cidx = math.random(#SMSN_R1_GLITCH_CHARS)
                                G.smsn_r1_chars[i] = SMSN_R1_GLITCH_CHARS:sub(G.smsn_r1_cidx, G.smsn_r1_cidx)
                            end
                        end
                        G.smsn_r1_target.original = G.smsn_r1_orig
                        G.smsn_r1_target.glitched = table.concat(G.smsn_r1_chars)
                        G.smsn_r1_target.ref[G.smsn_r1_target.key] = G.smsn_r1_target.glitched
                        SMSN_RUNTIME_STATE.r1_text_glitch[#SMSN_RUNTIME_STATE.r1_text_glitch + 1] = G.smsn_r1_target
                    end
                end
                if #SMSN_RUNTIME_STATE.r1_text_glitch > 0 then
                    SMSN_RUNTIME_STATE.r1_text_time = 0.07 + math.random() * 0.07
                else
                    SMSN_RUNTIME_STATE.r1_text_glitch = nil
                end
                SMSN_RUNTIME_STATE.r1_text_timer = 0.7 + math.random() * 1.3
            end
        end
    end

    if not SMSN_RUNTIME_STATE.e1 then return end
    SMSN_RUNTIME_STATE.e1.elapsed = SMSN_RUNTIME_STATE.e1.elapsed + math.max(0, dt or 0)
    if SMSN_RUNTIME_STATE.e1.phase == "still" and SMSN_RUNTIME_STATE.e1.elapsed >= 3 then
        SMSN_RUNTIME_STATE.e1.phase = "selling"
        SMSN_RUNTIME_STATE.e1.elapsed = 0
        G.SETTINGS.paused = false
        if SMSN_RUNTIME_STATE.e1.sell_fn then SMSN_RUNTIME_STATE.e1.sell_fn(SMSN_RUNTIME_STATE.e1.button) end
    elseif SMSN_RUNTIME_STATE.e1.phase == "selling" and
        ((SMSN_RUNTIME_STATE.e1.card and SMSN_RUNTIME_STATE.e1.card.REMOVED) or SMSN_RUNTIME_STATE.e1.elapsed >= 4) then
        restore_e1()
    end
end

if not SMSN_runtime_hooks_installed then
    SMSN_runtime_hooks_installed = true

    local modulate_sound_ref = modulate_sound
    function modulate_sound(dt)
        if SMSN_runtime_audio_suppressed() then return end
        return modulate_sound_ref(dt)
    end

    local play_sound_ref = play_sound
    function play_sound(...)
        if SMSN_RUNTIME_STATE.e1 then return end
        return play_sound_ref(...)
    end

    local ability_table_ref = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(vars_only)
        local result, main_start, main_end = ability_table_ref(self, vars_only)
        if not vars_only and G and G.GAME and G.GAME.smsn_runtime_r1_active
            and self.ability and self.ability.set == "Joker" and type(result) == "table" then
            result.main = {}
            result.info = {}
        end
        return result, main_start, main_end
    end

    local dissolve_ref = Card.start_dissolve
    function Card:start_dissolve(...)
        G.smsn_dagger_target = false
        if self.getting_sliced and self.area and self.area.cards then
            for i, card in ipairs(self.area.cards) do
                if card == self then
                    G.smsn_dagger_target = self.area.cards[i - 1]
                        and self.area.cards[i - 1].config and self.area.cards[i - 1].config.center
                        and self.area.cards[i - 1].config.center.key == "j_ceremonial"
                        and self.config and self.config.center and self.config.center.pools
                        and self.config.center.pools.rambley
                    break
                end
            end
        end

        G.smsn_dissolve_ret = dissolve_ref(self, ...)
        if G.smsn_dagger_target and G.smsn_dissolve_ret ~= false and G and G.GAME
            and not runtime_completed("r1") then
            G.smsn_r1_atlas = G.ASSET_ATLAS and G.ASSET_ATLAS[self.config.center.atlas or self.config.center.set]
            if G.smsn_r1_atlas and G.smsn_r1_atlas.image and G.smsn_r1_atlas.px and G.smsn_r1_atlas.py and love and love.graphics then
                G.smsn_r1_iw, G.smsn_r1_ih = G.smsn_r1_atlas.image:getDimensions()
                SMSN_RUNTIME_STATE.r1_art = {
                    image = G.smsn_r1_atlas.image,
                    quad = love.graphics.newQuad(
                        self.config.center.pos.x * G.smsn_r1_atlas.px,
                        self.config.center.pos.y * G.smsn_r1_atlas.py,
                        G.smsn_r1_atlas.px,
                        G.smsn_r1_atlas.py,
                        G.smsn_r1_iw,
                        G.smsn_r1_ih
                    ),
                    width = G.smsn_r1_atlas.px,
                    height = G.smsn_r1_atlas.py,
                }
            end
            G.GAME.smsn_runtime_r1_pending = true
            SMSN_start_runtime_r1()
        end
        return G.smsn_dissolve_ret
    end

    local sell_card_ref = G.FUNCS.sell_card
    G.FUNCS.sell_card = function(e)
        if e and e.config and e.config.ref_table
            and e.config.ref_table.config and e.config.ref_table.config.center
            and e.config.ref_table.config.center.key == "j_smsn_emmy"
            and ((e.config.ref_table.ability and e.config.ref_table.ability.extra and e.config.ref_table.ability.extra.berry_upgrades) or 0) >= 10
            and has_pending_berry() and not SMSN_RUNTIME_STATE.e1
            and mark_runtime("e1") then
            SMSN_RUNTIME_STATE.e1 = {
                card = e.config.ref_table,
                button = e,
                sell_fn = sell_card_ref,
                elapsed = 0,
                phase = "still",
                frozen_transform = e.config.ref_table.VT and {
                    x = e.config.ref_table.VT.x,
                    y = e.config.ref_table.VT.y,
                    w = e.config.ref_table.VT.w,
                    h = e.config.ref_table.VT.h,
                    r = e.config.ref_table.VT.r,
                    scale = e.config.ref_table.VT.scale,
                },
                was_paused = G.SETTINGS.paused,
                was_locked = G.CONTROLLER.locked,
            }
            G.GAME.smsn_runtime_e1_active = true
            G.SETTINGS.paused = true
            G.CONTROLLER.locked = true
            SMSN_RUNTIME_STATE.e1_audio_pause = true
            update_runtime_audio()
            love.thread.getChannel("sound_request"):push({ type = "smsn_stop_sfx" })
            return
        end
        return sell_card_ref(e)
    end

    local game_draw_ref = Game.draw
    function Game:draw(...)
        game_draw_ref(self, ...)

        if SMSN_RUNTIME_STATE.r1_flash and SMSN_RUNTIME_STATE.r1_art and G and G.GAME and G.GAME.smsn_runtime_r1_active then
            love.graphics.push("all")
            love.graphics.origin()
            love.graphics.setCanvas()
            love.graphics.setShader()
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(
                SMSN_RUNTIME_STATE.r1_art.image,
                SMSN_RUNTIME_STATE.r1_art.quad,
                SMSN_RUNTIME_STATE.r1_flash.x,
                SMSN_RUNTIME_STATE.r1_flash.y,
                0,
                SMSN_RUNTIME_STATE.r1_flash.scale,
                SMSN_RUNTIME_STATE.r1_flash.scale,
                SMSN_RUNTIME_STATE.r1_art.width * 0.5,
                SMSN_RUNTIME_STATE.r1_art.height * 0.5
            )
            love.graphics.pop()
        end

        if not SMSN_RUNTIME_STATE.e1 then return end

        love.graphics.push("all")
        love.graphics.origin()
        love.graphics.setCanvas()
        love.graphics.setShader()
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getDimensions())
        if SMSN_RUNTIME_STATE.e1.card and not SMSN_RUNTIME_STATE.e1.card.REMOVED then
            G.smsn_e1_live_vt = nil
            G.smsn_e1_live_juice = nil
            if SMSN_RUNTIME_STATE.e1.phase == "still" and SMSN_RUNTIME_STATE.e1.frozen_transform and SMSN_RUNTIME_STATE.e1.card.VT then
                G.smsn_e1_live_vt = {
                    x = SMSN_RUNTIME_STATE.e1.card.VT.x,
                    y = SMSN_RUNTIME_STATE.e1.card.VT.y,
                    w = SMSN_RUNTIME_STATE.e1.card.VT.w,
                    h = SMSN_RUNTIME_STATE.e1.card.VT.h,
                    r = SMSN_RUNTIME_STATE.e1.card.VT.r,
                    scale = SMSN_RUNTIME_STATE.e1.card.VT.scale,
                }
                for key, value in pairs(SMSN_RUNTIME_STATE.e1.frozen_transform) do SMSN_RUNTIME_STATE.e1.card.VT[key] = value end
                G.smsn_e1_live_juice = SMSN_RUNTIME_STATE.e1.card.juice
                SMSN_RUNTIME_STATE.e1.card.juice = nil
            end
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.push()
            SMSN_RUNTIME_STATE.e1.card:translate_container()
            SMSN_RUNTIME_STATE.e1.card:draw()
            love.graphics.pop()
            if G.smsn_e1_live_vt then
                for key, value in pairs(G.smsn_e1_live_vt) do SMSN_RUNTIME_STATE.e1.card.VT[key] = value end
                SMSN_RUNTIME_STATE.e1.card.juice = G.smsn_e1_live_juice
            end
        end
        love.graphics.pop()
    end
end