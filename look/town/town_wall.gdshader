shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// Every wall of the town in one mesh, one flat sheet for each straight run of wall. UV is metres along the run
// and up it, UV2 is the run's length and height. A wall under a standable top wears the cream lip. The foot of
// a house front can wear a painted band with a stepped edge, like old plaster.
#include "res://look/town/town_core.gdshaderinc"
varying flat float foot;
varying flat vec3 wnrm;
varying float run_at;                               // world metres along the wall

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vcol = to_linear(COLOR.rgb);
	c0 = vec4(to_linear(CUSTOM0.rgb), CUSTOM0.a);    // the band's colour and its height in metres (0 for none)
	c1 = CUSTOM1;                                    // x: 1 gives the cream lip; y: pattern; z: a number of its own; w: which ends get an ink line (1 left, 2 right)
	foot = CUSTOM2.x;                                // the height of the ground the wall stands on
	run_at = abs(NORMAL.x) > 0.5 ? wpos.z : wpos.x;
	wnrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	float k = VIEWPORT_SIZE.y / 720.0;
	vec3 col = vcol;
	float mark = 0.0;
	float u = UV.x;
	float v = UV.y;
	float fu = max(fwidth(u), 0.000001);
	float fv = max(fwidth(v), 0.000001);

	if (c0.a > 0.0) {                                // the painted band at the foot, its top edge cut in steps
		float cell = floor((u + c1.z * 7.3) / 0.7);
		float top = c0.a + 0.36 * step(0.62, hash1(cell + c1.z * 13.0)) - 0.22 * step(0.78, hash1(cell * 1.7 + 5.0 + c1.z));
		float on = 1.0 - smoothstep(-fv, fv, v - top);
		col = mix(col, c0.rgb, on);
	}

	int pattern = int(c1.y + 0.5);
	if (pattern == 1) {                              // big stone blocks: the quay and the sea wall
		float a = run_at;
		vec2 g = vec2(a / 1.6, wpos.y / 0.8);
		vec2 fw = fwidth(g);
		g.x += 0.5 * mod(floor(g.y), 2.0);
		vec2 f = 0.5 - abs(fract(g) - 0.5);
		mark = 0.5 * max(line_px(f.x, fw.x, 0.6 * k), line_px(f.y, fw.y, 0.6 * k)) * smoothstep(5.0, 12.0, 1.0 / max(fw.x, fw.y));
	} else if (pattern == 2) {                       // upright planks: sheds, crates, stalls
		float a = run_at;
		float g = a / 0.34;
		float fw = fwidth(g);
		mark = 0.5 * line_px(0.5 - abs(fract(g) - 0.5), fw, 0.6 * k) * smoothstep(4.0, 9.0, 1.0 / fw);
	} else if (pattern == 3) {                       // a terrace wall: a darker foot, and blind arches where it is tall enough
		float a = run_at;
		float up = wpos.y - foot;                    // metres above the ground before the wall
		float tall = wpos.y + (UV2.y - v) - foot;
		vec3 dark = col * vec3(0.90, 0.88, 0.90);
		float fy = max(fwidth(up), 0.000001);
		col = mix(col, dark, 1.0 - smoothstep(0.55 - fy, 0.55 + fy, up));
		mark = max(mark, 0.5 * line_px(abs(up - 0.55), fy, 0.5 * k));
		if (tall > 4.6) {
			float period = 4.0;
			float cell = floor(a / period);
			float ax = (fract(a / period) - 0.5) * period;       // metres from the middle of this bay
			float room_l = u - ax;                               // where the bay's middle is, along this run
			int ends = int(c1.w + 0.5);
			bool fits = ((ends & 1) == 0 || room_l > 1.6) && ((ends & 2) == 0 || UV2.x - room_l > 1.6);
			if (fits && hash1(cell * 3.1 + foot) > 0.3) {
				float r = 1.15;
				float rise = min(tall - 2.6, 2.4);               // the height of the straight part
				float sd = up < rise ? abs(ax) - r : length(vec2(ax, up - rise)) - r;      // below 0 inside the arch
				sd = up < 0.55 ? 1.0 : sd;
				float fs = clamp(fwidth(sd), 0.000001, 0.05);
				col = mix(col, dark, 1.0 - smoothstep(-fs, fs, sd));
				mark = max(mark, 0.6 * line_px(abs(sd), fs, 0.6 * k));
			}
		}
	}

	float d = UV2.y - v;                             // metres below the top of the wall
	if (c1.x > 0.5) {
		float on = 1.0 - smoothstep(cap - fv, cap + fv, d);
		col = mix(col, cream, on);
		mark = max(mark * (1.0 - on), 0.75 * line_px(abs(d - cap), fv, 0.6 * k));
	}
	// The ink on the wall's own edges. Each face draws half of a line; where the face round the corner is turned
	// away from the camera this face draws the whole line, so every line in the town has one weight.
	int open = int(c1.w + 0.5);
	vec3 to_cam = CAMERA_POSITION_WORLD - wpos;
	vec3 right = cross(vec3(0.0, 1.0, 0.0), wnrm);
	float w1 = line * k;
	mark = max(mark, 1.0 - smoothstep(w1 - 0.5, w1 + 0.5, d / fv));
	mark = max(mark, 1.0 - smoothstep(2.0 * w1 - 0.5, 2.0 * w1 + 0.5, v / fv));
	if ((open & 1) != 0) {
		float wl = ((open & 4) != 0 && dot(-right, to_cam) <= 0.0) ? 2.0 * w1 : w1;
		mark = max(mark, 1.0 - smoothstep(wl - 0.5, wl + 0.5, u / fu));
	}
	if ((open & 2) != 0) {
		float wr = ((open & 8) != 0 && dot(right, to_cam) <= 0.0) ? 2.0 * w1 : w1;
		mark = max(mark, 1.0 - smoothstep(wr - 0.5, wr + 0.5, (UV2.x - u) / fu));
	}
	cream_on = c1.x > 0.5 ? 1.0 - smoothstep(cap - fv, cap + fv, d) : 0.0;
	ALBEDO = finish(col, mark);
}
