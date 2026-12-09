
local function visible_achievement(definition)
    definition.hidden_name = false
    definition.hidden_text = false
    definition.bypass_all_unlocked = true
    SMODS.Achievement(definition)
end

local function has_five_gold_cards_in_hand()
    if not (G.hand and G.hand.cards) then return false end
    G.smsn_ach_gold = 0
    for _, card in ipairs(G.hand.cards) do
        if SMODS.has_enhancement(card, "m_gold") then
            G.smsn_ach_gold = G.smsn_ach_gold + 1
            if G.smsn_ach_gold >= 5 then return true end
        end
    end
    return false
end

local function has_glazed_glass_card()
    for _, card in ipairs(G.playing_cards or {}) do
        if card.edition and G.P_CENTERS[card.edition.key]
            and G.P_CENTERS[card.edition.key].pools
            and G.P_CENTERS[card.edition.key].pools.Glaze
            and SMODS.has_enhancement(card, "m_glass") then
            return true
        end
    end
    return false
end

visible_achievement {
    key = "dethroning_the_vaguepost_king",
    atlas = "jokers",
    pos = { x = 5, y = 3 },
    unlock_condition = function(self, args)
        return args.type == "win" and ((SMODS.Mods.SMSN and SMODS.Mods.SMSN.config) or SMODS.current_mod.config).silly_descriptions == false
    end,
}

visible_achievement {
    key = "berry_good_run",
    atlas = "berries",
    pos = { x = 1, y = 0 },
    unlock_condition = function(self, args)
        return args.type == "smsn_berry_used" and G.GAME and (G.GAME.smsn_berries_used or 0) >= 10
    end,
}

visible_achievement {
    key = "the_sweet_life",
    atlas = "jokers",
    pos = { x = 5, y = 3 },
    unlock_condition = function(self, args)
        return args.type == "round_win" and has_five_gold_cards_in_hand()
    end,
}

visible_achievement {
    key = "vintage_reserve",
    atlas = "berries",
    pos = { x = 1, y = 6 },
    unlock_condition = function(self, args)
        return args.type == "smsn_berry_used" and args.max_fermentation == true
    end,
}

visible_achievement {
    key = "stained_glass",
    atlas = "centers",
    pos = { x = 0, y = 0 },
    unlock_condition = function(self, args)
        return (args.type == "have_edition" or args.type == "modify_deck") and has_glazed_glass_card()
    end,
}

visible_achievement {
    key = "yes_get_fatter",
    atlas = "berries",
    pos = { x = 0, y = 7 },
    unlock_condition = function(self, args)
        return args.type == "smsn_locoroco_max_size"
    end,
}

if not SMSN_achievement_hooks_installed then
    SMSN_achievement_hooks_installed = true
    local use_consumeable_ref = Card.use_consumeable
    function Card:use_consumeable(area, copier)
        local is_berry = self.ability and self.ability.set == "berry"
        local berry_key = is_berry and self.config and self.config.center and self.config.center.key
        local max_fermentation = is_berry and type(self.ability.extra) == "table"
            and self.ability.extra.max_fermentation
            and self.ability.extra.fermented
            and self.ability.extra.fermented >= self.ability.extra.max_fermentation or false

        local result = use_consumeable_ref(self, area, copier)

        if is_berry and G.GAME then
            if G.GAME.smsn_berry_use_ante ~= (G.GAME.round_resets and G.GAME.round_resets.ante or 0) then
                G.GAME.smsn_berry_use_ante = G.GAME.round_resets and G.GAME.round_resets.ante or 0
                G.GAME.smsn_berries_used_this_ante = 0
            end

            G.GAME.smsn_berries_used = (G.GAME.smsn_berries_used or 0) + 1
            G.GAME.smsn_berries_used_this_ante = (G.GAME.smsn_berries_used_this_ante or 0) + 1

            if berry_key == "c_smsn_rambleberry" then
                G.GAME.smsn_rambleberries_used = (G.GAME.smsn_rambleberries_used or 0) + 1
                if G.GAME.smsn_rambleberries_used >= 3
                    and not G.GAME.smsn_rambley_three_berries_seen
                    and SMSN_rambley_companion_event then
                    G.GAME.smsn_rambley_three_berries_seen = true
                    SMSN_rambley_companion_event("three_rambleberries")
                end
            end

            if max_fermentation then
                G.GAME.smsn_max_fermentation_berries_used =
                    (G.GAME.smsn_max_fermentation_berries_used or 0) + 1
                if SMSN_rambley_companion_event then
                    SMSN_rambley_companion_event("vintage_berry")
                end
            end

            check_for_unlock {
                type = "smsn_berry_used",
                berry = self,
                max_fermentation = max_fermentation,
            }
        end

        return result
    end
end