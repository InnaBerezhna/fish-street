// The heart of look two, shared by every lit surface: flat colour in two flat tones with one clean edge between
// them, ink lines on the edges of boxes, simple ink patterns, the dusk tint and the fight freeze. No dots. A shader file includes this and adds its own vertex() that fills the four varyings.

uniform vec3 base : source_color = vec3(1.0);
uniform vec3 base2 : source_color = vec3(1.0);            // the second colour of a pattern (stripes)
uniform vec3 base3 : source_color = vec3(1.0);            // a third colour, for blots
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);   // multiplied in where the light does not reach
uniform vec3 lit_tint : source_color = vec3(1.0);          // multiplied in where it does (warm at dusk)
uniform float rim = 0.0;                                   // 1 gives a bright edge where the surface faces up and away
uniform vec3 rim_colour : source_color = vec3(0.094, 0.710, 0.643);
uniform float glow = 0.0;                                  // 1 ignores the shade: lit windows, sparks, marks
uniform int edges = 0;                                     // ink on the mesh's own edges: 0 none, 1 unit box, 2 unit cylinder, 3 the border of UV
uniform float edge_px = 1.25;
uniform int pattern = 0;                                   // 0 none, 1 stripes, 2 blocks, 3 planks, 4 roof tiles, 5 paving
uniform vec2 pattern_size = vec2(1.0, 0.5);                // metres (stripes: how many bands)
uniform float pattern_ink = 0.6;                           // how dark the pattern lines are, 0 to 1
uniform float freeze = 0.0;                                // 1 turns the world blue-violet (the fight freeze)
uniform vec3 freeze_dark : source_color = vec3(0.26, 0.28, 0.50);
uniform vec3 freeze_light : source_color = vec3(0.80, 0.81, 0.94);
uniform int blots = 0;                                     // patches of a second colour: egg shapes in the mesh's own space
uniform vec3 blot_at[8];
uniform vec3 blot_size[8];
uniform float blot_pick[8];                                // 0 paints base2, 1 paints base3
uniform float cap = 0.0;                                   // metres of cream along the top edge of a box or a cylinder: "a cat can stand here"
uniform vec3 cap_colour : source_color = vec3(1.0, 0.953, 0.851);
uniform float cap_pale = 0.0;                              // 1 keeps the cream edge pale in shade and at dusk (the town switches it on)
instance uniform float keep : instance_index(0) = 0.0;     // 1 keeps this object in full colour during the freeze
instance uniform float flash : instance_index(1) = 0.0;    // 1 turns this object paper white for a hit frame

varying vec3 lpos;
varying vec3 lnrm;
varying vec3 wpos;
varying vec3 wnrm;
varying flat vec3 scl;                                     // the size of the node, so widths can be given in metres
varying float cream_on;                                    // how much of this pixel is the cream edge

float line_px(float dist, float fw, float width) {         // 1 on a line `width` pixels wide, 0 off it
	return 1.0 - smoothstep(width - 0.5, width + 0.5, dist / max(fw, 0.000001));
}

