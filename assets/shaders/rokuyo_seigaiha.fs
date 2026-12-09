// I'm tired. 
#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
    #define ROKUYO_PRECISION highp
#else
    #define ROKUYO_PRECISION mediump
#endif

extern ROKUYO_PRECISION float time;
extern ROKUYO_PRECISION float bg_alpha;
extern ROKUYO_PRECISION float animation_mode;
extern ROKUYO_PRECISION float phase_from;
extern ROKUYO_PRECISION float phase_to;
extern ROKUYO_PRECISION float phase_mix;
extern ROKUYO_PRECISION float petal_amount;


const float ROKUYO_SCALE = 5.5;       
const float ROKUYO_INK = 0.42;        
const float ROKUYO_FILL = 0.25;       
const float ROKUYO_NATIVE_MIX = 0.0; 
const float ROKUYO_PIXEL_SIZE = 4.0;  


float rokuyo_hash(vec2 p)
{
    vec3 q = fract(vec3(p.x, p.y, p.x) * 0.1031);
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}

vec3 rokuyo_phase_colour(float phase)
{
    if (phase < 1.5) return vec3(0.643, 0.341, 0.263); // Senshou: rust
    if (phase < 2.5) return vec3(0.663, 0.737, 0.675); // Tomobiki: sage
    if (phase < 3.5) return vec3(0.482, 0.439, 0.282); // Senbu: olive
    if (phase < 4.5) return vec3(0.620, 0.286, 0.220); // Shakku: terracotta
    if (phase < 5.5) return vec3(0.918, 0.804, 0.553); // Taian: ochre
    return vec3(0.340, 0.365, 0.310);                 // Butsumetsu: grey olive
}

vec3 rokuyo_accent_colour(float seed)
{
    if (seed < 0.25) return vec3(0.482, 0.439, 0.282);
    if (seed < 0.50) return vec3(0.643, 0.341, 0.263);
    if (seed < 0.75) return vec3(0.918, 0.804, 0.553);
    return vec3(0.663, 0.737, 0.675);
}

vec3 rokuyo_balatro_swirl(vec2 pixel_screen, vec2 resolution, vec3 paper, vec3 phase_colour)
{
    vec2 uv = (pixel_screen - 0.5 * resolution) / length(resolution);
    float radius = length(uv);
    float spin = time * 0.070 + 302.2;
    float angle = atan(uv.y, uv.x) + spin - 4.7 * radius;
    vec2 midpoint = (resolution / length(resolution)) * 0.5;
    uv = vec2(radius * cos(angle) + midpoint.x,
              radius * sin(angle) + midpoint.y) - midpoint;
    uv *= 27.0;

    float flow_time = time * 0.58;
    vec2 flow = vec2(uv.x + uv.y);
    for (int i = 0; i < 4; i++)
    {
        if (animation_mode > 1.5 || i < 2) {
            flow += uv + cos(length(uv));
            uv += 0.5 * vec2(
                cos(5.1123314 + 0.353 * flow.y + flow_time * 0.131121),
                sin(flow.x - 0.113 * flow_time)
            );
            uv -= cos(uv.x + uv.y) - sin(uv.x * 0.711 - uv.y);
        }
    }

    float paint = min(2.0, max(0.0, length(uv) * 0.050));
    float broad = 0.5 + 0.5 * sin(paint * 3.14159);
    float fine = pow(0.5 + 0.5 * sin(paint * 7.4 - time * 0.13), 5.0);
    vec3 pale_phase = mix(paper, phase_colour, 0.24);
    vec3 rich_phase = mix(paper, phase_colour, 0.44);
    vec3 swirl = mix(pale_phase, rich_phase, broad);
    return mix(swirl, phase_colour, fine * 0.10);
}

mat2 rokuyo_rotate(float angle)
{
    float sine = sin(angle);
    float cosine = cos(angle);
    return mat2(cosine, -sine, sine, cosine);
}

float rokuyo_petal(vec2 p)
{
    p.y += 0.04;
    float body = length(vec2(p.x * 1.72, p.y));
    float tip = max(0.0, p.y) * 0.18;
    return 1.0 - smoothstep(0.47, 0.54, body + tip);
}

float rokuyo_blossom(vec2 p)
{
    float flower = 0.0;
    for (int k = 0; k < 5; k++)
    {
        float angle = float(k) * 1.2566371;
        vec2 q = rokuyo_rotate(-angle) * p;
        q.y -= 0.31;
        flower = max(flower, rokuyo_petal(q * 1.34));
    }
    float centre = 1.0 - smoothstep(0.10, 0.15, length(p));
    return max(flower, centre);
}

