-- sounds.lua
SMODS.Sound {
    key = "music_berryboost",
    path = "smsn_berrybooster.ogg",
    pitch = 1,
    sync = true,
    select_music_track = function()
        return (G.pack_cards and G.pack_cards.cards and G.pack_cards.cards[1]
            and G.pack_cards.cards[1].ability and G.pack_cards.cards[1].ability.set == "berry") and 10 or false
    end,
}

SMODS.Sound {
    key = "prize_bubble",
    path = "smsn_prize_bubble.wav",
}

for _, key in ipairs({
    "rambley_congrats",
    "rambley_dontilookadorable",
    "rambley_hereyagobuddy",
    "rambley_heybuddyconcerned",
    "rambley_hithere",
    "rambley_hooraygreatwork",
    "rambley_imrambley",
    "rambley_introduction",
    "rambley_rambleberriesfavorite",
    "rambley_uhoh",
    "rambley_welllookatthat",
    "rambley_wheredyougetthat",
}) do
    SMODS.Sound { key = key, path = key .. ".ogg" }
end

SMODS.Sound {
    key = "music_dimanche",
    path = "smsn_dimanche.ogg",
    pitch = 1,
    outside_music = true,
    sync = true,
    loop_start = 80133,
    loop_end = 208908,
    bpm = 164,
    beat_offset = 0,
    dance_intensity = 0.8,
    dance_alternate = true,
    dance_soft_intensity = 0.6,
    select_music_track = function()
        return SMSN_audio_enabled("outside_game_music") and G.STAGE == G.STAGES.MAIN_MENU
    end,
}