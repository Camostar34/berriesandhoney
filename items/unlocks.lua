
function SMSN_current_deck_key()
    return G.GAME and G.GAME.selected_back and G.GAME.selected_back.effect
        and G.GAME.selected_back.effect.center and G.GAME.selected_back.effect.center.key
end

function SMSN_has_owned_joker_in_pool(pool_key)
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if card.config and card.config.center and card.config.center.key
            and card.config.center.key:match("^j_smsn_")
            and card.config.center.pools and card.config.center.pools[pool_key] then
            return true
        end
    end
    return false
end

function SMSN_count_gold_cards_in_deck()
    G.smsn_gold_deck_count = 0
    for _, card in ipairs(G.playing_cards or {}) do
        if SMODS.has_enhancement(card, "m_gold") then
            G.smsn_gold_deck_count = G.smsn_gold_deck_count + 1
        end
    end
    return G.smsn_gold_deck_count
end

if not SMSN_unlock_hooks_installed then
    SMSN_unlock_hooks_installed = true
    local update_game_over_ref = Game.update_game_over
    function Game:update_game_over(dt)
        if G.GAME and not G.GAME.smsn_loss_unlock_checked then
            G.GAME.smsn_loss_unlock_checked = true
            check_for_unlock { type = "smsn_run_lost" }
        end
        return update_game_over_ref(self, dt)
    end
end