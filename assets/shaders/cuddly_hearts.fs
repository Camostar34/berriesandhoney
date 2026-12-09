#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define CUDDLY_PRECISION highp
#else
    #define CUDDLY_PRECISION mediump
#endif

extern CUDDLY_PRECISION float time;
extern CUDDLY_PRECISION float motion_time;
extern CUDDLY_PRECISION float bg_alpha;
extern CUDDLY_PRECISION float blind_intensity;
extern CUDDLY_PRECISION float animation_mode;

float cuddly_hash(vec2 p)
{
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float cuddly_noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(cuddly_hash(i), cuddly_hash(i + vec2(1.0, 0.0)), u.x),
        mix(cuddly_hash(i + vec2(0.0, 1.0)), cuddly_hash(i + vec2(1.0, 1.0)), u.x),
        u.y
    );
}

float cuddly_heart_sdf(vec2 p)
{
    p.x = abs(p.x);
    if (p.x + p.y > 1.0) {
        vec2 q = p - vec2(0.25, 0.75);
        return length(q) - 0.35355339;
    }

    vec2 top = p - vec2(0.0, 1.0);
    vec2 point = p - 0.5 * max(p.x + p.y, 0.0);
    return sqrt(min(dot(top, top), dot(point, point))) * sign(p.x - p.y);
}

vec4 cuddly_heart(
    vec2 screen_uv,
    float aspect,
    float index,
    float seed,
    float progress,
    float distant
)
{
    float seed_b = cuddly_hash(vec2(index * 3.7 + 8.1, index + 19.4));
    float seed_c = cuddly_hash(vec2(index + 27.3, index * 5.1 + 2.8));

    float x = mix(-0.07, 1.07, seed);
    if (index < 0.5) x = -0.035;
    if (index > 8.5) x = 1.045;

    float travel = mix(1.22, -0.22, progress);
    float sway_speed = mix(0.72, 1.18, seed_b);
    float sway = sin(motion_time * sway_speed + seed_c * 6.28318) * mix(0.010, 0.030, seed);
    vec2 position = vec2(x + sway, travel);

    vec2 local = screen_uv - position;
    local.x *= aspect;

    float base_tilt = mix(-0.1745, 0.1745, seed_b);
    float rock_speed = mix(0.78, 1.25, seed_c);
    float angle = base_tilt + sin(motion_time * rock_speed + seed * 9.0)
        * mix(0.0698, 0.0920, blind_intensity);
    float cosine = cos(angle);
    float sine = sin(angle);
    local = mat2(cosine, -sine, sine, cosine) * local;

    float size = distant
        * mix(0.245, 0.345, seed_c)
        + (1.0 - distant) * mix(0.110, 0.185, seed_c);
    local /= size;

    // The heart and its glow are fully transparent outside this conservative
    // box, so distant fragments skip the SDF and its smoothstep chain.
    if (abs(local.x) > 1.55 || local.y < -1.20 || local.y > 1.10) {
        return vec4(0.0);
    }

// It's hard to grow if you can't see the sun
// And the roof is made of love, love love
// That's when you learn to HATE everyone
// Until you're all alone.
    vec2 heart_point = vec2(local.x, -local.y) * 0.92;
    heart_point.y += 0.48;
    float distance_to_heart = cuddly_heart_sdf(heart_point);
    float line_width = mix(0.030, 0.046, 1.0 - distant);
    float softness = mix(0.018, 0.012, 1.0 - distant);
    float outline = 1.0 - smoothstep(line_width, line_width + softness, abs(distance_to_heart));
    float glow = 1.0 - smoothstep(line_width + 0.015, line_width + 0.105, abs(distance_to_heart));

    float fade_in = smoothstep(0.0, 0.15, progress);
    float fade_out = 1.0 - smoothstep(0.75, 1.0, progress);
    float alpha = (outline + glow * 0.10) * fade_in * fade_out;
    alpha *= mix(0.46, 0.76, 1.0 - distant) * (1.0 + blind_intensity * 0.12);

    vec3 cream = vec3(1.00, 0.91, 0.82);
    vec3 rose = vec3(0.94, 0.37, 0.48);
    vec3 coral = vec3(1.00, 0.48, 0.43);
    vec3 heart_colour = distant
        * mix(cream, vec3(1.00, 0.73, 0.73), seed)
        + (1.0 - distant) * mix(rose, coral, seed_b);
    heart_colour = mix(heart_colour, vec3(1.00, 0.30, 0.43), blind_intensity * 0.25);
    return vec4(heart_colour, clamp(alpha, 0.0, 1.0));
}

