shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// Every flat top of the town in one mesh, one square a tile. Each tile knows what lies beside it (CUSTOM0):
// where the next tile is lower it gets the cream edge and an ink line, where the next tile is another house
// or another kind of ground it gets a thin ink seam, and where it is the same ground it gets nothing.
#include "res://look/town/town_core.gdshaderinc"

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vcol = to_linear(COLOR.rgb);
	c0 = CUSTOM0;                       // x: four edges (n, e, s, w), three bits each: 0 nothing, 1 seam, 2 drop with cream, 3 drop without, 4 the rim between two roofs
	c1 = CUSTOM1;                       // x: four corners (ne, se, sw, nw), one bit each; y: pattern; z: the pattern's colour mix
}

void fragment() {
	float k = VIEWPORT_SIZE.y / 720.0;
	vec3 col = vcol;
	float mark = 0.0;
	int e = int(c0.x + 0.5);
	int c = int(c1.x + 0.5);
	float dist[4] = float[4](UV.y, 1.0 - UV.x, 1.0 - UV.y, UV.x);
	float drop = 9.0;                   // metres to the nearest edge that drops and is standable
	float bare = 9.0;                   // metres to the nearest edge that drops without cream (rock, water)
	float seam = 9.0;
	float edge_ink = 0.0;               // the ink on an edge that drops: half a line, or the whole line where the wall below it is turned away
	vec3 to_cam = CAMERA_POSITION_WORLD - wpos;
	vec3 side[4] = vec3[4](vec3(0.0, 0.0, -1.0), vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0), vec3(-1.0, 0.0, 0.0));
	for (int i = 0; i < 4; i++) {
		int s = (e >> (3 * i)) & 7;
		if (s == 2 || s == 4) {
			drop = min(drop, dist[i]);
		} else if (s == 1) {
			seam = min(seam, dist[i]);
		} else if (s == 3) {
			bare = min(bare, dist[i]);
		}
		if (s >= 2) {
			float wide = line * k * (s != 4 && dot(side[i], to_cam) <= 0.0 ? 2.0 : 1.0);
			edge_ink = max(edge_ink, 1.0 - smoothstep(wide - 0.5, wide + 0.5, dist[i] / max(fwidth(dist[i]), 0.000001)));
		}
	}
	if ((c & 1) != 0) { drop = min(drop, max(dist[1], dist[0])); }
	if ((c & 2) != 0) { drop = min(drop, max(dist[1], dist[2])); }
	if ((c & 4) != 0) { drop = min(drop, max(dist[3], dist[2])); }
	if ((c & 8) != 0) { drop = min(drop, max(dist[3], dist[0])); }

	int pattern = int(c1.y + 0.5);
	if (pattern == 1) {                 // paving: big slabs, each row shifted, drawn with a thin pale line
		vec2 g = wpos.xz / vec2(2.0, 1.0);
		vec2 fw = fwidth(g);
		g.x += 0.37 * mod(floor(g.y), 3.0);
		vec2 f = 0.5 - abs(fract(g) - 0.5);
		float on = max(line_px(f.x, fw.x, 0.55 * k), line_px(f.y, fw.y, 0.55 * k)) * smoothstep(6.0, 14.0, 1.0 / max(fw.x, fw.y));
		col = mix(col, col * vec3(0.80, 0.78, 0.80), on);
	} else if (pattern == 2) {          // planks along x
		float g = wpos.z / 0.5;
		float fw = fwidth(g);
		mark = 0.55 * line_px(0.5 - abs(fract(g) - 0.5), fw, 0.6 * k) * smoothstep(4.0, 9.0, 1.0 / fw);
	} else if (pattern == 3) {          // planks along z
		float g = wpos.x / 0.5;
		float fw = fwidth(g);
		mark = 0.55 * line_px(0.5 - abs(fract(g) - 0.5), fw, 0.6 * k) * smoothstep(4.0, 9.0, 1.0 / fw);
	} else if (pattern == 5) {          // tin: close corrugations and two slanted gleams, so it reads as slick
		float g = wpos.x / 0.25;
		float fw = fwidth(g);
		mark = 0.45 * line_px(0.5 - abs(fract(g) - 0.5), fw, 0.5 * k) * smoothstep(3.0, 7.0, 1.0 / fw);
		float s = fract((wpos.x + wpos.z) / 2.6);
		col = mix(col, vec3(1.0), 0.75 * max(step(abs(s - 0.35), 0.07), step(abs(s - 0.52), 0.025)));
	} else if (pattern == 4) {          // wet sand: long pale licks of water, far apart
		vec2 g = wpos.xz / vec2(3.2, 0.9);
		g.x += 0.5 * mod(floor(g.y), 2.0) + 0.3 * sin(TIME * 0.5 + floor(g.y));
		vec2 f = fract(g) - 0.5;
		float on = step(abs(f.y), 0.09) * step(abs(f.x), 0.30) * step(0.45, hash1(floor(g.x) + 31.0 * floor(g.y)));
		col = mix(col, vec3(0.498, 0.878, 0.824), on * 0.55);
	}

	float fd = max(fwidth(drop), 0.000001);
	float on = 1.0 - smoothstep(cap - fd, cap + fd, drop);
	col = mix(col, cream, on);
	cream_on = on;
	mark = mark * (1.0 - on);
	mark = max(mark, 0.55 * line_px(abs(drop - cap), fd, 0.5 * k));              // the thin line inside the cream edge
	mark = max(mark, edge_ink);
	mark = max(mark, 0.8 * line_px(seam, max(fwidth(seam), 0.000001), 0.6 * k));
	ALBEDO = finish(col, mark);
}