void fragment() {
	vec3 col = base;
	float k = VIEWPORT_SIZE.y / 720.0;
	float mark = 0.0;                                      // how much ink this pixel gets
	cream_on = 0.0;

	if (pattern > 0) {
		vec3 an = abs(wnrm);
		vec2 p = wpos.xz;                                  // flat ground: the pattern lies along x and z
		if (an.y < 0.99) {                                 // a wall or a slope: across the surface, and up it
			vec3 n = normalize(wnrm);
			vec3 u = normalize(cross(vec3(0.0, 1.0, 0.0), n));
			p = vec2(dot(wpos, u), dot(wpos, cross(n, u)));
		}
		float w = 0.7 * k;
		if (pattern == 1) {                                // stripes across the mesh (UV.x for cloth, local x for boxes)
			float u = edges == 3 ? UV.x : lpos.x + 0.5;
			col = mix(base, base2, step(0.5, fract(u * pattern_size.x * 0.5)));
		} else if (pattern == 2) {                         // stone blocks, every second row shifted by half
			vec2 g = p / pattern_size;
			vec2 fw = fwidth(g);
			g.x += 0.5 * mod(floor(g.y), 2.0);
			vec2 f = 0.5 - abs(fract(g) - 0.5);
			mark = max(line_px(f.x, fw.x, w), line_px(f.y, fw.y, w)) * smoothstep(5.0, 12.0, 1.0 / max(fw.x, fw.y));
		} else if (pattern == 3) {                         // planks: lines one way only
			float g = (an.y > 0.5 ? p.y : p.x) / pattern_size.x;
			float fw = fwidth(g);
			mark = line_px(0.5 - abs(fract(g) - 0.5), fw, w) * smoothstep(4.0, 9.0, 1.0 / fw);
		} else if (pattern == 4) {                         // roof tiles: rows of scallops
			vec2 g = p / pattern_size;
			vec2 fw = fwidth(g);
			g.x += 0.5 * mod(floor(g.y), 2.0);
			vec2 c = fract(g) - vec2(0.5, 0.0);
			float arc = abs(length(c * vec2(1.0, 1.0)) - 0.5);
			mark = line_px(arc, max(fw.x, fw.y), w) * step(c.y, 0.5) * smoothstep(5.0, 12.0, 1.0 / max(fw.x, fw.y));
			col = mix(base, base2, step(0.5, fract(floor(g.y) * 0.5 + floor(g.x) * 0.25)) * 0.35);
		} else if (pattern == 5) {                         // paving: big slabs, every second row shifted by a third
			vec2 g = p / pattern_size;
			vec2 fw = fwidth(g);
			g.x += 0.37 * mod(floor(g.y), 3.0);
			vec2 f = 0.5 - abs(fract(g) - 0.5);
			mark = max(line_px(f.x, fw.x, w), line_px(f.y, fw.y, w)) * smoothstep(5.0, 12.0, 1.0 / max(fw.x, fw.y));
		}
		mark *= pattern_ink;
	}

	for (int i = 0; i < blots; i++) {                     // a cat's cream chest, a tabby's stripes, a hound's saddle
		vec3 q = (lpos - blot_at[i]) / blot_size[i];
		float e = dot(q, q);
		float fw = fwidth(e);
		col = mix(col, blot_pick[i] > 0.5 ? base3 : base2, 1.0 - smoothstep(1.0 - fw, 1.0 + fw, e));
	}

	if (cap > 0.0) {                                       // the cream top edge: a band round the top face and a lip down the sides
		float d = 99.0;
		float side = 0.0;
		if (lnrm.y > 0.5) {
			d = edges == 2 ? (0.5 - length(lpos.xz)) * scl.x : min((0.5 - abs(lpos.x)) * scl.x, (0.5 - abs(lpos.z)) * scl.z);
		} else if (abs(lnrm.y) < 0.5) {
			d = (0.5 - lpos.y) * scl.y;
			side = 1.0;
		}
		float fw = max(fwidth(d), 0.000001);
		float on = 1.0 - smoothstep(cap - fw, cap + fw, d);
		col = mix(col, cap_colour, on);
		cream_on = on;
		mark = max(mark * (1.0 - on), side * line_px(abs(d - cap), fw, 0.6 * k));      // a thin ink line under the lip, so it shows on a cream wall too
	}

	if (edges == 1) {                                      // a unit box: ink along its twelve edges
		vec3 an = abs(lnrm);
		vec3 d = (0.5 - abs(lpos)) / max(fwidth(lpos), vec3(0.000001));
		float e = an.x > 0.5 ? min(d.y, d.z) : (an.y > 0.5 ? min(d.x, d.z) : min(d.x, d.y));
		mark = max(mark, 1.0 - smoothstep(edge_px * k - 0.5, edge_px * k + 0.5, e));
	} else if (edges == 2) {                               // a unit cylinder: ink around its two rims
		float r = length(lpos.xz);
		float e = abs(lnrm.y) > 0.5 ? (0.5 - r) / max(fwidth(r), 0.000001) : (0.5 - abs(lpos.y)) / max(fwidth(lpos.y), 0.000001);
		mark = max(mark, 1.0 - smoothstep(edge_px * k - 0.5, edge_px * k + 0.5, e));
	} else if (edges == 3) {                               // a sheet: ink around the border of its UV square
		vec2 d = (0.5 - abs(UV - 0.5)) / max(fwidth(UV), vec2(0.000001));
		mark = max(mark, 1.0 - smoothstep(edge_px * k * 2.0 - 0.5, edge_px * k * 2.0 + 0.5, min(d.x, d.y)));
	}

	float f = freeze * (1.0 - keep);
	if (f > 0.0) {
		float lum = dot(col, vec3(0.3, 0.55, 0.15));
		col = mix(col, mix(freeze_dark, freeze_light, smoothstep(0.05, 0.75, lum)), f);
	}
	col = mix(col, ink, mark);
	col = mix(col, vec3(1.0, 0.95, 0.85), flash);
	ALBEDO = col;
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	EMISSION = rim_colour * step(0.62, 1.0 - dot(NORMAL, VIEW)) * step(0.2, up.y) * rim * (1.0 - f);
}

void light() {
	// Two flat tones. A surface is lit when it faces the sun and the sun reaches it; each test is cut at one
	// value, and the cut is one pixel wide, so the edge of a shade or of a cast shadow is a clean line.
	float facing = dot(NORMAL, LIGHT);
	float fn = clamp(fwidth(facing), 0.0005, 0.2);
	float fa = clamp(fwidth(ATTENUATION), 0.002, 0.5);
	float lit = smoothstep(0.2 - fn, 0.2 + fn, facing) * smoothstep(0.5 - fa, 0.5 + fa, ATTENUATION);
	vec3 two = mix(mix(shade, vec3(0.76, 0.78, 0.92), cream_on * cap_pale), lit_tint, lit);
	DIFFUSE_LIGHT += mix(two, vec3(1.0), max(glow, flash));
}
