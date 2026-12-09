-- locoroco.lua
SMSN_LOCOROCO_MAX_SIZE_USES = 10

SMSN_LOCOROCO_DIRECT_SCORE_KEYS = {
    score = true,
    h_score = true,
    xscore = true,
    x_score = true,
    h_xscore = true,
    h_x_score = true,
}

SMSN_LOCOROCO_LEGACY_MESSAGES = {
    chip_mod = { positive = "a_chips", negative = "a_chips_minus", absolute = true },
    Xchip_mod = { positive = "a_xchips", negative = "a_xchips_minus", absolute = true },
    mult_mod = { positive = "a_mult", negative = "a_mult_minus", absolute = true },
    Xmult_mod = { positive = "a_xmult", negative = "a_xmult_minus" },
}

local function is_scoring_key(key)
    return SMSN_LOCOROCO_DIRECT_SCORE_KEYS[key]
        or (SMODS.Scoring_Parameter_Calculation and SMODS.Scoring_Parameter_Calculation[key] ~= nil)
end

local function legacy_message(key, amount)
    if not SMSN_LOCOROCO_LEGACY_MESSAGES[key] then return end
    return localize {
        type = "variable",
        key = amount > 0 and SMSN_LOCOROCO_LEGACY_MESSAGES[key].positive or SMSN_LOCOROCO_LEGACY_MESSAGES[key].negative,
        vars = { SMSN_LOCOROCO_LEGACY_MESSAGES[key].absolute and math.abs(amount) or amount },
    }
end

local function scaled_effect_copy(effect, multiplier, copies)
    if type(effect) ~= "table" then return effect end
    copies = copies or {}
    if copies[effect] then return copies[effect] end

    local scaled = {}
    copies[effect] = scaled
    for key, value in pairs(effect) do scaled[key] = value end
    setmetatable(scaled, getmetatable(effect))
    if type(effect.extra) == "table" then
        scaled.extra = scaled_effect_copy(effect.extra, multiplier, copies)
    end

    local had_message = scaled.message ~= nil
    local legacy_key
    local scaled_score = false
    for key, value in pairs(scaled) do
        if is_scoring_key(key) then
            scaled[key] = value * multiplier
            scaled_score = true
            if SMSN_LOCOROCO_LEGACY_MESSAGES[key] then legacy_key = key end
        end
    end

    if legacy_key and had_message then
        scaled.message = legacy_message(legacy_key, scaled[legacy_key])
    elseif scaled_score and had_message then
        scaled.message = nil
    end

    return scaled
end

local function visual_factor(applications)
    return 1 + 0.28 * (1 - 0.75 ^ math.min(applications, SMSN_LOCOROCO_MAX_SIZE_USES))
end

local function ease_out_elastic(progress)
    if progress == 0 or progress == 1 then return progress end
    return 2 ^ (-10 * progress) * math.sin((progress * 10 - 0.75) * (2 * math.pi / 3)) + 1
end

local function format_growth(multiplier)
    if multiplier < 1000 then
        return tostring(math.floor(multiplier * 1000 + 0.5) / 1000)
    end
    return number_format(multiplier)
end

function SMSN_apply_locoroco_growth(card, amount)
    if not (card and card.ability and card.ability.set == "Joker") then return end

    card.ability.smsn_locoroco_growth = (card.ability.smsn_locoroco_growth or 1) * amount
    card.ability.smsn_locoroco_applications = (card.ability.smsn_locoroco_applications or 0) + 1

    card.smsn_locoroco_base_scale = card.smsn_locoroco_base_scale or (card.T and card.T.scale) or 0.95
    card.smsn_locoroco_animation = {
        from = (card.T and card.T.scale) or card.smsn_locoroco_base_scale,
        to = card.smsn_locoroco_base_scale * visual_factor(card.ability.smsn_locoroco_applications),
        elapsed = 0,
        duration = 0.85,
    }

    if card.ability.smsn_locoroco_applications == SMSN_LOCOROCO_MAX_SIZE_USES then
        check_for_unlock { type = "smsn_locoroco_max_size", card = card }
    end
end

if not SMSN_locoroco_hooks_installed then
    SMSN_locoroco_hooks_installed = true

    local calculate_joker_ref = Card.calculate_joker
    function Card:calculate_joker(context, ...)
        local effect, triggered = calculate_joker_ref(self, context, ...)
        if self.ability and self.ability.set == "Joker" and self.ability.smsn_locoroco_growth
            and self.ability.smsn_locoroco_growth ~= 1 then
            effect = scaled_effect_copy(effect, self.ability.smsn_locoroco_growth)
        end
        return effect, triggered
    end

    local card_update_ref = Card.update
    function Card:update(dt)
        local ret = card_update_ref(self, dt)
        if not (self.ability and (self.ability.smsn_locoroco_applications or 0) > 0 and self.T) then
            return ret
        end

        self.smsn_locoroco_base_scale = self.smsn_locoroco_base_scale or self.T.scale or 0.95
        if self.smsn_locoroco_animation then
            self.smsn_locoroco_animation.elapsed = math.min(
                self.smsn_locoroco_animation.elapsed + dt,
                self.smsn_locoroco_animation.duration
            )
            if self.smsn_locoroco_animation.elapsed >= self.smsn_locoroco_animation.duration then
                self.T.scale = self.smsn_locoroco_animation.to
                self.smsn_locoroco_animation = nil
            else
                self.T.scale = self.smsn_locoroco_animation.from
                    + (self.smsn_locoroco_animation.to - self.smsn_locoroco_animation.from)
                    * ease_out_elastic(self.smsn_locoroco_animation.elapsed / self.smsn_locoroco_animation.duration)
            end
        else
            self.T.scale = self.smsn_locoroco_base_scale * visual_factor(self.ability.smsn_locoroco_applications)
        end
        return ret
    end

    local generate_ability_ui_ref = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(vars_only)
        local ui = generate_ability_ui_ref(self, vars_only)
        if not vars_only and self.ability and self.ability.smsn_locoroco_growth
            and self.ability.smsn_locoroco_growth ~= 1 and type(ui) == "table" and ui.info then
            generate_card_ui(
                { set = "Other", key = "smsn_locoroco_growth" },
                ui,
                { format_growth(self.ability.smsn_locoroco_growth) }
            )
        end
        return ui
    end
end