vec3 cuddly_swirl(vec2 pixel_screen, vec2 resolution, vec3 peach, vec3 pink, vec3 rose)
{
    float pixel_size = max(4.0, length(resolution) / 700.0);
    vec2 uv = (floor(pixel_screen / pixel_size) * pixel_size - 0.5 * resolution)
        / length(resolution);
    float radius = length(uv);
    float strength = clamp(blind_intensity, 0.0, 1.0);
    float spin_ease = 0.28;
    float spin = motion_time * spin_ease * 0.30 + 302.2;
    float angle = atan(uv.y, uv.x) + spin
        - spin_ease * 20.0 * (0.72 * radius + 0.28);
    vec2 midpoint = (resolution / length(resolution)) * 0.5;
    uv = vec2(radius * cos(angle) + midpoint.x, radius * sin(angle) + midpoint.y) - midpoint;
    uv *= mix(25.0, 34.0, strength);

    float flow_time = motion_time * 0.42;
    vec2 flow = vec2(uv.x + uv.y);
    for (int i = 0; i < 5; i++) {
        if (animation_mode > 1.5 || i < 3) {
            flow += uv + cos(length(uv));
            uv += 0.5 * vec2(
                cos(5.1123314 + 0.353 * flow.y + flow_time * 0.131121),
                sin(flow.x - 0.113 * flow_time)
            );
            uv -= cos(uv.x + uv.y) - sin(uv.x * 0.711 - uv.y);
        }
    }

    float contrast = mix(1.50, 2.55, strength);
    float paint = min(2.0, max(0.0, length(uv) * 0.035 * contrast));
    float broad_band = 0.5 + 0.5 * sin(paint * 3.14159);
    float fine_band = pow(0.5 + 0.5 * sin(paint * 7.4 - motion_time * 0.14), 5.0);
    vec3 swirl = mix(peach, pink, broad_band);
    swirl = mix(swirl, rose, fine_band * mix(0.18, 0.48, strength));
    return swirl;
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec2 resolution = max(love_ScreenSize.xy, vec2(1.0));
    vec2 screen_uv = screen_coords / resolution;
    float pixel_size = max(4.0, length(resolution) / 520.0);
    vec2 pixel_screen = (floor(screen_coords / pixel_size) + 0.5) * pixel_size;
    vec2 heart_uv = pixel_screen / resolution;
    float aspect = resolution.x / resolution.y;

    float strength = clamp(blind_intensity, 0.0, 1.0);
    vec3 cream = mix(vec3(1.00, 0.83, 0.70), vec3(1.00, 0.67, 0.43), strength);
    vec3 blush = mix(vec3(0.94, 0.49, 0.58), vec3(0.94, 0.24, 0.42), strength);
    vec3 rose = mix(vec3(0.82, 0.32, 0.45), vec3(0.62, 0.08, 0.26), strength);
    float vertical = smoothstep(0.0, 1.0, screen_uv.y);
    vec3 result = mix(cream, blush, vertical * 0.82);

    float cloud = cuddly_noise(screen_uv * vec2(2.3, 1.7) + vec2(time * 0.003, 4.2));
    result = mix(result, mix(blush, rose, cloud), 0.065);
    vec3 swirl = cuddly_swirl(pixel_screen, resolution, cream, blush, rose);
    result = mix(result, swirl, mix(0.62, 0.82, strength));

    for (int i = 0; i < 10; i++) {
        if (animation_mode > 1.5 || i < 5) {
            float fi = float(i);
            float seed = cuddly_hash(vec2(fi + 1.9, fi * 4.3 + 0.7));
            float speed = mix(0.034, 0.055, cuddly_hash(vec2(fi * 2.7, fi + 11.2)));
            float progress = fract(motion_time * speed + fi / 10.0 + seed * 0.09);
            float distant = 1.0 - step(4.5, fi);
            vec4 heart = cuddly_heart(heart_uv, aspect, fi, seed, progress, distant);
            result = mix(result, heart.rgb, heart.a);
        }
    }

    float edge = length((screen_uv - 0.5) * vec2(0.78, 1.0));
    float vignette = 1.0 - smoothstep(0.26, 0.78, edge);
    result *= 0.88 + 0.12 * vignette;
    result = clamp(result, 0.0, 1.0);
    return vec4(result, clamp(bg_alpha, 0.0, 1.0) * color.a);
}
