-- used a lot of Entropy's tutorial code as reference.

local tutorial = {
    pending = false,
    replay = false,
    active = false,
    finishing = false,
    finish_id = 0,
    closing_tray = false,
    not_before = 0,
    previous_paused = false,
    previous_focus = false,
    profile_id = nil,
}

local function current_profile()
    return G.SETTINGS and G.PROFILES and G.PROFILES[G.SETTINGS.profile]
end

local function save_profile()
    if G.save_progress then G:save_progress() end
    if G.FILE_HANDLER then G.FILE_HANDLER.force = true end
end

local function tray_has_berry()
    for _, card in ipairs(G.smsn_tray and G.smsn_tray.cards or {}) do
        if card.ability and card.ability.set == 'berry' then return true end
    end
    return false
end

local function tray_has_reveal_locks()
    for _ in pairs(G.smsn_tray_reveal_locks or {}) do return true end
    return false
end

local function tray_button()
    return G.smsn_TRAY and G.smsn_TRAY:get_UIE_by_ID('smsn_tray_toggle')
end

local function safe_tutorial_state()
    if not (G.GAME and G.STATES) then return false end
    return G.STATE == G.STATES.SELECTING_HAND
        or G.STATE == G.STATES.SHOP
        or G.STATE == G.STATES.BLIND_SELECT
end

local function mark_finished()
    local profile = current_profile()
    if profile then
        profile.smsn_berry_tutorial_complete = true
        profile.smsn_berry_tutorial_replay_pending = nil
        save_profile()
    end
end

local function remove_tutorial_overlay()
    local overlay = G.OVERLAY_TUTORIAL
    if not (overlay and overlay.smsn_berry_tutorial) then return end
    if overlay.Jimbo then overlay.Jimbo:remove() end
    if overlay.content then overlay.content:remove() end
    if overlay.skip_button then overlay.skip_button:remove() end
    overlay:remove()
    G.OVERLAY_TUTORIAL = nil
end

local function reset_tutorial_state(clear_queue)
    if clear_queue and G.E_MANAGER then G.E_MANAGER:clear_queue('tutorial') end
    G.SETTINGS.paused = tutorial.previous_paused or false
    G.CONTROLLER.interrupt.focus = tutorial.previous_focus or false
    tutorial.pending = false
    tutorial.replay = false
    tutorial.active = false
    tutorial.finishing = false
    tutorial.finish_id = tutorial.finish_id + 1
    tutorial.closing_tray = false
    tutorial.profile_id = nil
    G.smsn_berry_tutorial_active = false
end

local function finish_tutorial(skipped)
    if tutorial.finishing then return end
    tutorial.finishing = true
    tutorial.finish_id = tutorial.finish_id + 1
    local finish_id = tutorial.finish_id
    if skipped and G.E_MANAGER then G.E_MANAGER:clear_queue('tutorial') end

    local overlay = G.OVERLAY_TUTORIAL
    if overlay and overlay.smsn_berry_tutorial then
        if overlay.skip_button then
            overlay.skip_button:remove()
            overlay.skip_button = nil
        end
        if overlay.Jimbo and overlay.Jimbo.children and overlay.Jimbo.children.card then
            overlay.Jimbo.children.card:start_dissolve({ G.C.ORANGE })
        end
    end

    G.SETTINGS.paused = false
    G.CONTROLLER.interrupt.focus = false
    mark_finished()

    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 1,
        timer = 'REAL',
        blockable = false,
        func = function()
            if tutorial.finish_id ~= finish_id then return true end
            remove_tutorial_overlay()
            reset_tutorial_state(false)
            return true
        end,
    }))
end

