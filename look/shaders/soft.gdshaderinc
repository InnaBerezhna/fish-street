// The soft body. A grid of 7 by 5 points lies in the animal's side plane (x forward, y up). The script moves the
// 35 points from its springs every frame, and this code bends every vertex of the body to follow them.
// lat[row * 7 + column] = (x, y, how much wider the body is there).
uniform vec3 lat[35];
uniform vec4 lat_rest = vec4(-0.5, 0.0, 1.0, 1.0);     // the grid at rest: left, bottom, length, height

vec3 soft_bend(vec3 p, inout vec3 n) {
	vec2 t = (p.xy - lat_rest.xy) / lat_rest.zw;
	vec2 tc = clamp(t, vec2(0.0), vec2(1.0));
	vec2 g = tc * vec2(6.0, 4.0);
	vec2 cf = min(floor(g), vec2(5.0, 3.0));
	ivec2 c = ivec2(cf);
	vec2 f = g - cf;
	vec3 p00 = lat[c.y * 7 + c.x];
	vec3 p10 = lat[c.y * 7 + c.x + 1];
	vec3 p01 = lat[(c.y + 1) * 7 + c.x];
	vec3 p11 = lat[(c.y + 1) * 7 + c.x + 1];
	vec3 d = mix(mix(p00, p10, f.x), mix(p01, p11, f.x), f.y);
	vec2 ex = mix(p10.xy - p00.xy, p11.xy - p01.xy, f.y) * 6.0 / lat_rest.z;   // where one metre forward at rest goes now
	vec2 ey = mix(p01.xy - p00.xy, p11.xy - p10.xy, f.x) * 4.0 / lat_rest.w;   // where one metre up at rest goes now
	vec2 over = (t - tc) * lat_rest.zw;                                        // a vertex outside the grid rides on its nearest cell
	mat2 j = mat2(ex, ey);
	float det = j[0][0] * j[1][1] - j[1][0] * j[0][1];
	if (abs(det) > 0.0001) {
		n = normalize(vec3(vec2(j[1][1] * n.x - j[0][1] * n.y, -j[1][0] * n.x + j[0][0] * n.y) / det, n.z / max(d.z, 0.05)));
	}
	return vec3(d.xy + ex * over.x + ey * over.y, p.z * d.z);
}
