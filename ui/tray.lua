-- thanks Kirko!
SMSN_BASE_BERRY_TRAY_SLOTS = 5

local function smsn_tray_has_reveal_locks()
    for _ in pairs(G.smsn_tray_reveal_locks or {}) do
        return true
    end
    return false
end

local function smsn_target_tray_size()
    local bonus = G.GAME and G.GAME.modifiers and G.GAME.modifiers.smsn_berry_tray_slots or 0
    return SMSN_BASE_BERRY_TRAY_SLOTS + bonus
end

local function smsn_open_tray()
    if not (G.smsn_TRAY and G.smsn_TRAYAREA) or G.smsn_tray_is_open then return end
    G.smsn_tray_is_open = true
    local timer = G.smsn_berry_tutorial_active and 'REAL' or nil
    ease_value(G.smsn_TRAY.alignment.offset, 'x', -G.smsn_TRAY.T.w, nil, timer)
    ease_value(G.smsn_TRAYAREA.alignment.offset, 'x', -0.5, nil, timer)
    G.FUNCS.smsn_toggleTray = G.FUNCS.smsn_closeTray
end

local function smsn_close_tray()
    if not (G.smsn_TRAY and G.smsn_TRAYAREA) or not G.smsn_tray_is_open then return end
    G.smsn_tray_is_open = false
    ease_value(G.smsn_TRAY.alignment.offset, 'x', G.smsn_TRAY.T.w)
    ease_value(G.smsn_TRAYAREA.alignment.offset, 'x', 0.5)
    G.FUNCS.smsn_toggleTray = G.FUNCS.smsn_openTray
end

function G.FUNCS.smsn_openTray(e)
    G.smsn_tray_manual_open = true
    smsn_open_tray()
end

function G.FUNCS.smsn_closeTray(e)
    G.smsn_tray_manual_open = false
    if not smsn_tray_has_reveal_locks() then smsn_close_tray() end
end

G.FUNCS.smsn_toggleTray = G.FUNCS.smsn_openTray

-- Named locks let overlapping berry effects share the tray without closing it early.
function SMSN_hold_tray_open(key)
    if not key then return end
    G.smsn_tray_reveal_locks = G.smsn_tray_reveal_locks or {}
    G.smsn_tray_lock_id = (G.smsn_tray_lock_id or 0) + 1
    G.smsn_tray_reveal_locks[key] = G.smsn_tray_lock_id
    smsn_open_tray()
    return G.smsn_tray_lock_id
end

function SMSN_begin_tray_sequence(key, opening_pause)
    local tray_was_open = G.smsn_tray_is_open
    local lock_id = SMSN_hold_tray_open(key)
    if G.E_MANAGER then
        delay(tray_was_open and 0.25 or (opening_pause or 0.7))
    end
    return lock_id
end

function SMSN_release_tray(key, lock_id)
    if G.smsn_tray_reveal_locks and
        (not lock_id or G.smsn_tray_reveal_locks[key] == lock_id) then
        G.smsn_tray_reveal_locks[key] = nil
    end
    if not G.smsn_tray_manual_open and not smsn_tray_has_reveal_locks() then
        smsn_close_tray()
    end
end

function SMSN_release_tray_after(key, delay_time)
    local lock_id = G.smsn_tray_reveal_locks and G.smsn_tray_reveal_locks[key]
    if not lock_id then return end
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = delay_time or 0.4,
        func = function()
            SMSN_release_tray(key, lock_id)
            return true
        end,
    }))
end

function SMSN_reveal_tray_for(delay_time)
    G.smsn_tray_reveal_id = (G.smsn_tray_reveal_id or 0) + 1
    local key = 'timed_' .. G.smsn_tray_reveal_id
    SMSN_hold_tray_open(key)
    if not G.E_MANAGER then
        SMSN_release_tray(key)
        return
    end
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = delay_time or 1.2,
        blockable = false,
        func = function()
            SMSN_release_tray(key)
            return true
        end,
    }))
end

local function smsn_berry_is_armed(berry)
    local in_use = berry and berry.ability and berry.ability.extra and berry.ability.extra.in_use
    return in_use == true or (type(in_use) == 'number' and in_use > 0)
end

local smsn_resolved_post_berries = setmetatable({}, { __mode = 'k' })

