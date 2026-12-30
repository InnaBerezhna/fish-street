shader_type sky;
// The sky: two flat colours with one clean edge between them, and flat cream clouds. No dots and no gradients.
uniform vec3 top : source_color = vec3(0.094, 0.710, 0.643);
uniform vec3 low : source_color = vec3(0.749, 0.933, 0.902);
uniform vec3 cloud : source_color = vec3(1.0, 0.953, 0.851);
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);      // not used: a cloud has no line
uniform float clouds = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float blob(vec2 p) {                 // a few round puffs per cell make one cloud; every puff stays inside its cell, so no cloud is cut
	vec2 cell = floor(p);
	if (hash(cell + 21.0) < 0.45) {  // only some cells have a cloud
		return 1.0;
	}
	float best = 9.0;
	for (int i = 0; i < 4; i++) {
		vec2 c = cell + vec2(0.5) + (vec2(hash(cell + float(i)), hash(cell + float(i) + 9.0)) - 0.5) * vec2(0.44, 0.2);
		float r = 0.1 + 0.12 * hash(cell + float(i) + 3.0);
		best = min(best, length((p - c) * vec2(1.0, 1.9)) - r);
	}
	return best;
}

void sky() {
	float h = EYEDIR.y;
	float fh = max(fwidth(h), 0.0001);
	vec3 c = mix(low, top, smoothstep(0.2 - fh, 0.2 + fh, h));
	if (clouds > 0.0 && h > 0.0) {
		vec2 p = EYEDIR.xz / (h + 0.25) * 1.6 + vec2(TIME * 0.004, 0.0);
		float b = blob(p);
		float fb = clamp(fwidth(b), 0.0001, 0.05);                  // the clamp hides the jump at a cell's border
		c = mix(cloud, c, smoothstep(-fb, fb, b));
	}
	COLOR = c;
}
