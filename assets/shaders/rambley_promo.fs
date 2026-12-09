#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define RAMBLEY_PRECISION highp
#else
    #define RAMBLEY_PRECISION mediump
#endif

extern RAMBLEY_PRECISION float time;
extern RAMBLEY_PRECISION float scroll_time;
extern RAMBLEY_PRECISION float bg_alpha;
extern RAMBLEY_PRECISION float deck_amount;
extern RAMBLEY_PRECISION float blind_intensity;
extern RAMBLEY_PRECISION float animation_mode;

float rambley_ring(vec2 uv, vec2 center, float radius, float width)
{
    return 1.0 - smoothstep(width, width + 0.008, abs(length(uv - center) - radius));
}

float rambley_arc(vec2 uv, vec2 center, float radius, float width, float start, float end)
{
    vec2 point = uv - center;
    float angle = atan(point.y, point.x);
    float ring = 1.0 - smoothstep(width, width + 0.008, abs(length(point) - radius));
    float angle_mask = smoothstep(start, start + 0.12, angle)
        * (1.0 - smoothstep(end - 0.12, end, angle));
    return ring * angle_mask;
}

float rambley_halftone(vec2 uv, float aspect)
{

    vec2 grid = vec2((uv.x + scroll_time) * aspect, uv.y) * 54.0;
    vec2 cell = fract(grid) - 0.5;
    float row_offset = step(0.5, fract(floor(grid.y) * 0.5)) * 0.5;
    cell.x = fract(grid.x + row_offset) - 0.5;
    float dots = 1.0 - smoothstep(0.18, 0.235, length(cell));
    float lower_fade = smoothstep(0.18, 0.92, uv.y);
    float side_fade = smoothstep(-0.20, 0.95, uv.x + uv.y * 0.28);
    return dots * mix(0.38, 1.0, lower_fade * side_fade);
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec2 resolution = max(love_ScreenSize.xy, vec2(1.0));
    float pixel_size = max(3.0, length(resolution) / 760.0);
    vec2 pixel_screen = (floor(screen_coords / pixel_size) + 0.5) * pixel_size;
    vec2 uv = pixel_screen / resolution;
    float aspect = resolution.x / resolution.y;
    float defunct = clamp(deck_amount, 0.0, 1.0);
    float strength = clamp(blind_intensity, 0.0, 1.0);
    float purple_amount = smoothstep(0.04, 0.60, strength);
    float showdown_amount = smoothstep(0.60, 1.0, strength);

    vec3 cobalt = mix(vec3(0.035, 0.33, 0.78), vec3(0.11, 0.36, 0.66), defunct);
    vec3 sky = mix(vec3(0.08, 0.66, 0.94), vec3(0.20, 0.61, 0.78), defunct);
    vec3 cyan = mix(vec3(0.30, 0.88, 0.96), vec3(0.40, 0.78, 0.82), defunct);
    vec3 deep_blue = mix(vec3(0.025, 0.22, 0.57), vec3(0.10, 0.29, 0.51), defunct);

    cobalt = mix(cobalt, vec3(0.47, 0.34, 0.72), purple_amount);
    sky = mix(sky, vec3(0.69, 0.54, 0.87), purple_amount);
    cyan = mix(cyan, vec3(0.86, 0.74, 0.95), purple_amount);
    deep_blue = mix(deep_blue, vec3(0.34, 0.23, 0.58), purple_amount);

    cobalt = mix(cobalt, vec3(0.35, 0.17, 0.66), showdown_amount);
    sky = mix(sky, vec3(0.67, 0.40, 0.88), showdown_amount);
    cyan = mix(cyan, vec3(0.92, 0.61, 0.95), showdown_amount);
    deep_blue = mix(deep_blue, vec3(0.25, 0.10, 0.50), showdown_amount);

    float gradient_shift = sin(time * 0.055) * 0.035;
    float vertical = smoothstep(0.0, 1.0, uv.y + gradient_shift);
    vec3 result = mix(cobalt, sky, vertical);
    result = mix(result, cyan, smoothstep(0.42, 1.12, uv.y + uv.x * 0.18) * 0.42);

    vec2 spotlight_point = vec2((uv.x - 0.60) * aspect, uv.y - 0.46);
    float spotlight_radius = length(spotlight_point);
    float spotlight = 1.0 - smoothstep(0.08, 0.58, spotlight_radius);
    float pulse = 0.975 + mix(0.025, 0.045, strength) * sin(time * 0.82);
    result = mix(result, vec3(0.57, 0.93, 1.0), spotlight * mix(0.15, 0.09, defunct) * pulse);

    vec2 graphic_uv = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);
    if (animation_mode > 1.5) {
        vec2 arc_drift = vec2(sin(time * 0.025), cos(time * 0.021)) * 0.018;
        float ring = rambley_ring(graphic_uv, vec2(0.18, -0.03) + arc_drift, 0.42, 0.025);
        float upper_arc = rambley_arc(graphic_uv, vec2(-0.49, -0.30) - arc_drift, 0.52, 0.030, -0.4, 2.35);
        float lower_arc = rambley_arc(graphic_uv, vec2(0.56, 0.43) + arc_drift, 0.49, 0.022, -2.85, 0.25);
        result = mix(result, vec3(0.68, 0.95, 1.0), ring * 0.11 + upper_arc * 0.10);
        result = mix(result, deep_blue, lower_arc * 0.08);

  
    vec2 tail_point = graphic_uv - vec2(-0.43, 0.16);
    float tail_radius = length(tail_point);
    float tail_band = 1.0 - smoothstep(0.055, 0.070, abs(tail_radius - 0.31));
    float tail_angle = atan(tail_point.y, tail_point.x);
    float tail_crop = smoothstep(-1.20, -0.98, tail_angle)
        * (1.0 - smoothstep(1.00, 1.22, tail_angle));
    float stripes = 0.5 + 0.5 * sin(tail_angle * 13.0);
        result = mix(result, deep_blue,
            tail_band * tail_crop * smoothstep(0.42, 0.62, stripes) * 0.075);
    }

    float dots = rambley_halftone(uv, aspect);
    result = mix(result, deep_blue, dots * mix(0.18, 0.23, defunct));

    float vignette = 1.0 - smoothstep(0.30, 0.83, length(graphic_uv * vec2(0.76, 1.0)));
    result *= 0.88 + 0.12 * vignette;
    result *= pulse;
    result = clamp(result, 0.0, 1.0);
    return vec4(result, clamp(bg_alpha, 0.0, 1.0) * color.a);
}