function SMSN_prepare_scoring_tray_sequence()
    if not (G.smsn_tray and G.smsn_tray.cards) then return end

    local latest_phase
    local post_berries = 0
    for _, berry in ipairs(G.smsn_tray.cards) do
        local phase = berry:has_attribute("smsn_berry_post") and "post"
            or berry:has_attribute("smsn_berry_pre") and "pre"
        if phase and smsn_berry_is_armed(berry) then
            if phase == 'post' then
                latest_phase = 'post'
                post_berries = post_berries + 1
            elseif not latest_phase then
                latest_phase = 'pre'
            end
        end
    end

    G.smsn_scoring_tray_phase = latest_phase
    if latest_phase then
        G.smsn_scoring_tray_sequence_id = (G.smsn_scoring_tray_sequence_id or 0) + 1
        G.smsn_scoring_post_berries_pending = post_berries
        SMSN_begin_tray_sequence('scoring', 0.7)
    end
end

function SMSN_finish_scoring_tray_phase(phase)
    if not phase or G.smsn_scoring_tray_phase ~= phase then return end
    G.smsn_scoring_tray_phase = nil
    G.smsn_scoring_post_berries_pending = nil
    SMSN_release_tray_after('scoring', 0.6)
end

function SMSN_finish_post_scoring_berry(card)
    if G.smsn_scoring_tray_phase ~= 'post' then return end

    local sequence_id = G.smsn_scoring_tray_sequence_id
    if not sequence_id or smsn_resolved_post_berries[card] == sequence_id then return end
    smsn_resolved_post_berries[card] = sequence_id

    G.smsn_scoring_post_berries_pending =
        math.max(0, (G.smsn_scoring_post_berries_pending or 1) - 1)
    if G.smsn_scoring_post_berries_pending == 0 then
        SMSN_finish_scoring_tray_phase('post')
    end
end

-- HUD & CardArea setup
function create_UIBox_HUD_smsn_tray()
    return {
        n = G.UIT.ROOT,
        config = { colour = G.C.CLEAR, align = 'cm' },
        nodes = { {
            n = G.UIT.R,
            config = { align = 'cm' },
            nodes = { {
                n = G.UIT.C,
                config = { align = 'cm' },
                nodes = { {
                    n = G.UIT.R,
                    config = { id = 'smsn_tray_toggle', align = 'cm', minh = 2.5, minw = 0.5, hover = true, button = 'smsn_toggleTray', shadow = true },
                    nodes = { {
                        n = G.UIT.C,
                        config = { align = 'cm' },
                        nodes = { { n = G.UIT.O, config = { object = Sprite(0, 0, 0.56, 2.8, G.ASSET_ATLAS['smsn_traybutton'], { x = 0, y = 0 }) } } },
                    } },
                } },
            }, {
                n = G.UIT.C,
                config = { align = 'cm', colour = G.C.WHITE, outline = 1, outline_colour = G.C.JOKER_GREY, minw = 5 * 1.35, minh = 3 },
                nodes = { { n = G.UIT.O, config = { object = Sprite(0, 0, 4.8 * 1.35, 2.8, G.ASSET_ATLAS['smsn_traytex'], { x = 0, y = 0 }) } } },
            } },
        } },
    }
end

SMODS.current_mod.custom_card_areas = function(self)
    G.smsn_tray = CardArea(0, 0, 4.8 * 1.2, 2.8, {
        card_limit = smsn_target_tray_size(),
        type = 'joker',
        highlight_limit = 1,
        bg_colour = G.C.CLEAR,
        no_card_count = true,
        align_buttons = true,
    })
end

function init_trayArea()
    return {
        n = G.UIT.ROOT,
        config = { colour = G.C.CLEAR, align = 'cm' },
        nodes = { {
            n = G.UIT.R,
            config = { align = 'cm' },
            nodes = { {
                n = G.UIT.C,
                config = { align = 'bm', minw = 4.8 * 1.2, minh = 2.3 },
                nodes = {
                    { n = G.UIT.R, config = { minh = 0.35 } },
                    { n = G.UIT.R, config = { align = 'cm' }, nodes = { { n = G.UIT.O, config = { object = G.smsn_tray } } } },
                    { n = G.UIT.R, config = { minh = 0.15 } },
                    {
                        n = G.UIT.R,
                        config = { align = 'cr' },
                        nodes = {
                            { n = G.UIT.B, config = { w = 0.1, h = 0.3 } },
                            { n = G.UIT.T, config = { ref_table = G.smsn_tray.config, ref_value = 'card_count', scale = 0.3, colour = G.C.WHITE } },
                            { n = G.UIT.T, config = { text = '/', scale = 0.3, colour = G.C.WHITE } },
                            { n = G.UIT.T, config = { ref_table = G.smsn_tray.config.card_limits, ref_value = 'display_slots', scale = 0.3, colour = G.C.WHITE } },
                            { n = G.UIT.B, config = { w = 0.1, h = 0.3 } },
                        },
                    },
                },
            } },
        } },
    }
end

