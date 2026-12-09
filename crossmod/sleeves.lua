--BOUNTIFUL
CardSleeves.Sleeve({ 
    name = "Bountiful Sleeve",
    key  = "organicsleeve",
    pos  = { x = 5, y = 0 }, 
    atlas = "smsnsleeve",
    unlocked = true,
    
    config = {
        berry_tray_slots = 2,
        picnic_pack_rate = 3,
        joker_slot = -1,
    },

    loc_vars = function(self)
        if self.get_current_deck_key() == "b_smsn_organic" then
            return { key = self.key .. "_alt", vars = {} }
        end
        return { key = self.key, vars = { self.config.berry_tray_slots, self.config.joker_slot } }
    end,

    apply = function(self)
        if self.get_current_deck_key() ~= "b_smsn_organic" then
            SMSN_apply_bountiful_modifiers(self.config)
            G.GAME.starting_params.joker_slots =
                (G.GAME.starting_params.joker_slots or 0) + self.config.joker_slot
        else
           
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card{
                        set              = 'Spectral',
                        area             = G.consumeables,
                        skip_materialize = true,
                        key              = "c_smsn_retinalbloom",
                        no_edition       = true,
                    }
                    return true
                end
            }))
        end
    end
})


CardSleeves.Sleeve({
    name = "Sticky Sleeve",
    key = "stickysleeve",
    pos = { x = 0, y = 0 },
    atlas = "smsnsleeve",
    unlocked = true,
    
    config = {
        consumables = { 'c_devil' },
        no_interest = true,
    },

    loc_vars = function(self, info_queue)
        if self.get_current_deck_key() == "b_smsn_sticky" then
            return { key = self.key .. "_alt", vars = {} }
        end
        if info_queue then
            info_queue[#info_queue + 1] = G.P_CENTERS.c_devil
            info_queue[#info_queue + 1] = G.P_CENTERS.m_gold
            info_queue[#info_queue + 1] = G.P_CENTERS.v_smsn_wax_cells
            info_queue[#info_queue + 1] = G.P_CENTERS.v_smsn_royal_honeycomb
        end
        return { key = self.key, vars = {} }
    end,

    apply = function(self)
        if self.get_current_deck_key() ~= "b_smsn_sticky" then
            if G and G.GAME and G.GAME.modifiers then
                G.GAME.modifiers.no_interest = true
            end

            SMSN_apply_starting_voucher("v_smsn_wax_cells")
            SMSN_apply_starting_voucher("v_smsn_royal_honeycomb")
            
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card{
                        set              = 'Consumable',
                        area             = G.consumeables,
                        skip_materialize = true,
                        key              = "c_devil",
                        no_edition       = true,
                    }
                    return true
                end
            }))
        else
           
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card{
                        set              = 'Joker',
                        area             = G.jokers,
                        skip_materialize = true,
                        key              = "j_smsn_honeyjar", 
                        no_edition       = true,
                    }
                    return true
                end
            }))
        end
    end
})

-- FROSTED
CardSleeves.Sleeve({
    name = "Frosted Sleeve",
    key = "frostedsleeve",
    pos = { x = 3, y = 0 },
    atlas = "smsnsleeve",
    unlocked = true,
    
    config = {
        consumables = { 'c_smsn_page_of_sweets' }, 
    },

    loc_vars = function(self)
        return {
            key = self.get_current_deck_key() == "b_smsn_frosted" and self.key .. "_alt" or self.key,
            vars = {},
        }
    end,

    apply = function(self)
        if self.get_current_deck_key() ~= "b_smsn_frosted" then
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card{
                        set              = 'Consumable',
                        area             = G.consumeables,
                        skip_materialize = true,
                        key              = "c_smsn_page_of_sweets",
                        no_edition       = true,
                    }
                    SMSN_add_cookie_card()
                    return true
                end
            }))
        else
           
            if G and G.GAME and G.GAME.modifiers then
                G.GAME.modifiers.smsn_frosted_combo = true
            end
        end
    end,

    calculate = function(self, back, context)
        if self.get_current_deck_key() ~= "b_smsn_frosted" and context.ante_change and
            context.ante_end and context.ante_change > 0 then
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMSN_add_cookie_card()
                    return true
                end,
            }))
        end

        if context.playing_card_added and context.cards and self.get_current_deck_key() == "b_smsn_frosted" then
            for _, _card in pairs(context.cards) do
                local edition_center = _card.edition and _card.edition.key and G.P_CENTERS[_card.edition.key]
                local already_glazed = edition_center and edition_center.pools and edition_center.pools.Glaze
                if _card.config and _card.config.center and _card.config.center.key == 'm_smsn_cookie' and
                    not already_glazed then
                    smsn_apply_random_glaze(_card)
                end
            end
        end
    end
})