local function tutorial_step(args)
    local step = args.step
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.3,
        timer = 'REAL',
        blockable = false,
        func = function()
            local overlay = G.OVERLAY_TUTORIAL
            if not (overlay and overlay.smsn_berry_tutorial) then return true end

            if overlay.step == step and not overlay.step_complete then
                G.CONTROLLER.interrupt.focus = true

                local highlights = type(args.highlight) == 'function' and args.highlight() or (args.highlight or {})
                highlights[#highlights + 1] = overlay.skip_button
                highlights[#highlights + 1] = overlay.Jimbo
                overlay.highlights = highlights

                local attach = type(args.attach) == 'function' and args.attach() or args.attach
                if attach then overlay.Jimbo:set_alignment(attach) end
                overlay.Jimbo:add_speech_bubble(args.text_key, args.align or 'tm')
                overlay.button_listen = args.button_listen
                if not args.no_button then
                    overlay.Jimbo:add_button(localize('b_next'), 'tut_next', nil, nil, true)
                end
                overlay.Jimbo:say_stuff(2 * #(G.localization.misc.tutorial[args.text_key] or {}) + 1)

                if args.button_listen then G.CONTROLLER.interrupt.focus = false end
                overlay.step_complete = true
            end

            return overlay.step > step
        end,
    }), 'tutorial')
    return step + 1
end

local function start_tutorial()
    tutorial.active = true
    tutorial.finishing = false
    tutorial.finish_id = tutorial.finish_id + 1
    tutorial.pending = false
    tutorial.closing_tray = false
    tutorial.previous_paused = G.SETTINGS.paused == true
    tutorial.previous_focus = G.CONTROLLER.interrupt.focus == true
    G.smsn_berry_tutorial_active = true
    G.SETTINGS.paused = true

    local overlay_colour = { 0.12, 0.14, 0.18, 0 }
    ease_value(overlay_colour, 4, 0.45, nil, 'REAL', true, 0.3)

    local samson = Card_Character({
        x = G.ROOM.T.x + G.ROOM.T.w / 2,
        y = G.ROOM.T.y + G.ROOM.T.h / 2,
        center = G.P_CENTERS.j_smsn_samson,
    })
    samson.smsn_character_voice = true
    samson.smsn_voice_ignores_game_speed = true
    samson:set_alignment({ major = G.ROOM_ATTACH, type = 'cm', offset = { x = 0, y = 0.6 } })
    samson:hard_set_VT()

    G.OVERLAY_TUTORIAL = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = 'cm', padding = 32.05, r = 0.1, colour = overlay_colour, emboss = 0.05 },
            nodes = { {
                n = G.UIT.R,
                config = { align = 'cm', minh = G.ROOM.T.h, minw = G.ROOM.T.w },
            } },
        },
        config = { align = 'cm', offset = { x = 0, y = 3.2 }, major = G.ROOM_ATTACH, bond = 'Weak' },
    })
    G.OVERLAY_TUTORIAL.step = 1
    G.OVERLAY_TUTORIAL.step_complete = false
    G.OVERLAY_TUTORIAL.smsn_berry_tutorial = true
    G.OVERLAY_TUTORIAL.Jimbo = samson
    G.OVERLAY_TUTORIAL.highlights = {}
    G.OVERLAY_TUTORIAL.skip_button = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = 'cm', colour = G.C.CLEAR },
            nodes = { {
                n = G.UIT.R,
                config = { align = 'cm' },
                nodes = {
                    UIBox_button({
                        label = { localize('b_skip') .. ' >' },
                        button = 'smsn_skip_berry_tutorial',
                        minw = 1.8,
                        scale = 0.5,
                        colour = G.C.JOKER_GREY,
                    }),
                },
            } },
        },
        config = { align = 'tm', offset = { x = 0, y = 0.45 }, major = G.ROOM_ATTACH, bond = 'Weak' },
    })

    local tray_highlight = function() return G.smsn_TRAYAREA and { G.smsn_TRAYAREA } or {} end
    local step = 1
    step = tutorial_step({
        step = step,
        text_key = 'smsn_berry_tut_1',
        attach = { major = G.ROOM_ATTACH, type = 'cm', offset = { x = 0, y = 0.6 } },
    })
    step = tutorial_step({
        step = step,
        text_key = 'smsn_berry_tut_2',
        no_button = true,
        button_listen = 'smsn_toggleTray',
        attach = { major = G.ROOM_ATTACH, type = 'cm', offset = { x = 5.2, y = 0.9 } },
        highlight = function()
            local button = tray_button()
            return button and { button } or {}
        end,
    })
    step = tutorial_step({
        step = step,
        text_key = 'smsn_berry_tut_3',
        attach = { major = G.ROOM_ATTACH, type = 'cm', offset = { x = -2, y = 1.1 } },
        highlight = tray_highlight,
    })
    step = tutorial_step({
        step = step,
        text_key = 'smsn_berry_tut_4',
        attach = { major = G.ROOM_ATTACH, type = 'cm', offset = { x = 1.4, y = 0.2 } },
        highlight = tray_highlight,
    })
    step = tutorial_step({
        step = step,
        text_key = 'smsn_berry_tut_5',
        attach = { major = G.ROOM_ATTACH, type = 'cm', offset = { x = -0.7, y = -0.7 } },
        highlight = tray_highlight,
    })

    G.E_MANAGER:add_event(Event({
        timer = 'REAL',
        blockable = false,
        func = function()
            local overlay = G.OVERLAY_TUTORIAL
            if not (overlay and overlay.smsn_berry_tutorial) then return true end
            if overlay.step >= step then
                finish_tutorial(false)
                return true
            end
            return false
        end,
    }), 'tutorial')

    G.SETTINGS.paused = false