-- Hooks (guarded against reload stacking)
if not SMSN_tray_hooks_installed then
    SMSN_tray_hooks_installed = true

    local add_round_eval_row_ref = add_round_eval_row
    function add_round_eval_row(config)
        local result = add_round_eval_row_ref(config)
        local payout_card = config and config.card
        if payout_card and payout_card.smsn_cloudberry_payout_pending then
            payout_card.smsn_cloudberry_payout_pending = nil
            SMSN_release_tray_after('cloudberry_payout', 0.6)
        end
        return result
    end

    local card_focus_ui_ref = G.UIDEF.card_focus_ui
    function G.UIDEF.card_focus_ui(card)
        if card and G.smsn_tray and card.area == G.smsn_tray and
            card.ability and card.ability.set == 'berry' and G.consumeables then
            local tray = card.area
            card.area = G.consumeables
            local focused_ui = card_focus_ui_ref(card)
            card.area = tray
            return focused_ui
        end
        return card_focus_ui_ref(card)
    end

    local game_start_ref = Game.start_run
    function Game:start_run(args)
        game_start_ref(self, args)

        if G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect and
            G.GAME.selected_back.effect.center and
            G.GAME.selected_back.effect.center.key == 'b_smsn_organic' then
            local config = G.GAME.selected_back.effect.center.config or {}
            G.GAME.modifiers = G.GAME.modifiers or {}
            G.GAME.modifiers.smsn_berry_tray_slots =
                math.max(G.GAME.modifiers.smsn_berry_tray_slots or 0, config.berry_tray_slots or 0)
            G.GAME.modifiers.smsn_picnic_pack_rate = config.picnic_pack_rate or 1
        end

        if G.smsn_tray then
            local size_change = smsn_target_tray_size() - G.smsn_tray.config.card_limit
            if size_change ~= 0 then G.smsn_tray:change_size(size_change) end
        end

        G.smsn_tray_manual_open = false
        G.smsn_tray_is_open = false
        G.smsn_tray_reveal_locks = {}
        G.smsn_tray_reveal_id = 0
        G.smsn_tray_lock_id = 0
        G.smsn_scoring_tray_phase = nil
        G.smsn_scoring_tray_sequence_id = 0
        G.smsn_scoring_post_berries_pending = nil
        G.smsn_ferment_sequence_pending = nil
        G.FUNCS.smsn_toggleTray = G.FUNCS.smsn_openTray

        G.smsn_TRAY = UIBox {
            definition = create_UIBox_HUD_smsn_tray(),
            config = { align = 'cli', offset = { x = G.ROOM.T.w + 0.3, y = 0 }, major = G.ROOM_ATTACH, instance_type = 'DROPDOWN' },
        }
        G.smsn_TRAYAREA = UIBox {
            definition = init_trayArea(),
            config = { align = 'cli', offset = { x = 1.275, y = 0 }, major = G.smsn_TRAY, instance_type = 'DROPDOWN' },
        }
        if SMSN_prepare_queued_berry_tutorial then SMSN_prepare_queued_berry_tutorial() end
    end

    local use_card_ref = G.FUNCS.use_card
    G.FUNCS.use_card = function(e, ...)
        local card = e and e.config and e.config.ref_table
        if card and card.area == G.pack_cards and card.ability and card.ability.set == 'berry' then
            SMSN_reveal_tray_for(1.5)
        end
        return use_card_ref(e, ...)
    end

    local emplace_ref = CardArea.emplace
    function CardArea:emplace(card, location, stay_flipped)
        local target = self
        if self == G.consumeables and card and card.ability and card.ability.set == 'berry' and G.smsn_tray then
            target = G.smsn_tray
        end

        if target == G.smsn_tray and card and card.ability and card.ability.set == 'berry' then
            SMSN_reveal_tray_for(1.2)
        end

        local result = emplace_ref(target, card, location, stay_flipped)
        if target == G.smsn_tray and card and card.ability and card.ability.set == 'berry' then
            if SMSN_request_berry_tutorial then SMSN_request_berry_tutorial() end

            local twisted_garden = G.P_CENTERS.v_smsn_twisted_garden
            if G.GAME and G.GAME.used_vouchers and G.GAME.used_vouchers.v_smsn_twisted_garden and
                twisted_garden and (not card.edition or not card.edition.negative) and
                not (card.edition and card.edition.berry_double) and
                SMODS.pseudorandom_probability(card, "smsn_twisted_garden", 1,
                    twisted_garden.config.extra.odds) then
                card:set_edition("e_negative", true)
                card:juice_up(0.5, 0.5)
            end
            if not card.edition then
                SMODS.calculate_context({ smsn_berry_added = card })
            end
        end
        return result
    end
end
