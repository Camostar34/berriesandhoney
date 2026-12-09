-- Ivory Inquisition

SMSN_IVORY_CONFIG = {
    timer = 10,
    transition_in = 0.46,
    reveal_hang = 2,
    button_reveal_delay = 0.27,
    button_stagger = 0.075,
    button_fade_duration = 0.1,
}

SMSN_INQUISITION_OC_TRIVIA = {
    {
        tier = "easy",
        joker = "j_smsn_samson",
        prompt = "What is Samson's species?",
        correct = { "Bugbear" },
        wrong = { "Harpy", "Golem", "Elf", "Ox", "Dragon", "Dog", "Fox", "Cat", "Snail", "Rat", "Bear", "Cake", "Strawberry", "Pain", "Slime" },
    },
    {
        tier = "easy",
        joker = "j_smsn_samson",
        prompt = "What does Samson like to eat?",
        correct = { "Honey" },
        wrong = { "Dog food", "Drain cleaner", "Glitter", "Okra", "Tree bark" },
    },
    {
        tier = "easy",
        joker = "j_smsn_samson",
        prompt = "What is Samson covered in?",
        correct = { "Fur" },
        wrong = { "Feathers", "Scales", "Slime", "Stone", "Tree bark" },
    },
    {
        tier = "medium",
        joker = "j_smsn_samson",
        prompt = "How much does Samson love cuddles?",
        all_correct = true,
        correct = { "A lot!", "Too much", "An un-bear-lievable amount", "Yes", "Beary much!" },
    },
    -- Keep Hercule and Emmy trivia disabled since im too lazy to do their sprites. 
    --[=[
    {
        tier = "easy",
        joker = "j_smsn_hercule",
        prompt = "What is Hercule's species?",
        correct = { "Bunny", "Rabbit" },
        wrong = { "Harpy", "Golem", "Elf", "Ox", "Dragon", "Dog", "Fox", "Cat", "Snail", "Rat", "Bear", "Cake", "Strawberry", "Pain", "Slime" },
    },
    {
        tier = "easy",
        joker = "j_smsn_hercule",
        prompt = "What kind of ears does Hercule have?",
        correct = { "Lop ears" },
        wrong = { "Pointed ears", "Cat ears", "Antennae", "Horns" },
    },
    {
        tier = "easy",
        joker = "j_smsn_hercule",
        prompt = "What is on Hercule's sweater?",
        correct = { "A broken heart" },
        wrong = { "A sun", "A skull", "A flower", "A star", "A strawberry" },
    },
    {
        tier = "easy",
        joker = "j_smsn_hercule",
        prompt = "What is Hercule wearing over his sweater?",
        correct = { "An oversized jacket" },
        wrong = { "A cape", "A suit of armor", "A lab coat", "A poncho", "A bathrobe", "A blanket" },
    },
    {
        tier = "medium",
        joker = "j_smsn_hercule",
        prompt = "What Breed of Rabbit is Hercule?",
        all_correct = true,
        correct = { "Potato", "Floofy Baby", "Banana Bread", "Chubby Bwunny", "Toasted Marshmellow", "Fluffy Wuffy", "Holy Dewlap" },
    },
    {
        tier = "easy",
        joker = "j_smsn_emmy",
        prompt = "What is Emmy's species?",
        correct = { "Bird" },
        wrong = { "Harpy", "Golem", "Elf", "Ox", "Dragon", "Dog", "Fox", "Cat", "Snail", "Rat", "Bear", "Cake", "Strawberry", "Pain", "Slime" },
    },
    {
        tier = "easy",
        joker = "j_smsn_emmy",
        prompt = "What does Emmy wear on her head?",
        correct = { "Sunhat" },
        wrong = { "A crown", "A helmet", "A chef's hat", "A baseball cap", "A traffic cone", "A lampshade" },
    },
    {
        tier = "medium",
        joker = "j_smsn_emmy",
        prompt = "What is Emmy's occupation?",
        correct = { "Witch/Baker" },
        wrong = { "Astronaut", "Lawyer", "Bard", "Paladin", "Teacher" },
    },
    ]=]
}

function SMSN_get_inquisition_history()
    G.GAME.smsn_inquisition_history = G.GAME.smsn_inquisition_history or {
        first_hand = nil,
        first_hand_ante = {},
        first_joker_bought = nil,
        last_joker_bought = nil,
        first_joker_sold = nil,
        last_joker_sold = nil,
        first_voucher = nil,
        first_consumable = {},
        booster_counts = {},
        booster_groups = {},
        last_tag = nil,
        skipped_blinds = 0,
        destroyed_cards = 0,
        boss_by_ante = {},
        last_boss_hand = nil,
        question_index = 0,
        first_question = nil,
        previous_selection = nil,
    }
    return G.GAME.smsn_inquisition_history
end

function SMSN_reset_inquisition_session()
    SMSN_get_inquisition_history().question_index = 0
    SMSN_get_inquisition_history().first_question = nil
    SMSN_get_inquisition_history().previous_selection = nil
end

function SMSN_inquisition_is_active()
    return G.GAME.blind and not G.GAME.blind.disabled
        and G.GAME.blind.config.blind.key == "bl_smsn_ivory_inquisition"
end

-- Helper functions for question formatting
local function center_name(key, set)
    return localize { type = "name_text", key = key, set = set }
end

local function make_option(id, text, correct)
    return { id = tostring(id), text = tostring(text), correct = correct == true }
end

local function shuffle_list(values, seed)
    for i = #values, 2, -1 do
        local j = math.floor(pseudorandom(seed .. "_" .. i) * i) + 1
        values[i], values[j] = values[j], values[i]
    end
    return values
end