--DEFUNCT
CardSleeves.Sleeve({ 
  name     = "Defunct Sleeve",
  key      = "defunctsleeve",
  pos      = { x = 2, y = 0 },
  atlas    = "smsnsleeve",
  unlocked = true,
  
  loc_vars = function(self)
    if self.get_current_deck_key() == "b_smsn_defunct" then
      return {
        key = self.key .. "_alt",
        vars = { localize { type = 'name_text', key = 'v_magic_trick', set = 'Voucher' } },
      }
    end
    return { key = self.key, vars = {} }
  end,

  apply = function(self)
    if self.get_current_deck_key() == "b_smsn_defunct" then
      G.GAME.used_vouchers.v_magic_trick = true
      G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
      G.E_MANAGER:add_event(Event({
        func = function()
          Card.apply_to_run(nil, G.P_CENTERS.v_magic_trick)
          return true
        end
      }))
      G.GAME.modifiers = G.GAME.modifiers or {}
      G.GAME.modifiers.smsn_defunct_combo = true
    else
      G.GAME.starting_params.no_faces = true

      G.E_MANAGER:add_event(Event({
        func = function()
          local rambley_card = SMODS.add_card{
            set              = 'Joker',
            area             = G.jokers,
            skip_materialize = true,
            key              = "j_smsn_commonrambley",
            no_edition       = true,
          }
          rambley_card:set_eternal(true)
          return true
        end
      }))
    end
  end,

  calculate = function(self, back, context)
    if context.playing_card_added and context.cards then
      for _, _card in pairs(context.cards) do
        if _card:is_face() then
          if self.get_current_deck_key() == "b_smsn_defunct" then
            _card:set_edition({polychrome = true}, true, true)
          else
            _card:set_edition({holo = true}, true, true)
          end
        end
      end
    end
  end,
})



-- CUDDLY
CardSleeves.Sleeve({
    name = "Cuddly Sleeve",
    key = "cuddlysleeve",
    pos = { x = 4, y = 0 }, 
    atlas = "smsnsleeve",
    unlocked = true,
    loc_vars = function(self)
        return {
            key = self.get_current_deck_key() == "b_smsn_cuddly" and self.key .. "_alt" or self.key,
            vars = {},
        }
    end,

    apply = function(self, back)
        if self.get_current_deck_key() ~= "b_smsn_cuddly" then
        
            G.E_MANAGER:add_event(Event({
                func = function()
                    local guest_pool = {}
                    for k, v in pairs(G.P_CENTERS) do
                        if v.pools and v.pools.guest and string.match(k, "smsn_") then
                            guest_pool[#guest_pool + 1] = k
                        end
                    end

                    local chosen_guest = 'j_joker'
                    if #guest_pool > 0 then
                        chosen_guest = pseudorandom_element(guest_pool, pseudoseed('cuddly_sleeve_spawn'))
                    end

                    local card = create_card('Joker', G.jokers, nil, nil, nil, nil, chosen_guest, 'cuddly_spawn')
                    card:set_edition({ holo = true }, true, true)
                    card:add_to_deck()
                    G.jokers:emplace(card)
                    
                    return true
                end
            }))
        else
    
            if G and G.GAME and G.GAME.modifiers then
                G.GAME.modifiers.smsn_cuddly_boost = true
            end
        end
    end
})

