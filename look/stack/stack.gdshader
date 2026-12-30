shader_type spatial;
// Draws one pile of slices as a smooth solid toy with flat colours and one ink line.
// The slices are the layers of a 3D texture. Each texel holds distances, not a picture:
// r is the distance to the solid, the other channels are the distances to the painted colours.
// One box is drawn. For every pixel the shader walks the view ray through the slices and blends
// between neighbouring slices, which is what removes the steps. The lean, the twist and the squash
// move each slice before it is read.
render_mode unshaded, blend_mix, depth_draw_always, cull_back, shadows_disabled;

uniform sampler3D field_a : filter_linear, repeat_disable;   // r solid, g b a paints 1 to 3
uniform sampler3D field_b : filter_linear, repeat_disable;   // paints 4 to 7
uniform vec3 lo;                 // the box the slices fill, in the pile's own space
uniform vec3 hi;
uniform vec3 reach_lo;           // the box that is drawn: larger, so the pile has room to lean and stretch
uniform vec3 reach_hi;
uniform float tall = 1.0;        // the pile's height
uniform float margin = 0.08;     // empty space kept round the solid inside the slices
uniform float slices = 40.0;
uniform vec4 pal[8] : source_color;
uniform int paints = 3;
uniform vec4 ink : source_color = vec4(0.082, 0.102, 0.188, 1.0);
// The outline is the animals' line (look/shaders/hull_core.gdshaderinc), so a thing beside an animal wears the same:
uniform float line_px = 2.5;                 // pixels wide on a 720 pixel tall screen, at any distance,
uniform float line_tall = 0.9;               // and never thinner than 2.1 percent of an animal this tall, in metres
uniform vec4 pal_up[8] : source_color;       // the same colours on faces that look up: lighter, except ink
uniform float lid = 0.0;                     // 1 when pal_up differs from pal
uniform float edge = 0.03;                   // the rounding of the pile's edges, which sets how wide the lid's border is
uniform float hung = 0.0;                    // 1 for a thing that hangs: its top is held and its foot swings
uniform float raw = 0.0;                     // 1 shows the slices unblended, to see what the blend does

// The look kit's dusk tint and fight freeze (look.gd sets these on every material it knows; see Stack._join):
uniform vec3 lit_tint : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);    // not used here: the pile is flat colour
uniform float freeze = 0.0;                                    // 1 turns the world blue-violet
uniform vec3 freeze_dark : source_color = vec3(0.26, 0.28, 0.50);
uniform vec3 freeze_light : source_color = vec3(0.80, 0.81, 0.94);
instance uniform float keep = 0.0;                             // 1 keeps this pile in full colour during the freeze

instance uniform vec4 lean = vec4(0.0);                  // how far the top has moved: first swing x z, second swing x z
instance uniform vec4 pose = vec4(0.0, 0.0, 1.0, 0.0);   // turn at the foot, turn at the top, squash, flash

varying vec3 v_pos;
varying vec3 v_cam;

