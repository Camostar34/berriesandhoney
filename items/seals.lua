-- seals.lua
SMODS.Seal {
    key = 'freshness',
    atlas = "seals",
    pos = { x = 0, y = 0 },
    badge_colour = G.C.BLUE,
    calculate = function(self, card, context)
        if context.before and context.cardarea == G.hand and SMSN_has_berry_space() then
            G.GAME.smsn_berry_buffer = (G.GAME.smsn_berry_buffer or 0) + 1
            G.E_MANAGER:add_event(Event({
                trigger = 'before',
                delay = 0.0,
                func = function()
                    SMSN_create_random_berry('freshness_seal', nil, true)
                    G.GAME.smsn_berry_buffer = math.max(0, (G.GAME.smsn_berry_buffer or 1) - 1)
                    return true
                end,
            }))
            return { message = localize('k_plus_berry'), colour = G.C.PURPLE }
        end
    end,
}