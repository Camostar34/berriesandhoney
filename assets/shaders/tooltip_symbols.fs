#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define PRECISION highp
#else
    #define PRECISION mediump
#endif

extern PRECISION vec2 tooltip_symbols;
extern PRECISION vec4 uie_details;
extern PRECISION float uie_scale;
extern PRECISION float uie_rot;
extern PRECISION float symbol_index;
extern Image symbol_sheet;

vec4 effect(vec4 colour, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 base = Texel(texture, texture_coords) * colour;
    vec2 panel_size = max(uie_details.zw, vec2(1.0));
    vec2 local_px = screen_coords - uie_details.xy
        - tooltip_symbols.y * vec2(7.0, 4.5);

    // Keep the pattern at a stable density as the tooltip and resolution scale.
    float cell_size = panel_size.x / 7.5;
    float row = floor(local_px.y / cell_size);
    vec2 cell_uv = fract(vec2(
        local_px.x / cell_size + mod(row, 2.0) * 0.5,
        local_px.y / cell_size
    ));

    // The sheet contains two 64x64 tiles: Hope first, Rambley second.
    vec2 sheet_uv = vec2((cell_uv.x + symbol_index) * 0.5, cell_uv.y);
    vec4 symbol = Texel(symbol_sheet, sheet_uv);

    // Do not brighten the panel's shadow pass. The panel mesh itself clips the
    // pattern to Balatro's existing rounded, pixellated tooltip corners.
    float fill_pass = smoothstep(0.45, 0.60, colour.a);
    float pattern_alpha = symbol.a * 0.10 * fill_pass;
    base.rgb = mix(base.rgb, vec3(1.0), pattern_alpha);

    // Keep Steamodded's generated UI uniforms active.
    float keep_uniforms = tooltip_symbols.x + uie_scale + uie_rot;
    if (keep_uniforms > 1.0e20) base.r += keep_uniforms;

    return base;
}