vec3 rokuyo_sakura(vec3 base, vec2 uv, float aspect, float amount)
{
    float strength = clamp(amount, 0.0, 1.0);
    if (strength < 0.001) return base;
    float showdown = smoothstep(0.70, 1.0, strength);
    for (int i = 0; i < 16; i++)
    {
        if (animation_mode > 1.5 || i < 8) {
            float fi = float(i);
            float seed_a = rokuyo_hash(vec2(fi + 2.7, fi * 7.1 + 1.3));
            float seed_b = rokuyo_hash(vec2(fi * 3.9 + 8.4, fi + 21.6));
            float seed_c = rokuyo_hash(vec2(fi + 31.2, fi * 5.3 + 4.9));

            float speed = mix(0.040, 0.075, seed_b);
            float progress = fract(time * speed + seed_c);
            float y = mix(-0.10, 1.12, progress);
            float sway = sin(time * mix(0.32, 0.58, seed_c) + seed_a * 6.2831853)
                * mix(0.025, 0.055, seed_b) * mix(1.0, 1.65, showdown);
            float breeze = (progress - 0.5) * mix(-0.055, 0.055, seed_c) * (1.0 + showdown);
            float x = mix(0.02, 0.98, seed_a) + sway + breeze;

            vec2 local = vec2((uv.x - x) * aspect, uv.y - y);
            float size = mix(0.017, 0.032, seed_c);
            local /= size;
            float tumble = (seed_b - 0.5) * 1.8
                + time * mix(-0.24, 0.24, seed_a)
                + sin(time * 0.31 + seed_c * 9.0) * 0.28;
            local = rokuyo_rotate(tumble) * local;

            float shape = rokuyo_petal(local);
            if (seed_b >= 0.88 && strength >= 0.48) {
                shape = rokuyo_blossom(local * 0.82);
            }
            float presence = smoothstep(fi / 18.0, fi / 18.0 + 0.18, strength);
            float travel_fade = smoothstep(0.0, 0.08, progress)
                * (1.0 - smoothstep(0.88, 1.0, progress));
            float alpha = shape * presence * travel_fade * mix(0.58, 0.78, seed_a);

            vec3 dusty_pink = vec3(0.79, 0.45, 0.51);
            vec3 pale_pink = vec3(0.94, 0.67, 0.70);
            vec3 petal_colour = mix(dusty_pink, pale_pink, seed_c);
            base = mix(base, petal_colour, alpha);
        }
    }
    return base;
}

vec3 rokuyo_fans(vec2 p, vec3 paper, vec3 phase_colour, float aa)
{
    vec3 result = paper;
    float base_row = floor(p.y / 0.25);
    for (int j = 1; j <= 3; j++)
    {
        float row = base_row + float(j);
        float stagger = mod(row, 2.0) * 0.5;
        float column = floor(p.x - stagger);
        for (int i = -1; i <= 1; i++)
        {
            float col = column + float(i);
            vec2 center = vec2(col + stagger, row * 0.25);
            vec2 local = p - center;
            float r = length(local);
            float cover = (1.0 - smoothstep(0.52 - aa, 0.52 + aa, r))
                        * (1.0 - smoothstep(-aa, aa, local.y));
            float seed = rokuyo_hash(vec2(col, row));
            vec3 pigment = mix(rokuyo_accent_colour(seed), phase_colour, 0.92);
            vec3 face = mix(paper, pigment, ROKUYO_FILL * (0.75 + 0.25 * seed));
            face += (1.0 - clamp(r / 0.52, 0.0, 1.0)) * 0.006;
            float inner_d = min(abs(r - 0.13), min(abs(r - 0.26), abs(r - 0.39)));
            float outer_d = abs(r - 0.52);
            float inner_ink = 1.0 - smoothstep(0.0100 - aa, 0.0100 + aa, inner_d);
            float outer_ink = 1.0 - smoothstep(0.0200 - aa, 0.0200 + aa, outer_d);
            float ink = max(inner_ink, outer_ink);
            vec3 line_colour = mix(pigment, vec3(0.38, 0.39, 0.30), 0.04);
            face = mix(face, line_colour, ink * ROKUYO_INK);
            result = mix(result, face, cover);
        }
    }
    return result;
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec2 resolution = max(love_ScreenSize.xy, vec2(1.0));
    vec2 pixel_coords = (floor(screen_coords / ROKUYO_PIXEL_SIZE) + 0.5)
        * ROKUYO_PIXEL_SIZE;
    vec2 uv = pixel_coords / resolution;
    float aspect = resolution.x / resolution.y;
    float full = step(1.5, animation_mode);
    float transition = smoothstep(0.0, 1.0, clamp(phase_mix, 0.0, 1.0));
    vec3 phase_colour = mix(rokuyo_phase_colour(phase_from),
                            rokuyo_phase_colour(phase_to), transition);

    float wash = smoothstep(0.0, 1.0, uv.y * 0.8 + uv.x * 0.2);
    vec3 paper = mix(vec3(0.855, 0.827, 0.735), vec3(0.904, 0.878, 0.796), wash);
    paper = mix(paper, phase_colour, 0.13);
    vec2 centered = vec2((uv.x - 0.5) * aspect * 0.65, uv.y - 0.5);
    paper *= 1.0 - 0.025 * smoothstep(0.15, 0.85, length(centered));
   
    float grain = rokuyo_hash(floor(pixel_coords / ROKUYO_PIXEL_SIZE));
    paper += (grain - 0.5) * 0.009;
    paper += sin(uv.x * 2.0 - uv.y * 1.4 + time * 0.012) * 0.003 * full;

    vec3 swirl = rokuyo_balatro_swirl(pixel_coords, resolution, paper, phase_colour);
    paper = mix(paper, swirl, 0.22);

    vec2 p = vec2(uv.x * aspect, uv.y) * ROKUYO_SCALE;
  
    p += time * vec2(0.058, 0.020);
    float aa = max(ROKUYO_SCALE / resolution.y * 0.65, 0.0005);
    vec3 result = rokuyo_fans(p, paper, phase_colour, aa);
    result = rokuyo_sakura(result, uv, aspect, petal_amount);
    if (ROKUYO_NATIVE_MIX > 0.0)
        result = mix(result, Texel(texture, texture_coords).rgb,
                     clamp(ROKUYO_NATIVE_MIX, 0.0, 1.0));

   
    return vec4(clamp(result, 0.0, 1.0), clamp(bg_alpha, 0.0, 1.0) * color.a);
}
