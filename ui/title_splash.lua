SMSN_TITLE_SPLASHES = {
    'k_smsn_title_splash_01',
    'k_smsn_title_splash_02',
    'k_smsn_title_splash_03',
    'k_smsn_title_splash_04',
    'k_smsn_title_splash_05',
    'k_smsn_title_splash_06',
    'k_smsn_title_splash_07',
    'k_smsn_title_splash_08',
    'k_smsn_title_splash_09',
    'k_smsn_title_splash_10',
    'k_smsn_title_splash_11',
    'k_smsn_title_splash_12',
    'k_smsn_title_splash_13',
    'k_smsn_title_splash_14',
}

SMSN_RARE_TITLE_SPLASHES = {
    'k_smsn_title_splash_rare_01',
    'k_smsn_title_splash_rare_02',
    'k_smsn_title_splash_rare_03',
    'k_smsn_title_splash_rare_04',
    'k_smsn_title_splash_rare_05',
}

local function pick_title_splash()
    if os.date('*t').month == 12 and os.date('*t').day == 16 then
        return 'k_smsn_title_splash_birthday'
    end

    G.smsn_splash_pool = math.random(64) == 1 and SMSN_RARE_TITLE_SPLASHES or SMSN_TITLE_SPLASHES
    G.smsn_splash_idx = math.random(#G.smsn_splash_pool)
    if #G.smsn_splash_pool > 1 and G.smsn_splash_pool[G.smsn_splash_idx] == SMSN_LAST_TITLE_SPLASH_KEY then
        G.smsn_splash_idx = (G.smsn_splash_idx % #G.smsn_splash_pool) + 1
    end
    SMSN_LAST_TITLE_SPLASH_KEY = G.smsn_splash_pool[G.smsn_splash_idx]
    return G.smsn_splash_pool[G.smsn_splash_idx]
end

function SMSN_create_title_splash()
    if G.SMSN_TITLE_SPLASH then
        G.SMSN_TITLE_SPLASH:remove()
    end

    G.smsn_splash_text = DynaText({
        string = { localize(pick_title_splash()) },
        colours = { HEX('FFD447') },
        shadow = true,
        text_outline = HEX('3B2108'),
        text_outline_scale = 0.8,
        text_rot = -0.045,
        scale = 0.48,
        spacing = 0.2,
        maxw = 4.6,
        silent = true,
        pop_in = 0,
    })

    G.SMSN_TITLE_SPLASH = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = 'cm', colour = G.C.CLEAR },
            nodes = { {
                n = G.UIT.O,
                config = { object = G.smsn_splash_text },
            } },
        },
        config = {
            align = 'cm',
            offset = { x = 4.75, y = -2.1 },
            major = G.SPLASH_LOGO,
            bond = 'Strong',
        },
    })
    G.SMSN_TITLE_SPLASH.smsn_text = G.smsn_splash_text
end

function SMSN_update_title_splash()
    if G.SMSN_TITLE_SPLASH and G.STAGE ~= G.STAGES.MAIN_MENU then
        G.SMSN_TITLE_SPLASH:remove()
        G.SMSN_TITLE_SPLASH = nil
    end
end