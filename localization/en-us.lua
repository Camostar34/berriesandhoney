return {
    descriptions = {

        Mod = {
            SMSN = {
                name = "Berries & Honey",
                text = {
                    "A {C:attention}kitchen{} sink mod full of stuff I like!",
                    "Adds {C:dark_edition}Berry Cards{}, more ways to utilize {C:attention}Gold{} cards,",
                    "silly Joker ideas, and some Decks!",
                    "{E:1}Mostly held together by food and bad ideas!{}",
                },
            },
        },

        Blind = {
            bl_smsn_mess = {
                name = "The Mess",
                text = { "Oopsie!!" },
            },

            bl_smsn_mess_informative = {
                name = "The Mess",
                text = {
                    "Covers the screen in {C:attention}honey!{}",
                },
            },

            bl_smsn_grizzly = {
                name = "The Grizzly",
                text = {
                    "Destroys all {C:attention}Consumables{}",
                    "upon entering Blind",
                    "{C:attention}X3{} Blind size if none owned",
                },
            },

            bl_smsn_preserves = {
                name = "The Preserves",
                text = { "Discarded cards are", "returned to your deck" },
            },

            bl_smsn_ochre_hive = {
                name = "Ochre Hive",
                text = {
                    "{C:attention}+#1#%{} Blind size",
                    "per discarded card",
                },
            },

            bl_smsn_ivory_inquisition = {
                name = "Ivory Inquisition",
                text = {
                    "Answer an examination before",
                    "each hand; wrong answers add",
                    "{C:attention}+#1#%{} to the Blind size",
                },
            },

            bl_smsn_sticky_trap = {
                name = "The Taffy",
                text = {
                    "{C:attention}-#1#{} hand size",
                    "per discard used",
                    "{C:inactive}(Minimum #2#){}",
                },
            },

            bl_smsn_ringtail = {
                name = "The Ringtail",
                text = {
                    "Every other played card",
                    "is debuffed; positions",
                    "alternate each hand",
                },
            },

            bl_smsn_unfathomable = {
                name = "The Unfathomable",
                text = {
                    "At start of Blind, a random card",
                    "in hand becomes {C:attention}rankless and suitless{}",
                    "After each discard, another",
                    "random card in hand does the same",
                },
            },

        },

        Tag = {
            tag_smsn_prize_bubble = {
                name = "Prize Bubble",
                text = {
                    "Open a free {C:attention}Prize Bubble{}",
                },
            },
            tag_smsn_recipe_pack = {
                name = "Recipe Pack",
                text = {
                    "Open a free {C:attention}Recipe Pack{}",
                },
            },
            tag_smsn_honey_seal = {
                name = "Honey Seal Tag",
                text = {
                    "Adds a {C:money}Gold Seal{} to a",
                    "random unsealed card",
                    "when hand is drawn",
                    "{C:inactive}(Cannot be doubled)",
                },
            },
            tag_smsn_foil = {
                name = "Foil Tag",
                text = {
                    "Adds {C:dark_edition}Foil{} to a random",
                    "card without an Edition",
                    "when hand is drawn",
                    "{C:inactive}(Cannot be doubled)",
                },
            },
            tag_smsn_souvenir = {
                name = "Souvenir Tag",
                text = {
                    "Add {C:attention}3{} {C:dark_edition}Rambleberries{}",
                    "to your Berry Tray",
                    "{C:inactive}(Must have room){}",
                },
            },
        },

        Voucher = {
            v_smsn_park_ticket = {
                name = "Park Ticket",
                text = {
                    "{C:attention}+#1#{} Shop slot",
                    "{C:dark_edition}Rambleberries{} can appear",
                    "in the Shop and {C:attention}Picnic Packs{}",
                },
            },
            v_smsn_park_ticket_informative = {
                name = "Park Ticket",
                text = {
                    "{C:attention}+#1#{} Shop slot",
                    "{C:dark_edition}Rambleberries{} can appear",
                    "in the Shop and {C:attention}Picnic Packs{}",
                    "{C:purple}Rambley{} accompanies you this run",
                },
            },
            v_smsn_season_pass = {
                name = "Season Pass",
                text = {
                    "{C:dark_edition}Rambleberries{} are {C:attention}2X{}",
                    "as likely to appear in Shop",
                    "{C:attention}Picnic Packs{} offer {C:attention}+#2#{}",
                    "Berries to choose from",
                },
            },
            v_smsn_wax_cells = {
                name = "Wax Cells",
                text = {
                    "{C:attention}Gold Cards{} gain",
                    "{C:money}+$#1#{} held-in-hand value",
                },
            },
            v_smsn_royal_honeycomb = {
                name = "Royal Honeycomb",
                text = {
                    "{C:attention}Gold Cards{} gain an additional",
                    "{C:money}+$#1#{} held-in-hand value",
                },
            },
            v_smsn_seed_packet = {
                name = "Seed Packet",
                text = {
                    "Create a random {C:dark_edition}Berry Card{}",
                    "every {C:attention}#1#{} hands played",
                    "{C:inactive}(Currently #2#/#1#; must have room){}",
                },
            },
            v_smsn_twisted_garden = {
                name = "Twisted Garden",
                text = {
                    "{C:dark_edition}Berry Cards{} added to your Tray",
                    "have a {C:green}#1# in #2#{} chance to",
                    "become {C:dark_edition}Negative{}",
                },
            },
            v_smsn_sugar_coating = {
                name = "Sugar Coating",
                text = {
                    "First {C:attention}uneditioned{} card scored",
                    "each round gains a random {C:attention}Glaze{}",
                    "after scoring",
                },
            },
            v_smsn_lay_it_on_thick = {
                name = "Lay It On Thick",
                text = {
                    "{C:attention}Glazed Cards{} have a",
                    "{C:green}#1# in #2#{} chance to retain",
                    "their {C:attention}Glaze{} when activated",
                },
            },
        },

        Edition = {
            e_smsn_plentiful = {
                name = "Plentiful",
                text = { "Doubles the effect values", "of this {C:attention}Berry Card{}" },
            },

            e_smsn_redglaze = {
                name = "Strawberry Glazed",
                text = { "{X:mult,C:white}X#1#{} Mult", "{C:attention}Removes{} edition", "after scoring" },
            },
            e_smsn_blueglaze = {
                name = "Blueberry Glazed",
                text = { "{C:chips}+#1#{} Chips", "{C:attention}Removes{} edition", "after scoring" },
            },

            e_smsn_candyglaze = {
                name = "Sour Glazed",
                text = { "{X:chips,C:white}X#1#{} Chips", "{C:attention}Removes{} edition", "after scoring" },
            },
            e_smsn_brownglaze = {
                name = "Maple Glazed",
                text = { "{C:attention}+#1#{} hand size", "{C:attention}Removes{} edition", "after scoring or discard" },
            },
            e_smsn_yellowglaze = {
                name = "Lemon Poppy Glazed",
                text = {
                    "Earn {C:money}$#1#{} when", "played and scored", "{C:attention}Removes{} edition", "after scoring",
                },
            },

            e_smsn_orangeglaze = {
                name = "Honey Glazed",
                text = { "Return to hand", "after scoring", "{C:attention}Removes{} edition", "after scoring" },
            },

            e_smsn_greenglaze = {
                name = "Matcha Glazed",
                text = {
                    "Retrigger this card {C:attention}once{}",
                    "{C:attention}Removes{} edition when activated",
                },
            },

            e_smsn_rambunctious = {
                name = "Rambunctious",
                text = {
                    "{X:dark_edition,C:white}X#1#{} Score on Playing Cards",
                    "{X:dark_edition,C:white}X#2#{} Score on Jokers",
                },
            },

        },
        Back = {
            b_smsn_organic = {
                name = "Bountiful Deck",
                text = {
                    "{C:attention}+#1#{} Berry Tray slots",
                    "{C:attention}#2#{} Joker slot",
                    "{C:attention}Picnic Packs{} appear",
                    "{C:attention}3X{} as often",
                    "Start with {C:attention}Fruit Salad{}",
                },
                unlock = {
                    "Win a run on the",
                    "{C:attention}Bountiful Deck{}",
                },
            },

             b_smsn_frosted = {
                name = "Frosted Deck",
                text = {
                    "Start with {C:attention}The Page of Sweets{}",
                    "Add a {C:attention}Cookie Card{} to deck",
                    "at start of each Ante",
                },
                unlock = {
                    "Score {C:attention}3 Cookie Cards{}",
                    "in a single hand",
                },
            },

            b_smsn_cuddly = {
                name = "Cuddly Deck",
                text = {
                    "Start with a", "{C:mult}Holographic{} {C:attention}Guest Joker{}", "from {C:attention}Berries and Honey{}",
                },
                unlock = {
                    "Win a run while owning a",
                    "{C:attention}Guest Joker{} from",
                    "{C:attention}Berries and Honey{}",
                },
            },
            b_smsn_rokuyo = {
                name = "Rokuyo Deck",
                text = {
                    "{C:green}Listed probabilities{} are", "{C:attention}doubled{} or {C:red}halved{}",
                    "depending on Ante", "and current {C:attention}Blind{}",
                },
            },
            b_smsn_evilegg = {
                name = "Evil Egg Deck",
                text = { "{C:attention}I{} laid this egg", "(Testing for Jokers", "with easter egg art)" },
            },
            b_smsn_sticky = {
                name = "Sticky Deck",
                text = {
                    "Earn no {C:money}interest{}",
                    "Start with {C:attention}Wax Cells{} and",
                    "{C:attention}Royal Honeycomb{}",
                    "Start with {C:attention}The Devil{}",
                },
            },
            b_smsn_defunct = {
                name = "Defunct Deck",
                text = {
                    "Start with an {C:eternal}Eternal{} {C:dark_edition}Foil{}",
                    "{C:attention}Rambley Railroad{}",
                    "Start with no {C:attention}Queens{} or {C:attention}Kings{}",
                    "Added face cards become",
                    "{C:dark_edition}Holographic{}",
                },
                unlock = {
                    "Win a run with a {C:attention}Rambley Joker{}",
                    "on the {C:attention}Abandoned Deck{}",
                },
            },
            b_smsn_cellar = {
                name = "Cellar Deck",
                text = {
                    "Start with {C:eternal}Eternal{}",
                    "{C:attention}Fine Wine{} and a random",
                    "{C:dark_edition}Fermenting Berry{}",
                },
                unlock = {
                    "Use {C:attention}3 Berry Cards{} at",
                    "maximum fermentation",
                },
            },
        },

        Sleeve = {
            sleeve_smsn_organicsleeve = {
                name = "Bountiful Sleeve",
                text = {
                    "{C:attention}+#1#{} Berry Tray slots",
                    "{C:attention}#2#{} Joker slot",
                    "{C:attention}Picnic Packs{} appear",
                    "{C:attention}3X{} as often",
                    "Start with {C:attention}Fruit Salad{}",
                },
            },
            sleeve_smsn_organicsleeve_alt = {
                name = "Bountiful Sleeve",
                text = {
                    "Start the run with",
                    "{C:attention}Retinal Bloom{}",
                },
            },

            sleeve_smsn_frostedsleeve = {
                name = "Frosted Sleeve",
                text = {
                    "Start with {C:attention}The Page of Sweets{}",
                    "Add a {C:attention}Cookie Card{} to your deck",
                    "at the start of each Ante",
                },
            },
            sleeve_smsn_frostedsleeve_alt = {
                name = "Frosted Sleeve",
                text = {
                    "{C:attention}Cookie Cards{} added to",
                    "your deck gain a",
                    "{C:attention}random glaze{}",
                },
            },

            sleeve_smsn_cuddlysleeve = {
                name = "Cuddly Sleeve",
                text = {
                    "Start with a", 
                    "{C:mult}Holographic{} {C:attention}Guest Joker{}", 
                    "from {C:attention}Berries and Honey{}",
                },
            },
            sleeve_smsn_cuddlysleeve_alt = {
                name = "Cuddly Sleeve",
                text = {
                    "{C:attention}Guest{} and {C:attention}OC{} Jokers",
                    "are {C:attention}3X{} more likely",
                    "to appear",
                },
            },

            sleeve_smsn_stickysleeve = {
                name = "Sticky Sleeve",
                text = {
                    "Earn no {C:money}interest{}",
                    "Start with {C:attention}Wax Cells{} and",
                    "{C:attention}Royal Honeycomb{}",
                    "Start with {C:attention}The Devil{}",
                },
            },
            sleeve_smsn_stickysleeve_alt = {
                name = "Sticky Sleeve",
                text = {
                    "Start the run with", 
                    "{C:attention}Honey Dipper{}",
                },
            },

            sleeve_smsn_defunctsleeve = {
                name = "Defunct Sleeve",
                text = {
                    "Start with an {C:eternal}Eternal{}",
                    "{C:attention}Rambley Railroad{} and no face cards",
                    "in your deck",
                    "Face cards added to deck", 
                    "become {C:dark_edition}Holographic{}",
                },
            },
            sleeve_smsn_defunctsleeve_alt = {
                name = "Defunct Sleeve",
                text = {
                    "Start the run with", 
                    "{C:attention}Magic Trick{}", 
                    "Face cards added to deck",
                    "become {C:dark_edition}Polychrome{}",
                },
            },
        },

        Planet = {
            c_smsn_honeyhive = {
                name = "Honeyhive Galaxy",
            },
            c_smsn_indigo_orbit = {
                name = "Indigo Orbit",
                text = {
                    "Level up your {C:attention}most-played{} poker hand",
                    "once for every {C:attention}#1#{} Berries used this run",
                    "{C:inactive}(Max. #2# levels; currently #3# for #4#){}",
                },
            },
            c_smsn_craftworld = {
                name = "Craftworld",
                text = {
                    "Level up your {C:attention}last played{} poker hand",
                    "by {C:attention}#1#{} levels",
                     "{C:inactive}(Scales with enabled content mods)",
                    "{C:inactive}(Levels = log2(M + 1))",
                },
            },
           c_smsn_craft_moon = {
                name = "Craft Moon",
              text = {
                    "The next {C:planet}Planet{} card used",
                    "permanently gives {C:chips}+#1#{} extra Chips",
                    "and {C:mult}+#2#{} extra Mult per level",
                    "{C:inactive}(Scales with enabled content mods)",
                },
            },
            c_smsn_space_mushroom = {
                name = "Space Mushroom",
                text = {
                    "Level up your {C:attention}last played{} poker hand",
                    "for each unique {C:attention}Guest{} or {C:attention}OC{}",
                    "Joker owned this run",
                    "{C:inactive}(Currently +#1# levels)",
                },
            },
                        c_smsn_ripple_star = {
                    name = "Ripple Star",
                    text = {
                        "Level up your {C:attention}last played{} poker hand",
                        "for every {C:attention}3{}",
                        "unique Enhancements in your deck",
                        "{C:inactive}(Currently +#1# levels)",
                    },
                },
                c_smsn_sneezy_moon = {
                    name = "Sneezy Moon",
                    text = {
                        "Level up your {C:attention}last played{} poker hand",
                        "{C:green}#1# in #2#{} chance for",
                        "{C:attention}#3#{} additional levels",
                    },
                },
        },

        Recipe = {
            c_smsn_energy_bar = {
                name = "Granola",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Bonus Cards{}",
                    "{C:chips}+#2#{} Chips",
                },
            },
            c_smsn_secret_sauce = {
                name = "Secret Sauce",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Mult Cards{}",
                    "{C:mult}+#2#{} Mult",
                },
            },
            c_smsn_everything_seasoning = {
                name = "Everything Seasoning",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up {C:attention}Wild Cards{}",
                    "Randomly gain {C:chips}+#2#{} Chips, {C:mult}+#3#{} Mult,",
                    "{X:mult,C:white}+X#4#{} Mult, or {C:money}+$#5#{}",
                },
            },
            c_smsn_fortune_cookie = {
                name = "Fortune Cookie",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up {C:attention}Lucky Cards{}",
                    "{C:mult}+#2#{} Mult and {C:money}+$#3#{}",
                },
            },
            c_smsn_tempered_sugar = {
                name = "Tempered Sugar",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Glass Cards{}",
                    "{X:mult,C:white}+X#2#{} Mult",
                },
            },
            c_smsn_skillet_steak = {
                name = "Skillet Steak",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Steel Cards{}",
                    "{X:mult,C:white}+X#2#{} Mult",
                },
            },
            c_smsn_stone_soup = {
                name = "Stone Soup",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Stone Cards{}",
                    "{C:chips}+#2#{} Chips",
                },
            },
            c_smsn_golden_custard = {
                name = "Golden Custard",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Gold Cards{}",
                    "{C:mult}+#2#{} Mult while held in hand",
                },
            },
            c_smsn_shortbread_crumble = {
                name = "Shortbread Crumble",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Cookie Cards{}",
                    "{C:attention}+#2#{} activations before being eaten",
                },
            },
            c_smsn_rambleberry_pie = {
                name = "Rambleberry Pie",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Critter Cards{}",
                    "{C:chips}+#2#{} Chips per discarded card",
                },
            },
            c_smsn_sourdough_starter = {
                name = "Sourdough Starter",
                text = {
                    "{C:inactive}(lvl.#1#){} Level up",
                    "{C:attention}Sourdough Cards{}",
                    "{X:mult,C:white}+X#2#{} Mult",
                },
            },
        },

        Enhanced = {
            m_smsn_cookie = {
                name = "Cookie Card",
                text = {
                    "{C:chips}+#1#{} Chips, {C:mult}+#2#{} Mult",
                    "No rank or suit",
                    "Consumed after {C:attention}#3#{} triggers",
                },
            },

            m_smsn_sourdough = {
                name = "Sourdough Card",
                text = {
                    "{X:mult,C:white}X#1#{} Mult when scored",
                    "Gains {X:mult,C:white}X#2#{} Mult per",
                    "{C:attention}Sourdough Card{} destroyed this run",
                    "{C:inactive}(Currently {X:mult,C:white}X#3#{C:inactive} Mult)",
                },
            },

            m_smsn_critter = {
                name = "Critter Card",
                text = {
                    "Gains {C:chips}+#1#{} Chips per card",
                    "discarded this round when scored",
                    "{C:inactive}(Currently {C:chips}+#2#{C:inactive} Chips)",
                },
            },

        },

        Tarot = {

            c_smsn_snack = {
                name = "The Snack",
                text = {
                    "Enhances {C:attention}#1#{} selected",
                    "cards into a",
                    "{C:attention}#2#",
                },
            },

            c_smsn_mystery_shroom = {
                name = "Mystery Shroom",
                text = {
                    "Transform {C:attention}1{} selected Joker into",
                    "a random {C:attention}OC{} or {C:attention}Guest{} Joker",
                    "of the {C:attention}same rarity{}",
                },
            },

            c_smsn_cuff = { -- WEAR A CRITTER CUFF!
                name = "The Cuff",
                text = {
                    "Enhances {C:attention}#1#{} selected card",
                    "into a {C:attention}#2#{}",
                },
            },

            c_smsn_page_of_sweets = {
                name = "The Page of Sweets",
                text = {
                    "Applies a random {C:dark_edition}Glaze{}",
                    "to cards in hand without Edition",
                }
            },

        c_smsn_shark = {
        name = "Shark",
        text = {
                    "{C:red}Destroy{} {C:attention}1{} selected card",
                    "Duplicate a random card in hand",
                    "with {C:attention}doubled{} base and bonus values",
                }
        },

            c_smsn_luckycoin = {
            name = "Chance",
            text = {
                "{C:green}#1# in #2#{} chance",
                "to gain {C:money}$#3#{}"
            }
        },
        c_smsn_feather = {
            name = "Feather",
            text = {
                "All {C:green}probabilities{} are",
                "{C:attention}tripled{} for this round"
            }
        },
        c_smsn_book = {
            name = "Book",
            text = {
                "{C:red}+1{} Discard",
                "for the round"
            }
        }
       
        },

        Spectral = {

            c_smsn_rebrand = {
                name = "Rebrand",
                text = {
                    "Give {C:attention}1{} selected Joker or up to",
                    "{C:attention}#1#{} selected playing cards",
                    "{C:dark_edition}Rambunctious{} Edition",
                },
            },

              c_smsn_retinalbloom = {
                name = "Retinal Bloom",
                text = { "Add a {C:attention}Freshness Seal{}", "to {C:attention}1{} selected", "card in your hand" },
            },

              c_smsn_cloying = {
                name = "Cloying",
                text = { "{C:attention}Glazed Cards{} in your deck", "gain a random permanent {C:dark_edition}Edition{}", },
            },


            c_smsn_yharon = {
                name = "Yharon",
                text = {
                    "Doubles {C:chips}Chips{} and {C:chips}Bonus Chips{}",
                    "of all cards in hand",
                    "{C:red}-2{} hand size",
                }
            },

            c_smsn_megalodon = {
                name = "Megalodon",
                text = {
                    "Turn all cards in hand into",
                    "a random {C:attention}Face Card{}",
                    "Permanently lose {C:red}-1{} discard",
                }
            },


        },

        Other = {
        undiscovered_recipe = {
            name = "Undiscovered Recipe",
            text = {
                "Find this card in an unseeded run",
                "to learn what it does",
            },
        },
        smsn_fermentation = {
            name = "Fermentation",
            text = {
                "This Berry Card grows stronger",
                "at the end of each round it remains",
                "in the {C:attention}Berry Tray{}, up to its limit",
            },
        },
        smsn_card_extra_rambley_xscore = {
            text = { "{X:dark_edition,C:white}X#1#{} Rambley Score" },
        },
        smsn_fix_quantum_enhancements = {
            name = " ",
            text = { "PLEASE FIX", "QUANTUM ENHANCEMENTS" },
        },
        smsn_locoroco_growth = {
            name = "Etoule Pucoratte!",
            text = {
                "Increases this Joker's",
                "scoring bonuses by",
                "{C:attention}x#1#{}",
            },
        },

            smsn_freshness_seal = {
                name = "Freshness Seal",
                text = {
                    "Create a random {C:dark_edition}Berry Card{} whenever",
                    "a hand is played while this card is held in hand",
                    "{C:inactive,s:0.8}(Must have room){}",
                },
            },

             p_smsn_berry_jumbo = {
                name = "Jumbo Picnic Pack",
                group_name = "Picnic Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# {C:dark_edition}Berry Cards{} for Tray",
                },
            },
            p_smsn_prize_bubble = {
                name = "Prize Bubble",
                group_name = "Prize Bubble",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# Booster Packs{} to open",
                    "{C:inactive}(Prioritizes modded boosters){}",
                },
            },
            p_smsn_berry_mega = {
                name = "Mega Picnic Pack",
                group_name = "Picnic Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# {C:dark_edition}Berry Cards{} for Tray",
                },
            },
            p_smsn_berry_normal = {
                name = "Picnic Pack",
                group_name = "Picnic Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# {C:dark_edition}Berry Cards{} for Tray",
                },
            },
            p_smsn_recipe_normal = {
                name = "Recipe Pack",
                group_name = "Recipe Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# Recipe Cards{}",
                },
            },
            p_smsn_recipe_jumbo = {
                name = "Jumbo Recipe Pack",
                group_name = "Recipe Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# Recipe Cards{}",
                },
            },
            p_smsn_recipe_mega = {
                name = "Mega Recipe Pack",
                group_name = "Recipe Pack",
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2# Recipe Cards{}",
                },
            },
        },
    },

    misc = {
        achievement_names = {
            ach_smsn_dethroning_the_vaguepost_king = "Dethroning the Vaguepost King",
            ach_smsn_berry_good_run = "Berry Good Run",
            ach_smsn_the_sweet_life = "The Sweet Life",
            ach_smsn_vintage_reserve = "Vintage Reserve",
            ach_smsn_stained_glass = "Stained Glass",
            ach_smsn_yes_get_fatter = "Yes... get fatter...",
        },
        achievement_descriptions = {
            ach_smsn_dethroning_the_vaguepost_king = "Win a run with Silly Descriptions disabled :(",
            ach_smsn_berry_good_run = "Use 10 Berry Cards in a single run",
            ach_smsn_the_sweet_life = "End a round with 5 Gold cards in hand",
            ach_smsn_vintage_reserve = "Use a Berry Card at maximum fermentation",
            ach_smsn_stained_glass = "Have a Glass Card with a Glaze",
            ach_smsn_yes_get_fatter = "Use LocoRoco Berry Cards to make a Joker reach maximum size",
        },
        challenge_names = {
            c_smsn_half_full = "Half Full",
            c_smsn_glazed_and_confused = "Glazed and Confused",
            c_smsn_blend_or_bust = "Blend or Bust",
            c_smsn_liquid_assets = "Liquid Assets",
        },
        v_text = {
            ch_c_smsn_half_full_berry_shop = {
                "{C:dark_edition}Berry Cards{} can appear in shops",
            },
            ch_c_smsn_half_full_berry_price = {
                "{C:dark_edition}Berry Cards{} have a base cost of {C:money}$#1#{}",
            },
            ch_c_smsn_blend_shop_rate = {
                "{C:dark_edition}Berry Cards{} are {C:attention}#1#X{} as likely to appear in shops",
            },
            ch_c_smsn_picnic_pack_rate = {
                "{C:attention}Picnic Packs{} are {C:attention}#1#X{} as likely to appear in shops",
            },
            ch_c_smsn_blend_auto_use = {
                "Playing a hand automatically uses the {C:attention}leftmost Berry Card{}",
            },
            ch_c_smsn_blend_empty_loss = {
                "Playing a hand with an {C:red}empty Berry Tray{} ends the run",
            },
            ch_c_smsn_blend_or_bust_pool = {
                "Only {C:dark_edition}Berry Cards{} that activate with",
                "a played hand can appear randomly",
            },
            ch_c_smsn_liquid_assets_gold_cards = {
                "{C:attention}#1# random cards{} start as {C:attention}Gold{} cards",
            },
            ch_c_smsn_no_gold_held_money = {
                "{C:attention}Gold{} cards give no money while held in hand",
            },
        },
        tutorial = {
            smsn_berry_tut_1 = {
                "Oh! You found a Berry Card!",
                "These go in your Berry Tray.",
            },
            smsn_berry_tut_2 = {
                "Press this button to open or close the Tray!",
                "Berry Cards go here instead of your Consumable area!",
            },
            smsn_berry_tut_3 = {
                "Most berry cards give small boosts to your score,",
                "but some can deckfix a little too!",
            },
            smsn_berry_tut_4 = {
                "Some Berry Cards can ferment, too!",
                "Leave them in the Tray for a few rounds",
                "and they'll get stronger.",
            },
            smsn_berry_tut_5 = {
                "They're a little weak, but they're,",
                'very easy to come by,',
                "so don't be afraid to use 'em!",
            },
        },
        quips = {
            capu_hello1 = { "Hello! :3" },
            capu_hello2 = { "I'm Cappuchino!!!" },
            capu_hello3 = { "Hello! I'm Cappuchino!" },
        capu_hello4 = { "{f:smsn_madou}ぼくはカプチーノですぅぅぅ~ :3" },
            capu_capu = { "Cappuchino!!" },
            capu_ya = { "ya!!" },
        

            -- Samson Quips
        smsn_samson_loss_1 = { "Oof, a sticky situation?" },
        smsn_samson_loss_2 = { "We'll get 'em next time!" },
        smsn_samson_win_1 = { "Sweet victory!" },
        smsn_samson_win_2 = { "Right on the {C:money}honey{}!" },
        smsn_samson_win_3 = { "Myehehee, great job!" },
        smsn_samson_endless_1 = { "Thanks for playing!!" },
        smsn_samson_endless_2 = { "Too sweet to last..." },
        smsn_samson_endless_3 = { "Take a stretch break!" },

            -- Emmy Quips
        smsn_emmy_loss_1 = { "A shame...", },
        smsn_emmy_loss_2 = { "Oh, don't fret. We just need to guide", "things a bit closer next time." },
        smsn_emmy_win_1 = { "Another perfect batch!"},
        smsn_emmy_win_2 = { "We earned this! Go ahead,", "take all the time you need." },
        smsn_emmy_endless_1 = { "Mmmmhmhmhm~", "Do come again." },

        -- Mycom Game Over Quips
        smsn_mycom_loss_1 = { "{f:smsn_madou}何処へゆく？{}" },
        smsn_mycom_win_1 = { "{f:smsn_madou}ご主人様..." },
        smsn_mycom_endless_1 = { "{f:smsn_madou}手のなる方へ~" },
        smsn_mycom_endless_2 = { "{f:smsn_madou}クルクル回る" },

        -- Hercule Game Over Quips
        smsn_hercule_loss_1 = { "The winds simply shifted.", "Take my hand, it's okay." },
        smsn_hercule_loss_2 = { "Please don't be discouraged.", "Even strong gales must rest." },
        smsn_hercule_loss_3 = { "A gentle breeze wasn't", "quite enough this time." },
        smsn_hercule_loss_4 = { "It's okay.", "They say heaven wasn't","built in a day." },
        
        smsn_hercule_win_1 = { "A warm breeze." },
        smsn_hercule_win_2 = { "We found our path." },
        smsn_hercule_win_3 = { "Safe and sound." },
        
        smsn_hercule_endless_1 = { "Oh, look at you... you're exhausted.", "Come here, let me hold you." },
        smsn_hercule_endless_2 = { "You've pushed yourself far too hard.", "No more fighting today, please." },
        smsn_hercule_endless_3 = { "I couldn't pull us any further...", "I am so sorry." },



        },
        

        poker_hands = {
            smsn_honeypot = "Honeypot",
        },
        poker_hand_descriptions = {
            smsn_honeypot = { "5 Gold cards" },
        },
        v_dictionary = {
            a_art = { "Art: #1#" },
            a_code = { "Code: #1#" },
            a_idea = { "Idea: #1#" },
            a_character = { "Char: #1#" },
            a_xchips = "X#1# Chips",
            a_berries = "+#1# Berry Cards",
            a_smsn_oberry_reward = "Tier #1# reward!",
        },

        dictionary = {
            b_smsn_wiki_page = "Wiki Page",
            b_smsn_replay_berry_tutorial = "Replay Berry Tutorial",
            k_smsn_refunded = "Refunded!",
            k_smsn_one_bajillion = "1 bajillion",
            k_smsn_beeline = "Gold card to top!",
            k_smsn_preheated = "Preheated!",
            k_smsn_plus_berries = "+#1# Berry Cards",
            k_smsn_picnic_ex = "Picnic!",
            k_smsn_prize_bubble = "Prize Bubble",
            k_smsn_prize_bubble_ex = "Prize Bubble!",
            k_smsn_recipe_pack = "Recipe Pack",
            k_smsn_plus_recipe = "+1 Recipe Card",
            k_recipe = "Recipe Card",
            b_recipe_cards = "Recipe Cards",
            k_smsn_planet_prepared_ex = "Prepared!",
            k_smsn_achoo_ex = "ACHOO!",
            k_smsn_oberry_no_reward = "No reward!",

            k_smsn_title_splash_01 = "Fresh from the Tray!",
            k_smsn_title_splash_02 = "Berry nice!",
            k_smsn_title_splash_03 = "Also try neonflame!",
            k_smsn_title_splash_04 = "NOT THE BEES",
            k_smsn_title_splash_05 = "Now with more berries!",
            k_smsn_title_splash_06 = "My kitchen sink mod!",
            k_smsn_title_splash_07 = "Picnic approved!",
            k_smsn_title_splash_08 = "Sweet, tart, and silly!",
            k_smsn_title_splash_09 = "collect my berries",
            k_smsn_title_splash_10 = "Thanks for playing!",
            k_smsn_title_splash_11 = "I just thought it'd be funny.",
            k_smsn_title_splash_12 = "mrrrow mrow meow :3",
            k_smsn_title_splash_13 = "sponsor me, uniquegeese",
            k_smsn_title_splash_14 = "Smooth like butter!",
            k_smsn_title_splash_rare_01 = "Held together by bad ideas!",
            k_smsn_title_splash_rare_02 = "Balance is a suggestion!",
            k_smsn_title_splash_rare_03 = "Probably dishwasher safe!",
            k_smsn_title_splash_rare_04 = "One more Joker wouldn't hurt...",
            k_smsn_title_splash_rare_05 = "im tired",
            k_smsn_title_splash_birthday = "Happy Birthday, Camostar34!",


                k_smsn_shitpost_items = "Shitpost Items in pool",
                k_smsn_shitpost_items_desc_1 = "Let {C:red}Shitpost Items{} appear during runs",
                k_smsn_shitpost_items_desc_2 = "Includes Jokers + joke Blinds",
                k_smsn_shitpost_items_desc_3 = "{C:inactive}(Changes take effect when a run starts)",

            k_smsn_silly_descriptions = "Silly Descriptions",
            k_smsn_silly_descriptions_desc_1 = "Certain gamepieces use",
            k_smsn_silly_descriptions_desc_2 = "{C:attention,E:smsn_shaking}intentionally shitty{} descriptions!",
            k_smsn_silly_descriptions_desc_3 = "Turn this off if that isn't your fancy",


            k_smsn_reduced_mess_effects = "Reduced Mess Effects",
            k_smsn_reduced_mess_effects_desc_1 = "Makes {C:attention}The Mess{} easier on the eyes",
            k_smsn_reduced_mess_effects_desc_2 = "{C:inactive}(Does not affect gameplay){}",

            k_smsn_animated_backgrounds = "Animated Backgrounds",
            k_smsn_background_full = "Full",
            k_smsn_background_reduced = "Reduced",
            k_smsn_background_off = "Off",
            k_smsn_animated_backgrounds_desc_1 = "Affects special background layers",
            k_smsn_animated_backgrounds_desc_2 = "Reduced uses one slow layer",
            k_smsn_animated_backgrounds_desc_3 = "Off uses the normal background",


            k_smsn_character_voice_volume = "Character Voice Volume",
            k_smsn_character_voice_desc_1 = "Adjust volume of quip sound effects",
            k_smsn_character_voice_desc_2 = "Does not affect Jimbo or vanilla sound effects",

            k_smsn_chatty_characters = "Chatty Characters",
            k_smsn_chatty_none = "None",
            k_smsn_chatty_normal = "Normal",
            k_smsn_chatty_frequent = "Frequent",
            k_smsn_chatty_characters_desc_1 = "Controls how often Cappuchino and companion Rambley talk",
            k_smsn_chatty_characters_desc_2 = "None disables quips and Rambley's companion appearances",


            k_smsn_outside_game_music = "Outside-Game Music",
            k_smsn_outside_game_music_desc_1 = "Plays non-Balatro VGM",
            k_smsn_outside_game_music_desc_2 = "Disable for a more {C:attention,E:1}streamer-friendly{} experience!",

            k_smsn_dancing_cards = "Dancing Cards",
            k_smsn_dancing_cards_desc_1 = "Cards will pulse to the beat",
            k_smsn_dancing_cards_desc_2 = "of supported music",



            k_smsn_plus_tag = "+ Tag",
            k_smsn_sealed_ex = "Sealed!",
            k_smsn_fermented = "Fermented!",
            k_smsn_aged = "Aged!",
            k_smsn_locoroco_growth = "Grew!",
            k_smsn_foil_ex = "Foil!",
            k_smsn_souvenir_ex = "Souvenir!",
            k_smsn_under_hat = "Under the Hat!",
            k_smsn_stored_card = "Stored Card",
            b_smsn_hold = "HOLD",
            b_berry_cards = "Berry Cards",
            k_plus_berry = "+1 Berry Card",
            k_berry = "Berry Card",
            k_plus_commonrambley = "All Aboard!",
            k_plus_uncommonrambley = "YMMY BRRY",
            k_plus_rarerambley = "Bleep Bloop",
            k_plus_dumpyrambley = "butt",
            k_plus_legendaryrambley = "For You, Buddy!",
            k_rambleactive = "active",
            k_rambleinactive = "inactive",
            k_littlelad = "Upgrade!!",
            k_m_smsn_glazed_ex = "Glazed!",
            k_smsn_kaboom_ex = "Died!",
            k_smsn_disappeared_ex = "Disappeared!",
            k_smsn_yoink_ex = "Yoink!",
            k_smsn_tag = "+1 Tag!",

            k_smsn_picnic_pack = "Picnic Pack",

            k_oc = "Original Character",
            k_guest = "Guest Joker",
            k_shitpost = "Shitpost Joker",
            k_bitsandbops = "Bits & Bops",
            k_sesamestreet = "Sesame Street",
            k_hamtaro = "Hamtaro",
            k_rambley = "Indigo Park",
            k_starburst = "Starburst",
            k_warioware = "Warioware",
            k_slimerancher = "Slime Rancher",
            k_ykw = "Yokai Watch",
            k_bugsnax = "Bugsnax",
            k_yuru = "Yuru-chara / Mascot",
            k_dr = "Danganronpa",
            k_wip = "NOT CODED",
            k_rhythmheaven = "Rhythm Heaven",
            k_mario = "Mario",
            k_littlebigplanet = "LittleBigPlanet",
            k_katamari = "Katamari Damacy",
            k_kirby = "Kirby",
            k_galaxy = "Galaxy",

        },
        labels = {
            -- Editions
            smsn_plentiful = "Plentiful",
            smsn_redglaze = "Strawberry Glazed",
            smsn_blueglaze = "Blueberry Glazed",
            smsn_yellowglaze = "Lemon Poppy Glazed",
            smsn_brownglaze = "Maple Glazed",
            smsn_orangeglaze = "Honey Glazed",
            smsn_candyglaze = "Sour Glazed",
            smsn_greenglaze = "Matcha Glazed",
            smsn_rambunctious = "Rambunctious",

            -- Seals
            smsn_freshness_seal = "Freshness Seal",

        },
    },

}