void vertex() {
	v_pos = VERTEX;
	v_cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

// From a point in the leaning, twisted, squashed pile back to the same point in the still slices.
vec3 to_slice(vec3 p) {
	float s = pose.z;
	float y = p.y / s;
	float v = clamp(y / tall, 0.0, 1.0);
	v = mix(v, 1.0 - v, hung);
	vec2 xz = p.xz - lean.xy * v * v - lean.zw * 4.0 * v * v * (1.0 - v);
	float a = mix(pose.x, pose.y, v);
	float c = cos(a);
	float n = sin(a);
	xz = vec2(c * xz.x - n * xz.y, n * xz.x + c * xz.y) * sqrt(s);
	return vec3(xz.x, y, xz.y);
}

vec3 uvw_of(vec3 q) {
	vec3 u = (q - lo) / (hi - lo);
	if (raw > 0.5) {
		u.y = (floor(u.y * slices) + 0.5) / slices;
	}
	return u.xzy;
}

float solid(vec3 p) {
	vec3 q = to_slice(p);
	vec3 e = max(lo - q, q - hi);
	return texture(field_a, uvw_of(q)).r + length(max(e, vec3(0.0)));
}

vec3 colour_at(vec3 p, float px, vec3 rd) {
	vec3 u = uvw_of(to_slice(p));
	vec4 a = texture(field_a, u);
	vec4 b = vec4(1.0);
	if (paints > 3) {
		b = texture(field_b, u);
	}
	// how much of each painted colour covers this pixel
	vec4 ca = clamp(0.5 - a / px, 0.0, 1.0);
	vec4 cb = clamp(0.5 - b / px, 0.0, 1.0);
	vec3 c = pal[0].rgb;
	c = mix(c, pal[1].rgb, ca.g);
	c = mix(c, pal[2].rgb, ca.b);
	c = mix(c, pal[3].rgb, ca.a);
	c = mix(c, pal[4].rgb, cb.r);
	c = mix(c, pal[5].rgb, cb.g);
	c = mix(c, pal[6].rgb, cb.b);
	c = mix(c, pal[7].rgb, cb.a);
	if (lid > 0.5) {
		float h = 0.6 * (hi.y - lo.y) / slices;
		float up = (solid(p + vec3(0.0, h, 0.0)) - solid(p - vec3(0.0, h, 0.0))) / (2.0 * h);
		up = clamp(0.5 + (up - 0.7) * 1.4 * edge / px, 0.0, 1.0);
		if (up > 0.0) {
			vec3 t = pal_up[0].rgb;
			t = mix(t, pal_up[1].rgb, ca.g);
			t = mix(t, pal_up[2].rgb, ca.b);
			t = mix(t, pal_up[3].rgb, ca.a);
			t = mix(t, pal_up[4].rgb, cb.r);
			t = mix(t, pal_up[5].rgb, cb.g);
			t = mix(t, pal_up[6].rgb, cb.b);
			t = mix(t, pal_up[7].rgb, cb.a);
			c = mix(c, t, up);
		}
	}
	// A flat face seen almost edge-on is only a sliver between its two lines. It joins them into one line,
	// and opens into a face as it turns toward the camera.
	float g = 0.6 * (hi.y - lo.y) / slices;
	vec3 n = vec3(solid(p + vec3(g, 0.0, 0.0)) - solid(p - vec3(g, 0.0, 0.0)),
			solid(p + vec3(0.0, g, 0.0)) - solid(p - vec3(0.0, g, 0.0)),
			solid(p + vec3(0.0, 0.0, g)) - solid(p - vec3(0.0, 0.0, g)));
	float steep = length(n) / g;             // 2 on a clean face, less in a crease, where the direction means nothing
	float graze = abs(dot(n, rd)) / max(length(n), 1e-6);
	c = mix(c, ink.rgb, (1.0 - smoothstep(0.035, 0.065, graze)) * smoothstep(1.2, 1.7, steep));
	return mix(c, vec3(1.0, 0.953, 0.851), pose.w);
}

// Lays one thing the ray met under what it has met so far: the solid, its line, or both at an edge.
// `fade` is 1 for the outline. A line inside the outline, where one part passes in front of another,
// fades in with the gap between the two parts, so it tapers where they meet and never breaks up.
void lay(float d_min, vec3 at_surface, vec3 rd, float t_ink, float t_surface, float w, float px, float fade,
		inout vec3 acc, inout float cover, inout float t_first) {
	float body = clamp(0.5 - d_min / px, 0.0, 1.0);
	float line = mix(body, clamp(0.5 + (w - d_min) / px, 0.0, 1.0), fade);
	vec3 c = (line - body) * ink.rgb;
	if (body > 0.0) {
		c += body * colour_at(at_surface, px, rd);
	}
	if (t_first < 0.0 && line > 0.3) {
		// the line is pulled toward the camera so the ground under a pile does not swallow its lower half
		t_first = body > 0.5 ? t_surface : t_ink - 2.2 * w;
	}
	acc += (1.0 - cover) * c;
	cover += (1.0 - cover) * line;
}

void fragment() {
	vec3 ro = v_cam;
	vec3 rd = normalize(v_pos - v_cam);
	vec3 inv = 1.0 / (rd + step(abs(rd), vec3(1e-6)) * 2e-6);
	vec3 ta = (reach_lo - ro) * inv;
	vec3 tb = (reach_hi - ro) * inv;
	vec3 t_in = min(ta, tb);
	vec3 t_out = max(ta, tb);
	float t = max(max(t_in.x, t_in.y), max(t_in.z, 0.0));
	float t_end = min(t_out.x, min(t_out.y, t_out.z));

	// the size of one pixel at the pile, and the line's width
	float cs = -normalize(VERTEX).z;
	float px = 0.5 * (t + t_end) * 2.0 * cs * cs / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);   // the y scale is negative on some drivers
	float w = min(max(line_px * VIEWPORT_SIZE.y / 720.0 * px, 0.021 * line_tall), margin * 0.7);

	vec3 acc = vec3(0.0);
	float cover = 0.0;
	float t_first = -1.0;
	bool near = false;          // the ray is within a line's width of the solid
	bool left = false;          // it was, and has moved away without going in
	float d_min = 1e9;
	float t_min = t;
	float t_surface = -1.0;
	float d_prev = 1e9;
	float t_prev = t;
	float d_far = 0.0;
	for (int i = 0; i < 128; i++) {
		float d = solid(ro + rd * t);
		if (d < w + 0.5 * px) {
			if (!near) {
				if (left) {
					// it passed one part and now meets another: a line inside the outline
					float ts = t_surface < 0.0 ? t_min : t_surface;
					lay(d_min, ro + rd * ts, rd, t_min, ts, w, px, clamp((d_far - w - 0.5 * px) / px, 0.0, 1.0), acc, cover, t_first);
					left = false;
					if (cover > 0.995) {
						break;
					}
				}
				near = true;
				d_min = 1e9;
				t_surface = -1.0;
			}
			if (d < d_min) {
				d_min = d;
				t_min = t;
			}
			if (d < 0.0 && t_surface < 0.0) {
				t_surface = mix(t_prev, t, clamp(d_prev / (d_prev - d), 0.0, 1.0));
			}
			if (d < -0.5 * px) {
				break;
			}
		} else if (near) {
			near = false;
			left = true;
			d_far = d;
		} else if (left) {
			d_far = max(d_far, d);
		}
		d_prev = d;
		t_prev = t;
		t += max(abs(d) * 0.8, px * 0.3);
		if (t > t_end) {
			break;
		}
	}
	if (near || left) {
		// it ended inside the solid, or it passed the solid and met nothing more: the outline
		float ts = t_surface < 0.0 ? t_min : t_surface;
		lay(d_min, ro + rd * ts, rd, t_min, ts, w, px, 1.0, acc, cover, t_first);
	}

	if (cover < 0.004) {
		discard;
	}
	vec3 col = acc / cover;
	float fz = freeze * (1.0 - keep);
	if (fz > 0.0) {
		col = mix(col, mix(freeze_dark, freeze_light, smoothstep(0.05, 0.75, dot(col, vec3(0.3, 0.55, 0.15)))), fz);
	}
	ALBEDO = col * lit_tint;
	ALPHA = cover;
	vec4 clip = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(ro + rd * max(t_first, 0.0), 1.0)));
	DEPTH = clip.z / clip.w;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	DEPTH = DEPTH * 0.5 + 0.5;     // OpenGL, the fallback of an old driver, counts depth from -1 to 1
#endif
}
