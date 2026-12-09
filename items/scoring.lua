SMODS.Scoring_Parameter {
    key = "rambley_xscore",
    default_value = 1,
    juice_on_update = true,
    colour = HEX("A590AC"),
    calculation_keys = { "rambley_xscore" },

    modify = function(self, factor)
        self.current = (self.current or self.default_value) * factor
        update_hand_text({ delay = 0 }, { [self.key] = self.current })
    end,

    calc_effect = function(self, effect, scored_card, key, amount, from_edition)
        if key ~= "rambley_xscore" or not amount or amount == 1 then return end
        if effect.card and effect.card ~= scored_card then juice_card(effect.card) end

        if not G.GAME.current_scoring_calculation or
            G.GAME.current_scoring_calculation.key ~= "smsn_rambley_multiply" then
            G.smsn_sc_chips = SMODS.get_scoring_parameter("chips")
            G.smsn_sc_mult = SMODS.get_scoring_parameter("mult")
            SMODS.set_scoring_calculation("smsn_rambley_multiply")
            update_hand_text({ delay = 0 }, {
                chips = G.smsn_sc_chips,
                mult = G.smsn_sc_mult,
                [self.key] = self.current,
            })
        end
        self:modify(amount)

        if not effect.remove_default_message then
            card_eval_status_text(
                effect.message_card or effect.juice_card or scored_card or effect.card or effect.focus,
                from_edition and "jokers" or "extra",
                nil,
                percent,
                nil,
                {
                    message = localize { type = "variable", key = "a_xscore", vars = { math.abs(amount) } },
                    colour = from_edition and G.C.EDITION or self.colour,
                    edition = from_edition or nil,
                }
            )
        end
        return true
    end,
}

G.FUNCS.smsn_rambley_score_entrance = function(e)
    if e.config.smsn_entrance_played then return end
    e.config.smsn_entrance_played = true
    if G.SETTINGS.reduced_motion then return end
    e.alignment.offset.x = 0.55
    e:juice_up(0.28, 0)

    G.E_MANAGER:add_event(Event({
        trigger = "ease",
        timer = "REAL",
        blocking = false,
        blockable = false,
        ref_table = e.alignment.offset,
        ref_value = "x",
        ease_to = -0.06,
        delay = 0.16,
        type = "inquad",
    }))
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        timer = "REAL",
        delay = 0.16,
        blocking = false,
        blockable = false,
        func = function()
            G.E_MANAGER:add_event(Event({
                trigger = "ease",
                timer = "REAL",
                blocking = false,
                blockable = false,
                ref_table = e.alignment.offset,
                ref_value = "x",
                ease_to = 0,
                delay = 0.08,
                type = "inquad",
            }))
            return true
        end,
    }))
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        timer = "REAL",
        delay = 0.06,
        blocking = false,
        blockable = false,
        func = function()
            if not G.HUD then return true end
            if G.HUD:get_UIE_by_ID("hand_smsn_rambley_operator_container") then
                G.HUD:get_UIE_by_ID("hand_smsn_rambley_operator_container"):juice_up(0.38, 0)
            end
            if G.HUD:get_UIE_by_ID("hand_smsn_rambley_xscore_container") then
                G.HUD:get_UIE_by_ID("hand_smsn_rambley_xscore_container"):juice_up(0.52, 0.02)
            end
            play_sound("button", 1.18, 0.35)
            return true
        end,
    }))
end