end

function SMSN_request_berry_tutorial()
    local profile = current_profile()
    if not profile or profile.smsn_berry_tutorial_complete or tutorial.active then return end
    tutorial.pending = true
    tutorial.replay = false
    tutorial.profile_id = G.SETTINGS.profile
    tutorial.not_before = (G.TIMERS and G.TIMERS.REAL or 0) + 1.3
end

function G.FUNCS.smsn_skip_berry_tutorial()
    finish_tutorial(true)
end

function G.FUNCS.smsn_replay_berry_tutorial()
    local profile = current_profile()
    if not profile then return end
    profile.smsn_berry_tutorial_replay_pending = true
    save_profile()
end

function SMSN_prepare_queued_berry_tutorial()
    local profile = current_profile()
    if not (profile and profile.smsn_berry_tutorial_replay_pending) then return end
    tutorial.pending = true
    tutorial.replay = true
    tutorial.closing_tray = false
    tutorial.profile_id = G.SETTINGS.profile
    tutorial.not_before = (G.TIMERS and G.TIMERS.REAL or 0) + 1.3
end

function SMSN_update_berry_tutorial()
    local profile_id = G.SETTINGS and G.SETTINGS.profile
    if tutorial.profile_id and tutorial.profile_id ~= profile_id then
        remove_tutorial_overlay()
        reset_tutorial_state(true)
    end

    if tutorial.active and not (G.OVERLAY_TUTORIAL and G.OVERLAY_TUTORIAL.smsn_berry_tutorial) then
        reset_tutorial_state(true)
    end
    if tutorial.active then return end

    local profile = current_profile()
    if not profile then return end
    if not profile.smsn_berry_tutorial_complete and tray_has_berry() then
        tutorial.pending = true
        tutorial.profile_id = profile_id
    end

    if not tutorial.pending
        or (not tutorial.replay and profile.smsn_berry_tutorial_complete)
        or (G.TIMERS and G.TIMERS.REAL or 0) < tutorial.not_before
        or not safe_tutorial_state()
        or G.OVERLAY_MENU or G.OVERLAY_TUTORIAL
        or not (G.smsn_TRAY and G.smsn_TRAYAREA and tray_button())
        or tray_has_reveal_locks() then
        return
    end

    if not tutorial.closing_tray then
        tutorial.closing_tray = true
        G.FUNCS.smsn_closeTray()
        tutorial.not_before = (G.TIMERS and G.TIMERS.REAL or 0) + 0.4
        return
    end

    start_tutorial()
end