SMSN_RHYTHM_CHANNEL = love.thread.getChannel("smsn_music_position")
SMSN_DANCE_PULSE = 0
SMSN_DANCE_ACTIVE = false

function SMSN_update_music_beat()
    local sample = SMSN_RHYTHM_CHANNEL:pop()
    while sample do
        SMSN_DANCE_CLOCK = sample
        sample = SMSN_RHYTHM_CHANNEL:pop()
    end

    SMSN_DANCE_PULSE = 0
    SMSN_DANCE_ACTIVE = SMSN_config().dancing_cards ~= false
        and SMSN_DANCE_CLOCK ~= nil
        and SMSN_DANCE_CLOCK.playing == true
        and SMSN_DANCE_CLOCK.bpm ~= nil
    if not SMSN_DANCE_ACTIVE then return end

    local elapsed = love.timer.getTime() - SMSN_DANCE_CLOCK.at
    if elapsed < 0 or elapsed > 0.25 then
        SMSN_DANCE_ACTIVE = false
        return
    end

    local pos = SMSN_DANCE_CLOCK.position + elapsed * SMSN_DANCE_CLOCK.pitch
    if SMSN_DANCE_CLOCK.loop_end and pos >= SMSN_DANCE_CLOCK.loop_end then
        pos = SMSN_DANCE_CLOCK.loop_start
            + (pos - SMSN_DANCE_CLOCK.loop_end)
                % (SMSN_DANCE_CLOCK.loop_end - SMSN_DANCE_CLOCK.loop_start)
    end

    local beats = (pos - SMSN_DANCE_CLOCK.beat_offset) * SMSN_DANCE_CLOCK.bpm / 60
    if beats < 0 then return end

    local phase = (beats % 1) > 1 - 1e-9 and 0 or (beats % 1)
    if phase < 0.45 then
        local intensity = SMSN_DANCE_CLOCK.dance_intensity or 1
        if SMSN_DANCE_CLOCK.dance_alternate and math.floor(beats + 1e-9) % 2 == 0 then
            intensity = SMSN_DANCE_CLOCK.dance_soft_intensity or intensity * 0.6
        end
        SMSN_DANCE_PULSE = 0.045 * intensity * (1 - phase / 0.45) ^ 3
    end
end

if not SMSN_dancing_cards_hook_installed then
    SMSN_dancing_cards_hook_installed = true
    local draw_ref = Card.draw

    function Card:draw(...)
        if not SMSN_DANCE_ACTIVE
            or SMSN_DANCE_PULSE == 0
            or (SMSN_runtime_audio_suppressed and SMSN_runtime_audio_suppressed())
            or not self.VT then
            return draw_ref(self, ...)
        end

        self.VT.scale = self.VT.scale * (1 + SMSN_DANCE_PULSE)
        if self.children then
            for _, child in pairs(self.children) do
                if child.VT then
                    child.VT.scale = child.VT.scale * (1 + SMSN_DANCE_PULSE)
                end
            end
        end

        draw_ref(self, ...)

        self.VT.scale = self.VT.scale / (1 + SMSN_DANCE_PULSE)
        if self.children then
            for _, child in pairs(self.children) do
                if child.VT then
                    child.VT.scale = child.VT.scale / (1 + SMSN_DANCE_PULSE)
                end
            end
        end
    end
end
