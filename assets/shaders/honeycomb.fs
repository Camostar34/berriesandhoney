// Berries & Honey: Honeycomb Iridescence mod badge shader
// Steamodded 26.829.0+ (requires `badge_shader` support)
// UI shader: no textures, masks, or generated image assets required.

#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define BH_PRECISION highp
#else
    #define BH_PRECISION mediump
#endif

// Steamodded's UI shader renderer sends all four of these values.
extern BH_PRECISION vec2 honeycomb;     // x = slower time, y = seconds
extern BH_PRECISION vec4 uie_details;   // x, y, width, height in pixels
extern BH_PRECISION float uie_scale;
extern BH_PRECISION float uie_rot;

// Returns local coordinates inside the nearest flat-topped regular hexagon.
// The two offset rectangular lattices form a proper hexagonal tiling.
vec2 honeycomb_cell(vec2 p)
{
    const float SQRT3 = 1.73205080757;
    vec2 spacing = vec2(3.0, SQRT3);
    vec2 a = mod(p, spacing) - 0.5 * spacing;
    vec2 b = mod(p - 0.5 * spacing, spacing) - 0.5 * spacing;
    return dot(a, a) < dot(b, b) ? a : b;
}

// Signed distance to a unit-radius flat-topped hexagon's edges.
// A value of ~0 means we are directly on a honeycomb boundary.
float honeycomb_edge_distance(vec2 p)
{
    p = abs(p);
    return max(p.y, 0.866025404 * p.x + 0.5 * p.y) - 0.866025404;
}

vec4 effect(vec4 colour, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 tex = Texel(texture, texture_coords);

    // The badge's UI rectangle is the coordinate system, not the atlas UV.
    vec2 badge_size = max(uie_details.zw, vec2(1.0));
    vec2 local_px = screen_coords - uie_details.xy;
    vec2 uv = local_px / badge_size;
    float t = honeycomb.y;

    // Tiny compensation for UI animations and scale, without changing cell shape.
    float co = cos(uie_rot);
    float si = sin(uie_rot);
    vec2 centered_px = local_px - 0.5 * badge_size;
    vec2 rotated_px = vec2(
        co * centered_px.x - si * centered_px.y,
        si * centered_px.x + co * centered_px.y
    );

    // Use broad cells so the honeycomb reads clearly at the badge's small size.
    // Scale from height, not width, so stretched badges keep round hexagons.
    float tile_units = 4.4 / max(uie_scale, 0.7);

    // Move the honeycomb down and right while leaving the colour gradient still.
    vec2 diagonal_scroll = vec2(t * 0.24, t * 0.14);
    vec2 lattice_p = rotated_px * tile_units / badge_size.y - diagonal_scroll;
    vec2 cell = honeycomb_cell(lattice_p);
    float edge_distance = honeycomb_edge_distance(cell);

    // Match Sticky Deck's warm frosting-like range: a broad cream-to-orange
    // gradient with honey colour moving gently through it.
    vec3 cream = vec3(1.00, 0.91, 0.62);
    vec3 pale_honey = vec3(1.00, 0.73, 0.31);
    vec3 orange = vec3(0.96, 0.43, 0.075);
    vec3 caramel = vec3(0.68, 0.25, 0.035);
    float gradient = smoothstep(-0.08, 1.08, uv.y + uv.x * 0.22);
    float swirl = 0.5 + 0.5 * sin(
        uv.x * 5.0 + uv.y * 4.2 - t * 0.22
        + 0.28 * sin(uv.y * 7.2 + t * 0.15)
    );
    vec3 body = mix(cream, orange, 0.24 + gradient * 0.70);
    body = mix(body, mix(pale_honey, cream, swirl), 0.22);

    // Warm-gold hexagon edges, broad enough to read at small UI sizes.
    float line = 1.0 - smoothstep(0.055, 0.21, abs(edge_distance));
    float interior = 1.0 - smoothstep(0.28, 0.80, abs(edge_distance));
    body = mix(body, pale_honey, interior * 0.10);

    // One diagonal shimmer every ~8 seconds, across outlines and slightly
    // across the inner surfaces. The stripe starts and ends off the badge.
    float sweep_center = fract(t * 0.125) * 1.65 - 0.35;
    float sweep_axis = uv.x + uv.y * 0.22;
    float shimmer = exp(-pow((sweep_axis - sweep_center) * 17.0, 2.0));

    vec3 gold = mix(
        caramel,
        vec3(1.0, 0.77, 0.25),
        0.25 + 0.75 * shimmer
    );
    vec3 final_rgb = mix(body, gold, line * (0.56 + 0.30 * shimmer));
    final_rgb += shimmer * vec3(0.10, 0.060, 0.010) * (0.16 + 0.84 * line);

    // Keep the badge's existing rounded corners, emboss and opacity.
    // badge_colour = FFFFFF is recommended in mod.json.
    final_rgb = clamp(final_rgb, 0.0, 1.0);
    return vec4(final_rgb, tex.a * colour.a);
}
