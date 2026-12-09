#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define PRECISION highp
#else
    #define PRECISION mediump
#endif

extern PRECISION vec2 plentiful;
extern PRECISION number dissolve;
extern PRECISION number time;
extern PRECISION vec4 texture_details;
extern PRECISION vec2 image_details;
extern bool shadow;
extern PRECISION vec4 burn_colour_1;
extern PRECISION vec4 burn_colour_2;

vec4 dissolve_mask(vec4 tex, vec2 uv)
{
    if (dissolve < 0.001) {
        return vec4(shadow ? vec3(0.0) : tex.rgb, shadow ? tex.a * 0.3 : tex.a);
    }

    float adjusted = (dissolve * dissolve * (3.0 - 2.0 * dissolve)) * 1.02 - 0.01;
    float t = time * 10.0 + 2003.0;
    vec2 pixel_uv = floor(uv * texture_details.ba) / max(texture_details.b, texture_details.a);
    vec2 p = (pixel_uv - 0.5) * 2.3 * max(texture_details.b, texture_details.a);
    vec2 f1 = p + 50.0 * vec2(sin(-t / 143.634), cos(-t / 99.4324));
    vec2 f2 = p + 50.0 * vec2(cos(t / 53.1532), cos(t / 61.4532));
    vec2 f3 = p + 50.0 * vec2(sin(-t / 87.53218), sin(-t / 49.0));
    float field = (1.0 + (
        cos(length(f1) / 19.483) +
        sin(length(f2) / 33.155) * cos(f2.y / 15.73) +
        cos(length(f3) / 27.193) * sin(f3.x / 21.92))) / 2.0;
    float res = 0.5 + 0.5 * cos(adjusted / 82.612 + (field - 0.5) * 3.14);
    vec2 border = max(pixel_uv - 0.8, vec2(0.0)) + max(0.2 - pixel_uv, vec2(0.0));
    res -= (border.x + border.y) * (5.0 + 5.0 * dissolve) * dissolve;

    if (tex.a > 0.01 && burn_colour_1.a > 0.01 && !shadow &&
        res < adjusted + 0.8 * (0.5 - abs(adjusted - 0.5)) && res > adjusted) {
        if (res < adjusted + 0.5 * (0.5 - abs(adjusted - 0.5))) {
            tex = burn_colour_1;
        } else if (burn_colour_2.a > 0.01) {
            tex = burn_colour_2;
        }
    }
    return vec4(shadow ? vec3(0.0) : tex.rgb,
        res > adjusted ? (shadow ? tex.a * 0.3 : tex.a) : 0.0);
}

float harvest_random(vec2 p)
{
    return fract(sin(dot(p, vec2(17.13, 71.37))) * 437.31);
}

vec4 effect(vec4 colour, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 tex = Texel(texture, texture_coords);
    vec2 uv = (texture_coords * image_details - texture_details.xy * texture_details.ba) / texture_details.ba;
    vec2 pixel = floor(uv * vec2(71.0, 95.0));

    // Enrich the fruit's own colours, while keeping the lettering and pale paper readable.
    float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
    float chroma = max(tex.r, max(tex.g, tex.b)) - min(tex.r, min(tex.g, tex.b));
    vec3 ripe = clamp(vec3(luma) + (tex.rgb - luma) * 1.38, 0.0, 1.0);
    float shimmer = 0.5 + 0.5 * sin(uv.x * 6.5 - uv.y * 5.0 + plentiful.y * 0.65 + plentiful.x * 0.5);
    vec3 tint = mix(vec3(0.72, 1.0, 0.51), vec3(1.0, 0.62, 0.76), shimmer);
    tex.rgb = mix(ripe, ripe * (0.91 + tint * 0.19), 0.65 * smoothstep(0.06, 0.48, chroma));
    tex.rgb = clamp(tex.rgb + 0.05 * chroma, 0.0, 1.0);

    // Small, independently twinkling gold stars within the illustrated area.
    vec2 cell = floor(pixel / 16.0);
    float seed = harvest_random(cell + 3.0);
    vec2 star_center = vec2(4.0) + floor(vec2(seed,
        harvest_random(cell + 11.0)) * 8.0);
    vec2 d = abs(mod(pixel, 16.0) - star_center);
    float pulse = smoothstep(0.2, 0.95, 0.5 + 0.5 * sin(plentiful.y * 2.1 + seed * 23.0));
    float arm = step(d.x, 0.0) * step(d.y, 2.0) + step(d.y, 0.0) * step(d.x, 2.0);
    float core = step(d.x + d.y, 1.0);
    float star = clamp(arm * 0.75 + core, 0.0, 1.0) * (0.32 + 0.68 * pulse);
    star *= step(0.52, seed) * step(0.22, uv.y) * step(uv.y, 0.80)
        * step(0.09, uv.x) * step(uv.x, 0.91);
    vec3 gold = mix(vec3(0.98, 0.70, 0.18), vec3(1.0, 0.98, 0.78), core);
    tex.rgb = mix(tex.rgb, gold, star * 0.92);

    return dissolve_mask(tex * colour, uv);
}

extern PRECISION vec2 mouse_screen_pos;
extern PRECISION float hovering;
extern PRECISION float screen_scale;

#ifdef VERTEX
vec4 position(mat4 transform_projection, vec4 vertex_position)
{
    if (hovering <= 0.0) return transform_projection * vertex_position;

    float mid_dist = length(vertex_position.xy - 0.5 * love_ScreenSize.xy) / length(love_ScreenSize.xy);
    vec2 mouse_offset = (vertex_position.xy - mouse_screen_pos.xy) / screen_scale;
    float scale = 0.2 * (-0.03 - 0.3 * max(0.0, 0.3 - mid_dist))
        * hovering * (length(mouse_offset) * length(mouse_offset)) / (2.0 - mid_dist);
    return transform_projection * vertex_position + vec4(0.0, 0.0, 0.0, scale);
}
#endif
