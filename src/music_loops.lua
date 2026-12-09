-- music_loops.lua
if not SMSN_music_loops_hook_installed then
    SMSN_music_loops_hook_installed = true
    local smsn_mod = SMODS.current_mod
    local inject_ref = SMODS.Sound.inject

    local function finite_number(value)
        return type(value) == "number" and value == value and math.abs(value) < math.huge
    end

    function SMODS.Sound:inject(...)
        local loop_start = self.loop_start or 0
        local has_loop = self.mod == smsn_mod and (self.loop_start ~= nil or self.loop_end ~= nil)
        local valid_loop = has_loop and self.key:find("music")
            and finite_number(loop_start) and loop_start >= 0
            and (self.loop_end == nil or finite_number(self.loop_end) and self.loop_end > loop_start)

        if has_loop and not valid_loop then
            sendWarnMessage("Invalid music loop points for " .. self.key .. "; using normal playback.", "SMSN")
        end
        if valid_loop and not self.smsn_preserve_sync then
            self.sync = false
        end

        local beat_offset = self.beat_offset or 0
        local dance_intensity = self.dance_intensity or 1
        local dance_alternate = self.dance_alternate == true
        local dance_soft_intensity = self.dance_soft_intensity
        if dance_alternate and dance_soft_intensity == nil then
            dance_soft_intensity = dance_intensity * 0.6
        end
        local valid_beat = finite_number(self.bpm) and self.bpm > 0
            and finite_number(beat_offset)
            and finite_number(dance_intensity) and dance_intensity >= 0
            and (not dance_alternate
                or finite_number(dance_soft_intensity) and dance_soft_intensity >= 0)

        local result = inject_ref(self, ...)
        if valid_loop or valid_beat then
            G.SOUND_MANAGER.channel:push({
                type = "smsn_music_loop",
                sound_code = self.sound_code,
                loop_start = valid_loop and loop_start / 1000 or nil,
                loop_end = valid_loop and self.loop_end and self.loop_end / 1000 or nil,
                preserve_sync = valid_loop and self.smsn_preserve_sync == true,
                bpm = valid_beat and self.bpm or nil,
                beat_offset = valid_beat and beat_offset / 1000 or nil,
                dance_intensity = valid_beat and dance_intensity or nil,
                dance_alternate = valid_beat and dance_alternate or false,
                dance_soft_intensity = valid_beat and dance_soft_intensity or nil,
            })
        end
        return result
    end
end
