local function smsn_is_rambley_joker(center)
    return center.set == "Joker" and center.pools and center.pools.rambley
end

function SMODS.current_mod.calculate(self, context)
    if SMSN_runtime_event_context then
        SMSN_runtime_event_context(context)
    end

    if context.remove_playing_cards and context.removed and G.GAME then
        G.smsn_destroyed_sourdough = 0
        for _, playing_card in ipairs(context.removed) do
            if playing_card.config and playing_card.config.center and
                playing_card.config.center.key == "m_smsn_sourdough" and
                not playing_card.smsn_sourdough_counted then
                playing_card.smsn_sourdough_counted = true
                G.smsn_destroyed_sourdough = G.smsn_destroyed_sourdough + 1
            end
        end
        G.GAME.smsn_sourdough_destroyed =
            (G.GAME.smsn_sourdough_destroyed or 0) + G.smsn_destroyed_sourdough

        if SMSN_get_inquisition_history then
            SMSN_get_inquisition_history().destroyed_cards =
                SMSN_get_inquisition_history().destroyed_cards + #context.removed
        end
        if #context.removed > 0 and SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("destroy")
        end
    end

    -- Round, Hand, & Discard Tracking
    if G.GAME then
        if context.setting_blind then
            G.GAME.smsn_cards_discarded_this_round = 0
            G.GAME.smsn_rambley_fire_seen = nil
            G.GAME.smsn_rambley_no_discards_seen = nil
            if G.GAME.current_scoring_calculation and
                G.GAME.current_scoring_calculation.key == "smsn_rambley_multiply" then
                if SMODS.Scoring_Calculations[G.GAME.current_scoring_calculation.config.base_key or "multiply"] then
                    SMODS.set_scoring_calculation(G.GAME.current_scoring_calculation.config.base_key or "multiply")
                end
            end
        elseif context.before and context.full_hand then
            if SMSN_prepare_scoring_tray_sequence then
                SMSN_prepare_scoring_tray_sequence()
            end
            G.GAME.smsn_berry_activated_this_hand = false
            if SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("hand")
                if context.scoring_name and G.GAME.hands and G.GAME.hands[context.scoring_name]
                    and G.GAME.hands[context.scoring_name].played ~= nil then
                    G.smsn_is_least_played = true
                    for _, hand_data in pairs(G.GAME.hands) do
                        if hand_data.visible and (hand_data.played or 0) < G.GAME.hands[context.scoring_name].played then
                            G.smsn_is_least_played = false
                            break
                        end
                    end
                    if G.smsn_is_least_played then SMSN_rambley_companion_event("least_played") end
                end
            end
        elseif context.discard and context.other_card then
            G.GAME.smsn_cards_discarded_this_round =
                (G.GAME.smsn_cards_discarded_this_round or 0) + 1
        end
    end

    if context.initial_scoring_step and SMSN_finish_scoring_tray_phase then
        SMSN_finish_scoring_tray_phase('pre')
    elseif context.after and SMSN_finish_scoring_tray_phase then
        SMSN_finish_scoring_tray_phase(G.smsn_scoring_tray_phase)
    end

    if context.ante_change and context.ante_end and G.playing_cards then
        for _, playing_card in ipairs(G.playing_cards) do
            if playing_card.smsn_cassknows_debuff then
                playing_card.smsn_cassknows_debuff = nil
                SMODS.debuff_card(playing_card, false, "smsn_cassknows")
            end
        end
    end

    -- Shop & Buying Tracking (Unified Rambley + Ivory)
    if context.starting_shop and G.GAME then
        G.GAME.smsn_shop_purchase_made = false
        G.GAME.smsn_shop_rerolls_without_purchase = 0
        if SMSN_rambley_companion_event then SMSN_rambley_companion_event("shop") end
    elseif context.buying_card and G.GAME then
        G.GAME.smsn_shop_purchase_made = true
        G.GAME.smsn_shop_rerolls_without_purchase = 0
        if context.card then context.card.smsn_bought_this_shop = true end

        if context.card and context.card.config and context.card.config.center then
            if SMSN_get_inquisition_history then
                G.smsn_bought_entry = {
                    id = context.card.config.center.key,
                    text = localize {
                        type = "name_text",
                        key = context.card.config.center.key,
                        set = context.card.config.center.set,
                    },
                }
                if context.card.config.center.set == "Joker" then
                    SMSN_get_inquisition_history().first_joker_bought =
                        SMSN_get_inquisition_history().first_joker_bought or G.smsn_bought_entry
                    SMSN_get_inquisition_history().last_joker_bought = G.smsn_bought_entry
                elseif context.card.config.center.set == "Voucher" then
                    SMSN_get_inquisition_history().first_voucher =
                        SMSN_get_inquisition_history().first_voucher or G.smsn_bought_entry
                end
            end

            if context.card.config.center.key == "c_smsn_rambleberry" and SMSN_rambley_companion_event then
                SMSN_rambley_companion_event("buy_rambleberry")
                if context.card.edition and context.card.edition.negative then
                    SMSN_rambley_companion_event("negative_rambleberry")
                end
            elseif SMSN_rambley_companion_event then
                if context.card.config.center.key == "j_smsn_legendaryrambley" then
                    SMSN_rambley_companion_event("legendary_buy")
                elseif smsn_is_rambley_joker(context.card.config.center) then
                    SMSN_rambley_companion_event("joker_buy")
                end
                if context.card.config.center.set == "Voucher" then
                    SMSN_rambley_companion_event("voucher")
                end
            end
        end

        if G.E_MANAGER and SMSN_rambley_companion_event then
            G.E_MANAGER:add_event(Event({
                func = function()
                    if G.GAME and G.GAME.dollars == 0 and not G.GAME.smsn_rambley_broke_seen then
                        G.GAME.smsn_rambley_broke_seen = true
                        SMSN_rambley_companion_event("broke")
                    end
                    G.smsn_rambley_kinds = {}
                    for _, joker in ipairs(G.jokers and G.jokers.cards or {}) do
                        if joker.config and smsn_is_rambley_joker(joker.config.center) then
                            G.smsn_rambley_kinds[joker.config.center.key] = true
                        end
                    end
                    G.smsn_rambley_kind_count = 0
                    for _ in pairs(G.smsn_rambley_kinds) do
                        G.smsn_rambley_kind_count = G.smsn_rambley_kind_count + 1
                    end
                    if G.smsn_rambley_kind_count >= 2 and not G.GAME.smsn_two_rambleys_seen then
                        G.GAME.smsn_two_rambleys_seen = true
                        SMSN_rambley_companion_event("two_rambleys")
                    end
                    return true
                end,
            }))
        end
    end

    if context.pre_discard and G.GAME and SMSN_rambley_companion_event then
        SMSN_rambley_companion_event("discard")
        G.E_MANAGER:add_event(Event({
            func = function()
                if G.GAME.current_round and G.GAME.current_round.discards_left == 0
                    and not G.GAME.smsn_rambley_no_discards_seen then
                    G.GAME.smsn_rambley_no_discards_seen = true
                    SMSN_rambley_companion_event("no_discards")
                end
                return true
            end,
        }))
    end

    if context.reroll_shop and G.GAME then
        G.GAME.smsn_shop_rerolls_without_purchase =
            (G.GAME.smsn_shop_rerolls_without_purchase or 0) + 1
        if G.GAME.smsn_shop_rerolls_without_purchase >= 10
            and not G.GAME.smsn_rambley_reroll_10_seen
            and SMSN_rambley_companion_event then
            G.GAME.smsn_rambley_reroll_10_seen = true
            SMSN_rambley_companion_event("reroll_10")
        end
        if G.E_MANAGER and SMSN_rambley_companion_event then
            G.E_MANAGER:add_event(Event({
                func = function()
                    if G.GAME and G.GAME.dollars == 0 and not G.GAME.smsn_rambley_broke_seen then
                        G.GAME.smsn_rambley_broke_seen = true
                        SMSN_rambley_companion_event("broke")
                    end
                    return true
                end,
            }))
        end
    end

    -- Selling Cards (Unified Rambley + Ivory)
    if context.selling_card and context.card and G.GAME then
        if context.card.config and context.card.config.center
            and context.card.config.center.set == "Joker" and SMSN_get_inquisition_history then
            G.smsn_sold_entry = {
                id = context.card.config.center.key,
                text = localize { type = "name_text", key = context.card.config.center.key, set = "Joker" },
            }
            SMSN_get_inquisition_history().first_joker_sold =
                SMSN_get_inquisition_history().first_joker_sold or G.smsn_sold_entry
            SMSN_get_inquisition_history().last_joker_sold = G.smsn_sold_entry
        end

        if SMSN_rambley_companion_event then
            if context.card.smsn_bought_this_shop then
                SMSN_rambley_companion_event("instant_sell")
            elseif context.card.config and context.card.config.center
                and context.card.config.center.key == "j_smsn_legendaryrambley" then
                SMSN_rambley_companion_event("legendary_sell")
            elseif context.card.config and smsn_is_rambley_joker(context.card.config.center) then
                SMSN_rambley_companion_event("rambley_sell")
            elseif context.card.config and context.card.config.center
                and context.card.config.center.set == "Joker" then
                SMSN_rambley_companion_event("sell")
            end
        end
    end

    if context.ending_shop and G.jokers then
        for _, joker in ipairs(G.jokers.cards) do
            joker.smsn_bought_this_shop = nil
        end
    end

    -- Booster Packs (Unified Rambley + Ivory)
    if context.open_booster then
        if SMSN_get_inquisition_history and context.card then
            SMSN_get_inquisition_history().booster_counts[context.card.config.center.kind] =
                (SMSN_get_inquisition_history().booster_counts[context.card.config.center.kind] or 0) + 1
            SMSN_get_inquisition_history().booster_groups[context.card.config.center.kind] =
                context.card.config.center.group_key
        end
        if SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("booster")
        end
    end

    -- Skipped Blinds (Unified Rambley + Ivory)
    if context.skip_blind then
        if SMSN_get_inquisition_history then
            SMSN_get_inquisition_history().skipped_blinds =
                SMSN_get_inquisition_history().skipped_blinds + 1
        end
        if SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("skip", true)
        end
    end

    if context.setting_blind and context.blind and context.blind.boss
        and SMSN_rambley_companion_event then
        if context.blind.key == "bl_smsn_ringtail" then
            SMSN_rambley_companion_event("ringtail")
        else
            SMSN_rambley_companion_event("boss")
        end
    end

    -- Boss Defeat & Round End (Unified Rambley + Ivory)
    if context.end_of_round and context.beat_boss and not context.game_over then
        if SMSN_get_inquisition_history and G.GAME and G.GAME.blind and G.GAME.blind.config
            and G.GAME.blind.config.blind then
            SMSN_get_inquisition_history().boss_by_ante[G.GAME.round_resets.ante] = {
                id = G.GAME.blind.config.blind.key,
                text = localize { type = "name_text", key = G.GAME.blind.config.blind.key, set = "Blind" },
            }
            SMSN_get_inquisition_history().last_boss_hand = G.GAME.last_hand_played
        end
        if SMSN_rambley_companion_event then
            if G.GAME and G.GAME.blind and G.GAME.blind.config
                and G.GAME.blind.config.blind and G.GAME.blind.config.blind.key == "bl_smsn_ringtail" then
                SMSN_rambley_companion_event("ringtail_win")
            else
                SMSN_rambley_companion_event("boss_win")
            end
        end
    end

    if context.end_of_round and context.main_eval and not context.game_over
        and G.GAME and G.GAME.blind and SMSN_rambley_companion_event then
        if (G.GAME.blind.chips or 0) > 0 and (G.GAME.chips or 0) == G.GAME.blind.chips then
            SMSN_rambley_companion_event("exact_score")
        elseif ((G.GAME.current_round and G.GAME.current_round.hands_left) or 0) == 0 then
            SMSN_rambley_companion_event("last_hand_win")
        elseif ((G.GAME.current_round and G.GAME.current_round.hands_played) or 0) == 1 then
            SMSN_rambley_companion_event("one_hand")
        end
    end

    if context.after and G.GAME and G.GAME.blind and not G.GAME.smsn_rambley_fire_seen
        and (G.GAME.chips or 0) >= (G.GAME.blind.chips or math.huge)
        and SMSN_rambley_companion_event then
        G.GAME.smsn_rambley_fire_seen = true
        SMSN_rambley_companion_event("fire")
    end

    if context.first_hand_drawn and SMSN_rambley_companion_event then
        SMSN_rambley_companion_event("special")
    end

    -- Honey Seal & Foil Tag draw trigger
    if (context.first_hand_drawn or context.other_drawn) and G.GAME and G.GAME.tags then
        G.smsn_queued_tags = {}
        for _, tag in ipairs(G.GAME.tags) do
            if (tag.key == "tag_smsn_honey_seal" or tag.key == "tag_smsn_foil") and not tag.triggered then
                G.smsn_queued_tags[#G.smsn_queued_tags + 1] = tag
            end
        end
        for _, tag in ipairs(G.smsn_queued_tags) do
            tag:apply_to_run({ type = "smsn_cards_drawn" })
        end
    end

    if context.prevent_tag_trigger and
        context.prevent_tag_trigger.key == "tag_double" and
        context.other_context and context.other_context.type == "tag_add" and
        context.other_context.tag and
        (context.other_context.tag.key == "tag_smsn_honey_seal" or
            context.other_context.tag.key == "tag_smsn_foil") then
        return { prevent_trigger = true }
    end

    -- Berry Activation
    if context.berry_activate and context.berry_activate.ability.set == "berry" then
        G.GAME.smsn_berry_activated_this_hand = true
        G.GAME.last_used_berry = context.berry_activate.config.center.key
        if context.berry_activate.config.center.key == "c_smsn_rambleberry"
            and SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("use_rambleberry")
        end
    end

    -- Consumable Usage (Unified Rambley + Ivory)
    if context.using_consumeable and context.consumeable then
        if SMSN_get_inquisition_history and context.consumeable.config and context.consumeable.config.center then
            SMSN_get_inquisition_history().first_consumable[context.consumeable.config.center.set] =
                SMSN_get_inquisition_history().first_consumable[context.consumeable.config.center.set] or {
                    id = context.consumeable.config.center.key,
                    text = localize {
                        type = "name_text",
                        key = context.consumeable.config.center.key,
                        set = context.consumeable.config.center.set,
                    },
                }
        end
        if context.consumeable.config and context.consumeable.config.center
            and context.consumeable.config.center.key == "c_smsn_cuff"
            and SMSN_rambley_companion_event then
            SMSN_rambley_companion_event("critter_cuff", true)
        end
    end
end