local function build_text_question(difficulty, prompt, correct_values, wrong_values, seed)
    local answers = {}
    for _, value in ipairs(correct_values) do
        answers[#answers + 1] = make_option(value.id or value[1], value.text or value[2], true)
    end
    if #answers == 0 or #answers > 4 then return nil end

    local wrong, used_ids, used_texts = {}, {}, {}
    for _, value in ipairs(answers) do
        used_ids[value.id] = true
        used_texts[value.text] = true
    end

    for _, value in ipairs(wrong_values) do
        local candidate = make_option(value.id or value[1], value.text or value[2], false)
        if not used_ids[candidate.id] and not used_texts[candidate.text] then
            used_ids[candidate.id] = true
            used_texts[candidate.text] = true
            wrong[#wrong + 1] = candidate
        end
    end

    shuffle_list(wrong, seed .. "_wrong")
    for _, value in ipairs(wrong) do
        if #answers >= 4 then break end
        answers[#answers + 1] = value
    end
    if #answers ~= 4 then return nil end

    shuffle_list(answers, seed .. "_answers")
    return { difficulty = difficulty, prompt = prompt, answers = answers }
end

local function build_numeric_question(difficulty, prompt, answer, minimum, seed)
    answer = math.floor(answer)
    local values, seen, correct, wrong = {}, {}, {}, {}
    for _, val in ipairs({ answer, answer - 1, answer + 1, answer + 2, answer - 2, answer + 3 }) do
        if val >= minimum and not seen[val] then
            seen[val] = true
            values[#values + 1] = make_option(val, number_format(val), val == answer)
        end
    end
    if #values < 4 then return nil end

    for _, val in ipairs(values) do
        if val.correct then correct[#correct + 1] = val else wrong[#wrong + 1] = val end
    end
    return build_text_question(difficulty, prompt, correct, wrong, seed)
end

local function label_list(prefix, texts)
    local values = {}
    for index, text in ipairs(texts) do
        values[#values + 1] = { id = prefix .. "_" .. index, text = text }
    end
    return values
end

local function build_all_correct_question(difficulty, prompt, values, seed)
    local choices = {}
    for _, value in ipairs(values) do
        choices[#choices + 1] = { id = value.id or value[1], text = value.text or value[2] }
    end
    shuffle_list(choices, seed .. "_all_correct")
    while #choices > 4 do table.remove(choices) end
    if #choices ~= 4 then return nil end
    return build_text_question(difficulty, prompt, choices, {}, seed)
end

local function attach_oc_metadata(question, joker_key, success_text)
    if not question or not (G.P_CENTERS and G.P_CENTERS[joker_key]) then return nil end
    question.oc_trivia = true
    question.joker_key = joker_key
    question.success_text = success_text
    return question
end

-- Pool builders
local function joker_is_visible(center)
    return center.set == "Joker" and center.unlocked and center.discovered
        and not center.omit and not center.wip and not center.demo
        and not SMODS.hide_from_collection(center)
end

local function get_discovered_jokers()
    local entries, seen_names = {}, {}
    for _, center in ipairs(G.P_CENTER_POOLS.Joker) do
        if joker_is_visible(center) then
            local name = center_name(center.key, "Joker")
            if not seen_names[name] then
                seen_names[name] = true
                entries[#entries + 1] = {
                    center = center,
                    value = { id = center.key, text = name },
                    rarity = center.rarity,
                }
            end
        end
    end
    return entries
end

local function build_visual_joker_question(seed)
    local eligible = get_discovered_jokers()
    if #eligible < 4 then return nil end

    local correct = pseudorandom_element(eligible, seed .. "_correct")
    local wrong = {}
    for _, entry in ipairs(eligible) do
        if entry.center.key ~= correct.center.key then
            wrong[#wrong + 1] = entry.value
        end
    end

    local question = build_text_question("Medium", "What Joker is this?", { correct.value }, wrong, seed .. "_answers")
    if not question then return nil end
    question.joker_key = correct.center.key
    question.visual_joker_identification = true
    return question
end

local function get_poker_hand_pool()
    local values = {}
    for _, key in ipairs(G.handlist) do
        values[#values + 1] = { id = key, text = localize(key, "poker_hands") }
    end
    return values
end

local function get_sorted_hand_counts()
    local counts = {}
    for _, key in ipairs(G.handlist) do
        if G.GAME.hands and G.GAME.hands[key] and (G.GAME.hands[key].played or 0) > 0 then
            counts[#counts + 1] = { key = key, count = G.GAME.hands[key].played }
        end
    end
    table.sort(counts, function(a, b) return a.count > b.count end)
    return counts
end

local function get_hands_at_count(counts, target_count)
    local values = {}
    for _, entry in ipairs(counts) do
        if entry.count == target_count then
            values[#values + 1] = { id = entry.key, text = localize(entry.key, "poker_hands") }
        end
    end
    return values
end

local function get_pool_names(pool, set)
    local values = {}
    for _, center in ipairs(pool) do
        values[#values + 1] = { id = center.key, text = center_name(center.key, set or center.set) }
    end
    return values
end

local function push_if_valid(list, item)
    if item then list[#list + 1] = item end
end

-- Main question generator
function SMSN_inquisition_build_questions(seed, target_tier)
    local candidates = { easy = {}, medium = {}, hard = {} }
    local oc_candidates = { easy = {}, medium = {}, hard = {} }
    local h = SMSN_get_inquisition_history()
    local hand_pool = get_poker_hand_pool()
    local counts = get_sorted_hand_counts()

    -- Build OC trivia from table
    if not SMSN_shitpost_items_enabled or SMSN_shitpost_items_enabled() then
        for idx, entry in ipairs(SMSN_INQUISITION_OC_TRIVIA) do
            if not target_tier or target_tier == entry.tier then
                local tier_label = entry.tier:sub(1, 1):upper() .. entry.tier:sub(2)
                local q_seed = seed .. "_oc_" .. idx
                local raw_q = entry.all_correct
                    and build_all_correct_question(tier_label, entry.prompt, label_list(q_seed, entry.correct), q_seed)
                    or build_text_question(tier_label, entry.prompt, label_list(q_seed .. "_c", entry.correct), label_list(q_seed .. "_w", entry.wrong), q_seed)
                push_if_valid(oc_candidates[entry.tier], attach_oc_metadata(raw_q, entry.joker, entry.success_text))
            end
        end

        --[=[
        -- Dynamic Emmy age question
        if not target_tier or target_tier == "medium" then
            local age_choices, used_ages = {}, {}
            if pseudorandom(seed .. "_oc_emmy_age_rude") < 0.4 then
                age_choices[#age_choices + 1] = { id = "age_rude", text = "That's rude!" }
            end
            if pseudorandom(seed .. "_oc_emmy_age_unknown") < 0.4 then
                age_choices[#age_choices + 1] = { id = "age_unknown", text = "I don't know." }
            end
            for index = 1, 4 do
                if #age_choices >= 4 then break end
                local age = 20 + math.floor(pseudorandom(seed .. "_oc_emmy_age_" .. index) * 981)
                while used_ages[age] do age = 20 + ((age - 19) % 981) end
                used_ages[age] = true
                age_choices[#age_choices + 1] = { id = "age_" .. age, text = tostring(age) }
            end
            push_if_valid(oc_candidates.medium, attach_oc_metadata(
                build_all_correct_question("Medium", "How old is Emmy?", age_choices, seed .. "_oc_emmy_age"),
                "j_smsn_emmy", "CORRECT! No one truly knows..."
            ))
        end
        ]=]
    end

    -- Easy Questions
    if not target_tier or target_tier == "easy" then
        push_if_valid(candidates.easy, build_text_question("Easy", "What mod is this Blind from?",
            { { id = "berries_and_honey", text = "Berries and Honey" } }, {
                { id = "berries_and_money", text = "Berries and Money" },
                { id = "cherries_and_honey", text = "Cherries and Honey" },
                { id = "buries_and_hunny", text = "Buries and Hunny" },
                { id = "berries_and_funny", text = "Berries and Funny" },
                { id = "berries_and_homies", text = "Berries and Homies" },
                { id = "berries_and_homicide", text = "Berries and Homicide" },
            }, seed .. "_mod_name"))

        if G.GAME.selected_back and G.GAME.selected_back.effect.center.key then
            local deck_key = G.GAME.selected_back.effect.center.key
            push_if_valid(candidates.easy, build_text_question("Easy", "What Deck are you playing on?",
                { { id = deck_key, text = center_name(deck_key, "Back") } },
                get_pool_names(G.P_CENTER_POOLS.Back, "Back"), seed .. "_deck"))
        end

        local stake_level = G.GAME.stake or 1
        local stake_pool, current_stake = {}, nil
        for index, center in ipairs(G.P_CENTER_POOLS.Stake) do
            local entry = { id = center.key or index, text = center_name(center.key, "Stake") }
            stake_pool[#stake_pool + 1] = entry
            if index == stake_level or center.stake_level == stake_level then current_stake = entry end
        end
        if current_stake then
            push_if_valid(candidates.easy, build_text_question("Easy", "What Stake are you playing on?",
                { current_stake }, stake_pool, seed .. "_stake"))
        end

        push_if_valid(candidates.easy, build_numeric_question("Easy", "What Ante are you currently on?", G.GAME.round_resets.ante or 0, 0, seed .. "_ante"))
        push_if_valid(candidates.easy, build_numeric_question("Easy", "How many Jokers do you currently own?", G.jokers and #G.jokers.cards or 0, 0, seed .. "_jokers"))
        push_if_valid(candidates.easy, build_numeric_question("Easy", "How many cards are in your full deck?", #G.playing_cards, 0, seed .. "_deck_count"))

        if #counts > 0 then
            push_if_valid(candidates.easy, build_text_question("Easy", "What is your most-played poker hand this run?",
                get_hands_at_count(counts, counts[1].count), hand_pool, seed .. "_most_hand"))
        end

        if #G.hand.highlighted > 0 then
            local played_hand = G.FUNCS.get_poker_hand_info(G.hand.highlighted)
            if played_hand then
                push_if_valid(candidates.easy, build_text_question("Easy", "Which poker hand did you just play?",
                    { { id = played_hand, text = localize(played_hand, "poker_hands") } }, hand_pool, seed .. "_selected_hand"))
            end
        end

        local suits = { Spades = 0, Hearts = 0, Clubs = 0, Diamonds = 0 }
        for _, card in ipairs(G.playing_cards) do
            if card.base and suits[card.base.suit] then suits[card.base.suit] = suits[card.base.suit] + 1 end
        end
        local max_suit = math.max(suits.Spades, suits.Hearts, suits.Clubs, suits.Diamonds)
        local tied_suits, all_suits = {}, {}
        for _, key in ipairs({ "Spades", "Hearts", "Clubs", "Diamonds" }) do
            all_suits[#all_suits + 1] = { id = key, text = localize(key, "suits_plural") }
            if suits[key] == max_suit then
                tied_suits[#tied_suits + 1] = { id = key, text = localize(key, "suits_plural") }
            end
        end
        push_if_valid(candidates.easy, build_text_question("Easy", "Which suit is most common in your deck?", tied_suits, all_suits, seed .. "_suit"))
    end

    -- Medium Questions
    if not target_tier or target_tier == "medium" then
        local joker_pool = {}
        for _, entry in ipairs(get_discovered_jokers()) do joker_pool[#joker_pool + 1] = entry.value end

        local history_prompts = {
            { h.first_joker_bought, "What was the first Joker you bought?", "_first_buy" },
            { h.first_joker_sold, "What was the first Joker you sold?", "_first_sell" },
            { h.last_joker_bought, "Which Joker did you purchase most recently?", "_last_buy" },
            { h.last_joker_sold, "What was the most recent Joker you sold?", "_last_sell" },
        }
        for _, item in ipairs(history_prompts) do
            if item[1] then
                push_if_valid(candidates.medium, build_text_question("Medium", item[2], { item[1] }, joker_pool, seed .. item[3]))
            end
        end

        push_if_valid(candidates.medium, build_visual_joker_question(seed .. "_visual_joker"))

        if h.last_tag then
            local tag_pool = {}
            for key in pairs(G.P_TAGS) do tag_pool[#tag_pool + 1] = { id = key, text = center_name(key, "Tag") } end
            push_if_valid(candidates.medium, build_text_question("Medium", "What was the last Tag you obtained?", { h.last_tag }, tag_pool, seed .. "_last_tag"))
        end

        local most_boosters, most_booster_count = {}, 0
        for category, amount in pairs(h.booster_counts) do
            local entry = { id = category, text = localize(h.booster_groups[category]) }
            if amount > most_booster_count then
                most_booster_count = amount
                most_boosters = { entry }
            elseif amount == most_booster_count and amount > 0 then
                most_boosters[#most_boosters + 1] = entry
            end
        end
        if most_booster_count > 0 and #most_boosters <= 3 then
            local seen_boosters, booster_pool = {}, {}
            for _, center in ipairs(G.P_CENTER_POOLS.Booster) do
                if not seen_boosters[center.kind] then
                    seen_boosters[center.kind] = true
                    booster_pool[#booster_pool + 1] = { id = center.kind, text = localize(center.group_key) }
                end
            end
            push_if_valid(candidates.medium, build_text_question("Medium", "Which type of Booster Pack have you opened the most this run?", most_boosters, booster_pool, seed .. "_most_booster"))
        end

        if h.previous_selection and h.previous_selection.selected and h.previous_selection.options then
            push_if_valid(candidates.medium, build_text_question("Medium", "Which answer did you select for your previous question?",
                { h.previous_selection.selected }, h.previous_selection.options, seed .. "_previous_answer"))
        end

        if h.first_voucher then
            push_if_valid(candidates.medium, build_text_question("Medium", "What was the first Voucher you purchased?",
                { h.first_voucher }, get_pool_names(G.P_CENTER_POOLS.Voucher, "Voucher"), seed .. "_voucher"))
        end

        if #counts > 0 then
            for _, entry in ipairs(counts) do
                if entry.count < counts[1].count then
                    push_if_valid(candidates.medium, build_text_question("Medium", "What is your second most-played poker hand this run?",
                        get_hands_at_count(counts, entry.count), hand_pool, seed .. "_second_hand"))
                    break
                end
            end
        end

        local enhancement_counts, enhancements = {}, {}
        for _, card in ipairs(G.playing_cards) do
            local center = card.config and card.config.center
            if center and center.set == "Enhanced" and center.key then
                enhancement_counts[center.key] = (enhancement_counts[center.key] or 0) + 1
            end
        end
        for _, center in ipairs(G.P_CENTER_POOLS.Enhanced) do
            if (enhancement_counts[center.key] or 0) > 0 then
                enhancements[#enhancements + 1] = { center = center, amount = enhancement_counts[center.key] }
            end
        end
        if #enhancements > 0 then
            local chosen = pseudorandom_element(enhancements, seed .. "_enhancement_pick")
            push_if_valid(candidates.medium, build_numeric_question("Medium", "How many " .. center_name(chosen.center.key, "Enhanced") .. " cards are in your deck?", chosen.amount, 0, seed .. "_enhancement"))
        end

        local seal_counts, seal_keys = {}, {}
        for _, card in ipairs(G.playing_cards) do
            if card.seal then seal_counts[card.seal] = (seal_counts[card.seal] or 0) + 1 end
        end
        for key in pairs(seal_counts) do seal_keys[#seal_keys + 1] = key end
        if #seal_keys > 0 then
            local chosen_seal = pseudorandom_element(seal_keys, seed .. "_seal_pick")
            push_if_valid(candidates.medium, build_numeric_question("Medium", "How many cards with a " .. tostring(chosen_seal) .. " Seal are in your deck?", seal_counts[chosen_seal], 0, seed .. "_seal"))
        end

        local by_set = {}
        for key, usage in pairs(G.GAME.consumeable_usage or {}) do
            local center = G.P_CENTERS and G.P_CENTERS[key]
            local set = usage.set or (center and center.set) or "Other"
            by_set[set] = (by_set[set] or 0) + (usage.count or 0)
        end
        for _, set_name in ipairs({ "Tarot", "Planet", "Spectral", "berry", "Berry" }) do
            if by_set[set_name] ~= nil then
                push_if_valid(candidates.medium, build_numeric_question("Medium", "How many " .. set_name .. " Cards have you used this run?", by_set[set_name], 0, seed .. "_set_" .. set_name))
            end
        end

        push_if_valid(candidates.medium, build_numeric_question("Medium", "How many Blinds have you skipped this run?", h.skipped_blinds or 0, 0, seed .. "_skips"))
        push_if_valid(candidates.medium, build_numeric_question("Medium", "How many playing cards have you destroyed this run?", h.destroyed_cards or 0, 0, seed .. "_destroyed"))

        if h.last_boss_hand then
            push_if_valid(candidates.medium, build_text_question("Medium", "Which poker hand defeated the previous Boss Blind?",
                { { id = h.last_boss_hand, text = localize(h.last_boss_hand, "poker_hands") } }, hand_pool, seed .. "_boss_hand"))
        end
        if h.first_consumable.Tarot then
            push_if_valid(candidates.medium, build_text_question("Medium", "What was the first Tarot Card you used this run?",
                { h.first_consumable.Tarot }, get_pool_names(G.P_CENTER_POOLS.Tarot, "Tarot"), seed .. "_first_tarot"))
        end
    end

    -- Hard Questions
    if not target_tier or target_tier == "hard" then
        local boss_antes = {}
        for ante in pairs(h.boss_by_ante) do
            local cycle_ante = ((tonumber(ante) or 1) - 1) % 8 + 1
            if cycle_ante >= 5 then boss_antes[#boss_antes + 1] = ante end
        end
        if #boss_antes > 0 then
            local ante = pseudorandom_element(boss_antes, seed .. "_boss_ante_pick")
            local blind_pool = {}
            for key, blind in pairs(G.P_BLINDS or {}) do
                if blind.boss then blind_pool[#blind_pool + 1] = { id = key, text = center_name(key, "Blind") } end
            end
            push_if_valid(candidates.hard, build_text_question("Hard", "What was the Boss Blind on Ante " .. ante .. "?", { h.boss_by_ante[ante] }, blind_pool, seed .. "_boss_ante"))
        end

        push_if_valid(candidates.hard, build_text_question("Hard", "What is Jimbo's real name?",
            { { id = "gary_mccready", text = "Gary McCready" } }, {
                { id = "john_balatro", text = "John Balatro" },
                { id = "jimmy_balala", text = "Jimmy Balala" },
                { id = "zach_perkins", text = "Zach Perkins" },
                { id = "fitzgerald_steinmetz", text = "Fitzgerald Steinmetz" },
                { id = "james_joker", text = "James Joker" },
                { id = "david_jones", text = "David Jones" },
            }, seed .. "_jimbo_name"))

        local rarity_names = { [1] = "Common", [2] = "Uncommon", [3] = "Rare" }
        local jokers_by_rarity = { [1] = {}, [2] = {}, [3] = {} }
        for _, entry in ipairs(get_discovered_jokers()) do
            if jokers_by_rarity[entry.rarity] then
                jokers_by_rarity[entry.rarity][#jokers_by_rarity[entry.rarity] + 1] = entry.value
            end
        end
        local eligible_rarities = {}
        for rarity = 1, 3 do
            local other_count = 0
            for other = 1, 3 do
                if other ~= rarity then other_count = other_count + #jokers_by_rarity[other] end
            end
            if #jokers_by_rarity[rarity] >= 3 and other_count > 0 then
                eligible_rarities[#eligible_rarities + 1] = rarity
            end
        end
        if #eligible_rarities > 0 then
            local rarity = pseudorandom_element(eligible_rarities, seed .. "_rarity_pick")
            local odd_pool = {}
            for other = 1, 3 do
                if other ~= rarity then
                    for _, val in ipairs(jokers_by_rarity[other]) do odd_pool[#odd_pool + 1] = val end
                end
            end
            push_if_valid(candidates.hard, build_text_question("Hard", "Which of these Jokers is NOT " .. rarity_names[rarity] .. "?",
                { pseudorandom_element(odd_pool, seed .. "_rarity_odd") }, jokers_by_rarity[rarity], seed .. "_rarity_question"))
        end

        if h.question_index > 3 and h.first_question and h.first_question.answers then
            push_if_valid(candidates.hard, build_text_question("Hard", "What was the answer to the first question you were asked during this Blind?",
                h.first_question.answers, h.first_question.options or {}, seed .. "_first_question_recall"))
        end

        if h.first_hand then
            push_if_valid(candidates.hard, build_text_question("Hard", "What was the first poker hand you played this run?",
                { { id = h.first_hand, text = localize(h.first_hand, "poker_hands") } }, hand_pool, seed .. "_first_hand"))
        end

        push_if_valid(candidates.hard, build_numeric_question("Hard", "How many times have you rerolled the shop this run?",
            G.GAME.round_scores and G.GAME.round_scores.times_rerolled and G.GAME.round_scores.times_rerolled.amt or 0, 0, seed .. "_rerolls"))
        push_if_valid(candidates.hard, build_numeric_question("Hard", "How many different poker hands have you played this run?", #counts, 0, seed .. "_different_hands"))
        if #counts > 0 then
            push_if_valid(candidates.hard, build_numeric_question("Hard", "How many times have you played your most-played poker hand?", counts[1].count, 0, seed .. "_most_hand_count"))
        end

        local first_hand_keys = {}
        for key in pairs(h.first_hand_ante) do first_hand_keys[#first_hand_keys + 1] = key end
        if #first_hand_keys > 0 then
            local key = pseudorandom_element(first_hand_keys, seed .. "_first_ante_pick")
            push_if_valid(candidates.hard, build_numeric_question("Hard", "Which Ante did you first play " .. localize(key, "poker_hands") .. "?", h.first_hand_ante[key], 1, seed .. "_first_ante"))
        end

        if #G.handlist > 0 then
            local queried_hand = pseudorandom_element(G.handlist, seed .. "_played_hand_pick")
            push_if_valid(candidates.hard, build_numeric_question("Hard", "How many times have you played " .. localize(queried_hand, "poker_hands") .. " this run?",
                G.GAME.hands and G.GAME.hands[queried_hand] and G.GAME.hands[queried_hand].played or 0, 0, seed .. "_played_hand_count"))
        end
    end

    for _, tier in ipairs(target_tier and { target_tier } or { "easy", "medium", "hard" }) do
        if #oc_candidates[tier] > 0 then
            push_if_valid(candidates[tier], pseudorandom_element(oc_candidates[tier], seed .. "_oc_" .. tier))
        end
    end

    return candidates
end

local function select_next_question()
    local h = SMSN_get_inquisition_history()
    h.question_index = h.question_index + 1
    local seed = "smsn_inquisition_" .. tostring(G.GAME.seeded and G.GAME.pseudorandom.seed or "run") .. "_" .. h.question_index
    local roll = pseudorandom(seed .. "_difficulty")
    local tier = roll < 0.4 and "easy" or (roll < 0.8 and "medium" or "hard")
    local candidates = SMSN_inquisition_build_questions(seed, tier)
    return pseudorandom_element(candidates[tier], seed .. "_question")
end

-- Overlay & Animation Logic
local function apply_inquisition_penalty()
    local effect = G.GAME.blind.effect
    effect.smsn_inquisition_original_chips = effect.smsn_inquisition_original_chips or G.GAME.blind.chips
    effect.smsn_inquisition_penalties = (effect.smsn_inquisition_penalties or 0) + 1
    G.GAME.blind.chips = math.ceil(effect.smsn_inquisition_original_chips * (1 + 0.25 * effect.smsn_inquisition_penalties))
    G.GAME.blind.chip_text = number_format(G.GAME.blind.chips)
    G.GAME.blind.triggered = true
    G.GAME.blind:wiggle()
end

local function ease_ui_value(target, index, value, duration)
    G.E_MANAGER:add_event(Event({
        trigger = "ease", blocking = false, blockable = false, timer = "REAL",
        ref_table = target, ref_value = index, ease_to = value,
        delay = duration, type = "inquad",
    }))
end

local function ease_ui_colour(target, colour, duration)
    ease_ui_value(target, 1, colour[1], duration)
    ease_ui_value(target, 2, colour[2], duration)
    ease_ui_value(target, 3, colour[3], duration)
end

local function build_answer_node(answer, index)
    answer.smsn_index = index
    answer.smsn_button_colour = { G.C.BLUE[1], G.C.BLUE[2], G.C.BLUE[3], 0 }
    answer.smsn_text_colour = { G.C.UI.TEXT_LIGHT[1], G.C.UI.TEXT_LIGHT[2], G.C.UI.TEXT_LIGHT[3], 0 }
    answer.smsn_outline_colour = { G.C.UI.TEXT_INACTIVE[1], G.C.UI.TEXT_INACTIVE[2], G.C.UI.TEXT_INACTIVE[3], 0 }

    return {
        n = G.UIT.C,
        config = {
            id = "smsn_inquisition_answer_" .. index,
            align = "cm", minw = 4.7, minh = 0.8, padding = 0.08, r = 0.12,
            colour = answer.smsn_button_colour, hover = true, shadow = true,
            outline = 1, outline_colour = answer.smsn_outline_colour,
            button = "smsn_inquisition_answer", func = "smsn_inquisition_answer_state",
            ref_table = answer,
        },
        nodes = {
            { n = G.UIT.O, config = { object = DynaText({
                string = { answer.text }, colours = { answer.smsn_text_colour },
                scale = 0.38, shadow = true, silent = true, maxw = 4.25,
            }) } },
        },
    }
end

local function build_timer_segment(state, index)
    local segment = { state = state, index = index, colour = { G.C.GOLD[1], G.C.GOLD[2], G.C.GOLD[3], 1 } }
    return {
        n = G.UIT.C,
        config = {
            align = "cm", minw = 0.88, minh = 0.09, r = 0.045,
            colour = segment.colour, func = "smsn_inquisition_timer_segment",
            ref_table = segment,
        },
    }
end

local function create_inquisition_overlay(state)
    local segments = {}
    for i = 1, 10 do segments[i] = build_timer_segment(state, i) end

    local panel_nodes = {
        { n = G.UIT.R, config = { align = "cr", padding = 0.02, minw = 9.7, minh = 0.42 }, nodes = {
            { n = G.UIT.T, config = { text = "TIME:", scale = 0.34, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
            { n = G.UIT.T, config = { text = " ", scale = 0.16, colour = G.C.CLEAR } },
            { n = G.UIT.T, config = { ref_table = state, ref_value = "timer_text", scale = 0.4, colour = G.C.GOLD, shadow = true } },
        } },
        { n = G.UIT.R, config = { align = "cm", padding = 0.14, minw = 9.7, minh = 1.15, colour = darken(G.C.L_BLACK, 0.12), r = 0.12, emboss = 0.04 }, nodes = {
            { n = G.UIT.O, config = { object = DynaText({
                string = { state.question.prompt }, colours = { G.C.UI.TEXT_LIGHT },
                scale = 0.55, shadow = true, silent = true, maxw = 9.35,
            }) } },
        } },
        { n = G.UIT.R, config = { align = "cm", padding = 0.035, minw = 9.35 }, nodes = segments },
    }

    local center = state.question.joker_key and G.P_CENTERS[state.question.joker_key]
    if center then
        local area = CardArea(0, 0, G.CARD_W * 0.78, G.CARD_H * 0.78, { card_limit = 1, type = "title", highlight_limit = 0 })
        local card = Card(area.T.x, area.T.y, G.CARD_W * 0.78, G.CARD_H * 0.78, G.P_CARDS.empty, center, { bypass_discovery_center = true, bypass_discovery_ui = true })
        area:emplace(card)
        card.no_ui = true
        card.states.hover.can = false
        card.states.click.can = false
        card.states.drag.can = false
        state.oc_card_area = area
        state.oc_card = card
        panel_nodes[#panel_nodes + 1] = {
            n = G.UIT.R,
            config = { align = "cm", padding = 0.02, minh = G.CARD_H * 0.8 },
            nodes = { { n = G.UIT.O, config = { object = area } } },
        }
    end

    panel_nodes[#panel_nodes + 1] = { n = G.UIT.R, config = { align = "cm", padding = 0.045 }, nodes = {
        build_answer_node(state.question.answers[1], 1),
        { n = G.UIT.B, config = { w = 0.14, h = 0.1 } },
        build_answer_node(state.question.answers[2], 2),
    } }
    panel_nodes[#panel_nodes + 1] = { n = G.UIT.R, config = { align = "cm", padding = 0.045 }, nodes = {
        build_answer_node(state.question.answers[3], 3),
        { n = G.UIT.B, config = { w = 0.14, h = 0.1 } },
        build_answer_node(state.question.answers[4], 4),
    } }

    state.feedback_colour = { G.C.L_BLACK[1], G.C.L_BLACK[2], G.C.L_BLACK[3], 0.46 }
    state.feedback_outline_colour = { G.C.UI.TEXT_INACTIVE[1], G.C.UI.TEXT_INACTIVE[2], G.C.UI.TEXT_INACTIVE[3], 0.18 }
    panel_nodes[#panel_nodes + 1] = { n = G.UIT.R, config = {
        id = "smsn_inquisition_feedback", align = "cm", padding = 0.13, minh = 1.05,
        minw = 9.7, r = 0.055, colour = state.feedback_colour, emboss = 0.025,
        outline = 1.6, outline_colour = state.feedback_outline_colour,
        func = "smsn_inquisition_feedback_state",
    }, nodes = {
        { n = G.UIT.C, config = { align = "cm", padding = 0.01 }, nodes = {
            { n = G.UIT.R, config = { align = "cm", padding = 0.01 }, nodes = {
                { n = G.UIT.O, config = { object = DynaText({
                    string = { { ref_table = state, ref_value = "status_heading" } },
                    colours = { G.C.UI.TEXT_LIGHT }, scale = 0.58, shadow = true, silent = true,
                    bump = true, reset_pop_in = true, maxw = 8.9,
                }) } },
            } },
            { n = G.UIT.B, config = { w = 0.1, h = 0.11 } },
            { n = G.UIT.R, config = { align = "cm", padding = 0.01 }, nodes = {
                { n = G.UIT.O, config = { object = DynaText({
                    string = { { ref_table = state, ref_value = "status_detail" } },
                    colours = { G.C.GOLD }, scale = 0.34, shadow = true, silent = true, maxw = 8.9,
                }) } },
            } },
        } },
    } }

    state.backdrop_colour = { 0.055, 0.065, 0.075, 0 }
    G.FUNCS.overlay_menu({
        definition = {
            n = G.UIT.ROOT,
            config = { align = "cm", padding = 32.05, colour = state.backdrop_colour, minw = G.ROOM.T.w, minh = G.ROOM.T.h },
            nodes = {},
        },
        config = { align = "cm", offset = { x = 0, y = 0 }, major = G.ROOM_ATTACH, no_esc = true },
    })
    G.OVERLAY_MENU.smsn_inquisition = true

    local panel_box = UIBox({
        definition = {
            n = G.UIT.ROOT,
            config = { align = "cm", colour = G.C.CLEAR },
            nodes = {
                { n = G.UIT.C, config = { id = "smsn_inquisition_panel", align = "cm", colour = G.C.L_BLACK,
                    r = 0.18, emboss = 0.08, padding = 0.35, minw = 10.8,
                    outline = 1.5, outline_colour = HEX("eee2bf"), line_emboss = 0.3 }, nodes = panel_nodes },
            },
        },
        config = { align = "cm", offset = { x = 0, y = G.ROOM.T.h + 3 }, major = G.ROOM_ATTACH },
    })
    panel_box.parent = G.OVERLAY_MENU
    G.OVERLAY_MENU.children.alert = panel_box
    state.panel_box = panel_box

    state.vortex_palette = { C = HEX("2f3338"), L = HEX("555b62"), D = HEX("090b0e"), contrast = 2.4 }
    state.vortex_spin = { amount = 0.18 }
    local vortex = Sprite(-30, -13, G.ROOM.T.w + 60, G.ROOM.T.h + 22,
        G.ASSET_ATLAS["ui_" .. (G.SETTINGS.colourblind_option and 2 or 1)], { x = 2, y = 0 })
    vortex:set_alignment({ major = G.ROOM_ATTACH, type = "cm", bond = "Strong", offset = { x = 0, y = 0 } })
    vortex:define_draw_steps({ {
        shader = "background",
        send = {
            { name = "time", ref_table = G.TIMERS, ref_value = "REAL_SHADER" },
            { name = "spin_time", ref_table = G.TIMERS, ref_value = "BACKGROUND" },
            { name = "colour_1", ref_table = state.vortex_palette, ref_value = "C" },
            { name = "colour_2", ref_table = state.vortex_palette, ref_value = "L" },
            { name = "colour_3", ref_table = state.vortex_palette, ref_value = "D" },
            { name = "contrast", ref_table = state.vortex_palette, ref_value = "contrast" },
            { name = "spin_amount", ref_table = state.vortex_spin, ref_value = "amount" },
        },
    } })
    vortex.parent = G.OVERLAY_MENU
    vortex.states.visible = false
    G.OVERLAY_MENU.children.smsn_inquisition_vortex = vortex
    state.vortex = vortex

    ease_ui_value(state.backdrop_colour, 4, 0.98, 0.14)
    G.E_MANAGER:add_event(Event({
        trigger = "after", blocking = false, blockable = false, timer = "REAL", delay = 0.14,
        func = function()
            if G.SMSN_INQUISITION == state and state.vortex then state.vortex.states.visible = true end
            ease_ui_value(state.backdrop_colour, 4, 0.06, 0.16)
            return true
        end,
    }))
    G.E_MANAGER:add_event(Event({
        trigger = "after", blocking = false, blockable = false, timer = "REAL", delay = 0.06,
        func = function()
            ease_ui_value(panel_box.alignment.offset, "y", -0.22, 0.3)
            G.E_MANAGER:add_event(Event({
                trigger = "after", blocking = false, blockable = false, timer = "REAL", delay = 0.3,
                func = function()
                    ease_ui_value(panel_box.alignment.offset, "y", 0, 0.1)
                    return true
                end,
            }))
            return true
        end,
    }))
end

local function resolve_inquisition(correct, timed_out, selected_answer)
    local state = G.SMSN_INQUISITION
    if not state or state.resolved then return end

    local h = SMSN_get_inquisition_history()
    h.previous_selection = nil
    if selected_answer then
        local choices = {}
        for _, answer in ipairs(state.question.answers or {}) do
            choices[#choices + 1] = { id = answer.id, text = answer.text }
        end
        h.previous_selection = {
            selected = { id = selected_answer.id, text = selected_answer.text },
            options = choices,
        }
    end

    state.resolved = true
    state.timer_text = "0"
    state.correct = correct == true
    state.selected_answer = selected_answer

    if state.correct then
        state.status_heading = state.question.success_text or "CORRECT!"
        state.status_detail = ""
    else
        state.status_heading = timed_out and "TIME'S UP!" or "WRONG!"
        state.status_detail = "+25% Blind Size"
        if G.ROOM then G.ROOM.jiggle = (G.ROOM.jiggle or 0) + 3 end
        if SMSN_inquisition_is_active() then apply_inquisition_penalty() end
    end

    local palette = state.correct
        and { C = HEX("123a2a"), L = HEX("36d978"), D = HEX("06140d") }
        or { C = HEX("4a1018"), L = HEX("e63245"), D = HEX("160407") }
    ease_ui_colour(state.vortex_palette.C, palette.C, 0.24)
    ease_ui_colour(state.vortex_palette.L, palette.L, 0.24)
    ease_ui_colour(state.vortex_palette.D, palette.D, 0.24)
    ease_ui_colour(state.backdrop_colour, palette.D, 0.24)

    state.reveal_until = love.timer.getTime() + SMSN_IVORY_CONFIG.reveal_hang
end

G.FUNCS.smsn_inquisition_answer = function(e)
    local answer = e and e.config and e.config.ref_table
    if answer and answer.smsn_ready then
        e:juice_up(0.22, 0)
        resolve_inquisition(answer.correct, false, answer)
    end
end

G.FUNCS.smsn_inquisition_answer_state = function(e)
    local state = G.SMSN_INQUISITION
    local answer = e.config.ref_table
    if not (state and answer) then return end

    local reveal_at = (state.opened_at or love.timer.getTime()) + SMSN_IVORY_CONFIG.button_reveal_delay + ((answer.smsn_index or 1) - 1) * SMSN_IVORY_CONFIG.button_stagger
    local reveal = math.max(0, math.min(1, (love.timer.getTime() - reveal_at) / SMSN_IVORY_CONFIG.button_fade_duration))
    if reveal > 0 and not answer.smsn_revealed then
        answer.smsn_revealed = true
        e:juice_up(0.14, 0)
    end
    answer.smsn_ready = reveal >= 1

    local button_colour = G.C.BLUE
    local outline_colour = G.C.UI.TEXT_INACTIVE
    local outline_alpha = reveal * 0.18

    if state.resolved then
        local selected_wrong = answer == state.selected_answer and not answer.correct
        button_colour = answer.correct and G.C.GREEN or (selected_wrong and HEX("ff3f50") or G.C.RED)
        outline_colour = selected_wrong and HEX("e9b9b2") or (answer.correct and HEX("caffd8") or G.C.UI.TEXT_INACTIVE)
        outline_alpha = selected_wrong and 0.82 or (answer.correct and 0.72 or 0.22)
        e.config.outline = selected_wrong and 1.7 or 1
        if selected_wrong and not answer.smsn_selected_revealed then
            answer.smsn_selected_revealed = true
            e:juice_up(0.3, 0.02)
        end
        answer.smsn_ready = false
        e.config.button = nil
    else
        e.config.button = answer.smsn_ready and "smsn_inquisition_answer" or nil
    end

    answer.smsn_button_colour[1], answer.smsn_button_colour[2], answer.smsn_button_colour[3], answer.smsn_button_colour[4] = button_colour[1], button_colour[2], button_colour[3], reveal
    answer.smsn_text_colour[1], answer.smsn_text_colour[2], answer.smsn_text_colour[3], answer.smsn_text_colour[4] = G.C.UI.TEXT_LIGHT[1], G.C.UI.TEXT_LIGHT[2], G.C.UI.TEXT_LIGHT[3], reveal
    answer.smsn_outline_colour[1], answer.smsn_outline_colour[2], answer.smsn_outline_colour[3], answer.smsn_outline_colour[4] = outline_colour[1], outline_colour[2], outline_colour[3], outline_alpha
end

G.FUNCS.smsn_inquisition_timer_segment = function(e)
    local segment = e.config.ref_table
    local state = segment and segment.state
    if not state then return end

    local timer_now = math.max(love.timer.getTime(), state.question_starts_at or 0)
    local fraction = state.resolved and 0 or math.max(0, math.min(1, (state.deadline - timer_now) / SMSN_IVORY_CONFIG.timer))
    local active = segment.index <= math.ceil(fraction * 10)
    local active_colour = fraction <= 0.3 and G.C.RED or G.C.GOLD
    local colour = active and active_colour or G.C.UI.TEXT_INACTIVE

    segment.colour[1], segment.colour[2], segment.colour[3], segment.colour[4] = colour[1], colour[2], colour[3], active and 1 or 0.3
end

G.FUNCS.smsn_inquisition_feedback_state = function(e)
    local state = G.SMSN_INQUISITION
    if not state then return end

    local colour = state.resolved and (state.correct and HEX("103d27") or HEX("48141a")) or G.C.L_BLACK
    local outline_colour = state.resolved and (state.correct and G.C.GREEN or G.C.RED) or G.C.UI.TEXT_INACTIVE

    state.feedback_colour[1], state.feedback_colour[2], state.feedback_colour[3], state.feedback_colour[4] = colour[1], colour[2], colour[3], state.resolved and 0.96 or 0.46
    state.feedback_outline_colour[1], state.feedback_outline_colour[2], state.feedback_outline_colour[3], state.feedback_outline_colour[4] = outline_colour[1], outline_colour[2], outline_colour[3], state.resolved and 0.95 or 0.18

    if state.resolved and not state.feedback_animated then
        state.feedback_animated = true
        e:juice_up(state.correct and 0.58 or 0.38, state.correct and 0.035 or 0)
    end
end

local function record_played_hand()
    if #G.hand.highlighted == 0 then return end
    local hand = G.FUNCS.get_poker_hand_info(G.hand.highlighted)
    if not hand then return end
    local h = SMSN_get_inquisition_history()
    h.first_hand = h.first_hand or hand
    h.first_hand_ante[hand] = h.first_hand_ante[hand] or (G.GAME.round_resets.ante or 1)
end

function SMSN_close_inquisition(play_hand)
    local state = G.SMSN_INQUISITION
    if not state then return end

    local resume = state.resume
    local art_area = state.oc_card_area
    G.SMSN_INQUISITION = nil

    if G.OVERLAY_MENU and G.OVERLAY_MENU.smsn_inquisition then
        G.FUNCS.exit_overlay_menu()
    end

    if art_area then
        local deleting_run = G.in_delete_run
        G.in_delete_run = true
        art_area:remove()
        G.in_delete_run = deleting_run
    end

    state.oc_card_area = nil
    state.oc_card = nil
    state.panel_box = nil
    state.vortex = nil
    G.CONTROLLER:recall_cardarea_focus("hand")

    if play_hand and resume then
        record_played_hand()
        resume()
    end
end

-- Trigger quiz when playing a hand against Ivory Inquisition
local play_hand_ref = G.FUNCS.play_cards_from_highlighted
G.FUNCS.play_cards_from_highlighted = function(e)
    if SMSN_inquisition_is_active() and not G.SMSN_INQUISITION then
        local question = select_next_question()
        if question then
            local h = SMSN_get_inquisition_history()
            if h.question_index == 1 and not h.first_question then
                local correct_answers, all_answers = {}, {}
                for _, answer in ipairs(question.answers or {}) do
                    local value = { id = answer.id, text = answer.text }
                    all_answers[#all_answers + 1] = value
                    if answer.correct then correct_answers[#correct_answers + 1] = value end
                end
                h.first_question = { answers = correct_answers, options = all_answers }
            end

            local now = love.timer.getTime()
            local state = {
                question = question,
                timer_text = tostring(SMSN_IVORY_CONFIG.timer),
                status_heading = "",
                status_detail = "",
                opened_at = now,
                question_starts_at = now + SMSN_IVORY_CONFIG.transition_in,
                deadline = now + SMSN_IVORY_CONFIG.transition_in + SMSN_IVORY_CONFIG.timer,
                resolved = false,
                resume = function() return play_hand_ref(e) end,
            }
            G.SMSN_INQUISITION = state
            create_inquisition_overlay(state)
            return
        end
    end

    record_played_hand()
    return play_hand_ref(e)
end

-- Update loop for timer & exit transitions
local game_update_ref = Game.update
function Game:update(dt)
    local result = game_update_ref(self, dt)
    local state = G.SMSN_INQUISITION
    if state then
        local now = love.timer.getTime()
        if not state.resolved then
            local remaining = math.max(0, state.deadline - math.max(now, state.question_starts_at or 0))
            state.timer_text = tostring(math.ceil(remaining))
            if remaining <= 0 then resolve_inquisition(false, true) end
        elseif not state.exiting and now >= state.reveal_until then
            state.exiting = true
            state.exit_complete_at = now + 0.4
            if state.panel_box and state.panel_box.alignment then
                ease_ui_value(state.panel_box.alignment.offset, "y", G.ROOM.T.h + 3, 0.32)
            end
            ease_ui_value(state.backdrop_colour, 4, 0.98, 0.18)
            G.E_MANAGER:add_event(Event({
                trigger = "after", blocking = false, blockable = false, timer = "REAL", delay = 0.18,
                func = function()
                    if G.SMSN_INQUISITION == state and state.vortex then state.vortex.states.visible = false end
                    ease_ui_value(state.backdrop_colour, 4, 0, 0.18)
                    return true
                end,
            }))
        elseif state.exiting and now >= state.exit_complete_at then
            SMSN_close_inquisition(SMSN_inquisition_is_active())
        end
    end
    return result
end

-- Run history tracking via SMODS.current_mod.calculate (replaces global calculate_context and Blind:defeat hooks)
function SMSN_update_inquisition_history(context)
    if G.STAGE ~= G.STAGES.RUN then return end
    local h = SMSN_get_inquisition_history()

    if context.buying_card and context.card then
        local center = context.card.config.center
        local value = { id = center.key, text = center_name(center.key, center.set) }
        if center.set == "Joker" then
            h.first_joker_bought = h.first_joker_bought or value
            h.last_joker_bought = value
        elseif center.set == "Voucher" then
            h.first_voucher = h.first_voucher or value
        end
    end

    if context.selling_card and context.card and context.card.config.center.set == "Joker" then
        local center = context.card.config.center
        local value = { id = center.key, text = center_name(center.key, "Joker") }
        h.first_joker_sold = h.first_joker_sold or value
        h.last_joker_sold = value
    end

    if context.using_consumeable and context.consumeable then
        local center = context.consumeable.config.center
        h.first_consumable[center.set] = h.first_consumable[center.set] or { id = center.key, text = center_name(center.key, center.set) }
    end

    if context.open_booster and context.card then
        local booster = context.card.config.center
        h.booster_counts[booster.kind] = (h.booster_counts[booster.kind] or 0) + 1
        h.booster_groups[booster.kind] = booster.group_key
    end

    if context.skip_blind then
        h.skipped_blinds = h.skipped_blinds + 1
    end

    if context.remove_playing_cards and context.removed then
        h.destroyed_cards = h.destroyed_cards + #context.removed
    end

    if context.end_of_round and context.main_eval and context.beat_boss and G.GAME.blind then
        local key = G.GAME.blind.config.blind.key
        local ante = G.GAME.round_resets.ante
        h.boss_by_ante[ante] = { id = key, text = center_name(key, "Blind") }
        h.last_boss_hand = G.GAME.last_hand_played
    end
end

-- Merge into SMODS.current_mod.calculate without overwriting existing hooks
local prev_mod_calculate = SMODS.current_mod.calculate
SMODS.current_mod.calculate = function(self, context)
    SMSN_update_inquisition_history(context)
    if prev_mod_calculate then
        return prev_mod_calculate(self, context)
    end
end

local add_tag_ref = add_tag
function add_tag(tag, ...)
    local result = add_tag_ref(tag, ...)
    if G.STAGE == G.STAGES.RUN and tag and tag.key then
        SMSN_get_inquisition_history().last_tag = { id = tag.key, text = center_name(tag.key, "Tag") }
    end
    return result
end