SMODS.Scoring_Calculation {
    key = "rambley_multiply",
    parameters = { "chips", "mult", "smsn_rambley_xscore" },

    init = function()
        return {
            base_key = G.GAME.current_scoring_calculation
                and G.GAME.current_scoring_calculation.key ~= "smsn_rambley_multiply"
                and G.GAME.current_scoring_calculation.key or "multiply",
            base_config = G.GAME.current_scoring_calculation and G.GAME.current_scoring_calculation.config or {},
        }
    end,

    func = function(self, chips, mult, flames)
        G.smsn_sc_base = SMODS.Scoring_Calculations[self.config.base_key]
        G.smsn_sc_val = chips * mult
        if G.smsn_sc_base and G.smsn_sc_base.key ~= "smsn_rambley_multiply" then
            self.smsn_base_calculation = self.smsn_base_calculation or
                setmetatable({ config = self.config.base_config or {} }, { __index = G.smsn_sc_base })
            G.smsn_sc_val = self.smsn_base_calculation:func(chips, mult, flames)
        end
        return G.smsn_sc_val * SMODS.get_scoring_parameter("smsn_rambley_xscore", flames)
    end,

    replace_ui = function(self)
        G.smsn_sc_base = SMODS.Scoring_Calculations[self.config.base_key]
        G.smsn_sc_op = G.smsn_sc_base and G.smsn_sc_base.text or "X"
        G.smsn_sc_col = G.smsn_sc_base and G.smsn_sc_base.colour or G.C.RED
        if type(G.smsn_sc_op) == "function" then G.smsn_sc_op = G.smsn_sc_op(self.smsn_base_calculation or G.smsn_sc_base) end
        if type(G.smsn_sc_col) == "function" then G.smsn_sc_col = G.smsn_sc_col(self.smsn_base_calculation or G.smsn_sc_base) end

        return {
            n = G.UIT.R,
            config = {
                align = "cm",
                minh = 0.85,
                padding = 0.03,
                id = "hand_smsn_rambley_score_row",
                func = "smsn_rambley_score_entrance",
            },
            nodes = {
                {
                    n = G.UIT.C,
                    config = { align = "cm", id = "hand_chips_container" },
                    nodes = {
                        SMODS.GUI.score_container { type = "chips", text = "chip_text", align = "cm", scale = 0.25, w = 0.95, h = 0.72 },
                    },
                },
                {
                    n = G.UIT.C,
                    config = { align = "cm", id = "hand_operator_container" },
                    nodes = {
                        { n = G.UIT.T, config = { text = G.smsn_sc_op, lang = G.LANGUAGES["en-us"], scale = 0.5, colour = G.smsn_sc_col, shadow = true } },
                    },
                },
                {
                    n = G.UIT.C,
                    config = { align = "cm", id = "hand_mult_container" },
                    nodes = {
                        SMODS.GUI.score_container { type = "mult", align = "cm", scale = 0.25, w = 0.95, h = 0.72 },
                    },
                },
                {
                    n = G.UIT.C,
                    config = { align = "cm", id = "hand_smsn_rambley_operator_container" },
                    nodes = {
                        { n = G.UIT.T, config = { text = "X", lang = G.LANGUAGES["en-us"], scale = 0.5, colour = SMODS.Scoring_Parameters["smsn_rambley_xscore"].colour, shadow = true } },
                    },
                },
                {
                    n = G.UIT.C,
                    config = { align = "cm", id = "hand_smsn_rambley_xscore_container" },
                    nodes = {
                        SMODS.GUI.score_container { type = "smsn_rambley_xscore", align = "cm", scale = 0.25, w = 0.95, h = 0.72 },
                    },
                },
            },
        }
    end,
}

function Card:get_bonus_rambley_xscore()
    if self.debuff then return 0 end
    return SMODS.multiplicative_stacking(1, self.ability.smsn_perma_rambley_xscore or 0)
end

if not SMSN_scoring_hooks_installed then
    SMSN_scoring_hooks_installed = true
    local localize_perma_bonuses_ref = SMODS.localize_perma_bonuses
    function SMODS.localize_perma_bonuses(specific_vars, desc_nodes)
        localize_perma_bonuses_ref(specific_vars, desc_nodes)
        if specific_vars and specific_vars.bonus_rambley_xscore then
            localize {
                type = "other",
                key = "smsn_card_extra_rambley_xscore",
                nodes = desc_nodes,
                vars = { specific_vars.bonus_rambley_xscore },
            }
        end
    end
end