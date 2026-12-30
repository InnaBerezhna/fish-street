// A character's surface: flat colour with no light on it at all. Second colours are painted shapes, never shade.
// It paints, in this order: a sock, colour patches, the teal crescent on the upper back edge, and a face.
// A shader file includes this and adds its own vertex() that fills lpos and lnrm (the mesh at rest).

uniform vec3 base : source_color = vec3(1.0);
uniform vec3 base2 : source_color = vec3(1.0);            // socks, and patches with pick 0
uniform vec3 base3 : source_color = vec3(1.0);            // patches with pick 1
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform vec3 lit_tint : source_color = vec3(1.0);         // the warm tint of the dusk, so a character sits in the evening
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);   // not used: a character carries no shade
uniform float freeze = 0.0;
uniform vec3 freeze_dark : source_color = vec3(0.26, 0.28, 0.50);
uniform vec3 freeze_light : source_color = vec3(0.80, 0.81, 0.94);
uniform float lift = 0.0;                                 // metres this piece counts as nearer than it is, so a head and its line lie over the body like a sticker
uniform float sock = -99.0;                               // below this height in the mesh's own space the colour is base2
uniform int blots = 0;                                    // patches: egg shapes in the mesh's own space, painted in order
uniform vec3 blot_at[8];
uniform vec3 blot_size[8];
uniform float blot_pick[8];                               // 0 paints base2, 1 paints base3, 2 paints base again (to cut a patch), 3 paints ink (a dog's nose)
uniform float rim = 0.0;                                  // how wide the teal crescent is (0 none, about 0.3 on a head)
uniform vec3 rim_colour : source_color = vec3(0.094, 0.710, 0.643);
uniform vec3 rim_dir = vec3(-0.55, 0.83, 0.0);            // the crescent sits where the mesh at rest faces this way: up and back

uniform int face = 0;                                     // 1 draws eyes, a nose and a mouth on a head whose front is +x
uniform vec3 eye_pos = vec3(0.2, 0.01, 0.17);             // the middle of the eye on the +z side, in the head's own space, a little under the surface; the other eye mirrors it
uniform float eye_r = 0.098;                              // the radius of the eye disc, in metres
uniform float eye_ring = 0.022;                           // the width of the ink ring round it
uniform vec3 eye_colour : source_color = vec3(1.0, 0.761, 0.102);
uniform vec2 pupil = vec2(0.5, 0.68);                    // half the pupil's width and height, as shares of the eye's radius
uniform vec2 gaze = vec2(0.0);                            // where the eyes look: x toward the animal's right, y up, each -1 to 1
uniform float cross_eyed = 0.22;                          // both pupils rest a little toward the nose
uniform float lid_top = 0.0;                              // 0 open, 1 shut: a coat-coloured lid that comes down
uniform float lid_low = 0.0;                              // 0 open, 1 up to the middle: the lower lid
uniform float lid_slant = 0.0;                            // plus slants the top lids down toward the nose (cross), minus the other way (sad)
uniform vec3 arc_colour : source_color = vec3(1.0, 0.953, 0.851);   // the colour of that line: cream on a dark coat, marigold when happy
uniform float eye_far = 0.0;                              // which eye is the far one: 1 the eye on the +z side, -1 the other, 0 neither
uniform float eye_narrow = 1.0;                           // how wide the far eye is drawn (1 round); under 0.36 it is not drawn at all
uniform float arc = 1.0;                                  // a shut eye is a curved line: 1 arches up, -1 hangs down
uniform vec2 nose = vec2(0.0, -0.075);                    // where the nose is on the front of the head, across and up, in metres
uniform float mouth = 0.0;                                // 0 shut, 1 wide open
uniform vec3 mouth_colour : source_color = vec3(0.949, 0.651, 0.608);
uniform vec3 tooth_colour : source_color = vec3(1.0, 0.953, 0.851);

instance uniform float keep : instance_index(0) = 0.0;    // 1 keeps this object in full colour during the freeze
instance uniform float flash : instance_index(1) = 0.0;   // 1 turns this object paper white for a hit frame
instance uniform float veil : instance_index(2) = 0.0;    // 1 leaves only a pattern of dots

varying vec3 lpos;
varying vec3 lnrm;

vec4 lifted(vec4 view, mat4 proj) {                       // where the point is on screen, with the depth of a point `lift` nearer
	vec4 clip = proj * view;
	if (lift > 0.0) {
		vec4 near = proj * (view + vec4(0.0, 0.0, lift, 0.0));
		clip.z = near.z / near.w * clip.w;
	}
	return clip;
}

float seg(vec2 p, vec2 a, vec2 b) {                       // the distance from p to the stroke from a to b
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

void fragment() {
	float k = VIEWPORT_SIZE.y / 720.0;
	if (veil > 0.0 && length(fract(FRAGCOORD.xy / (6.0 * k)) - 0.5) > mix(0.75, 0.3, veil)) {
		discard;
	}
	float fy = fwidth(lpos.y);
	vec3 col = mix(base2, base, smoothstep(sock - fy, sock + fy, lpos.y));

	for (int i = 0; i < blots; i++) {
		vec3 q = (lpos - blot_at[i]) / blot_size[i];
		float e = length(q) - 1.0;
		float fw = fwidth(e);
		vec3 paint = blot_pick[i] > 2.5 ? ink : (blot_pick[i] > 1.5 ? base : (blot_pick[i] > 0.5 ? base3 : base2));
		col = mix(paint, col, smoothstep(-fw, fw, e));
	}

	if (rim > 0.0) {                                       // the teal crescent hugs the outline where the form turns up and back
		float r = 1.0 - dot(normalize(NORMAL), normalize(VIEW));
		float along = dot(normalize(lnrm), normalize(rim_dir));
		float wide = rim * smoothstep(0.05, 0.7, along);
		float fw = clamp(fwidth(r), 0.00001, 0.03);        // the clamp keeps stray pixels off the middle of the form
		float on = smoothstep(1.0 - wide - fw, 1.0 - wide + fw, r) * step(0.02, wide);
		on = max(on, (1.0 - smoothstep(4.0, 6.0, (1.0 - r) / fw)) * smoothstep(0.3, 0.55, along));   // on a round form this number is twice the distance to the outline in pixels: never thinner than about two and a half
		col = mix(col, rim_colour, on);
	}

	if (face > 0) {
		float side = lpos.z >= 0.0 ? 1.0 : -1.0;
		float far = step(0.5, eye_far * side);
		float r_eye = eye_r * (1.0 - far * step(eye_narrow, 0.36));         // the far eye of a head seen from the side is not drawn
		if (r_eye > 0.004 && dot(vec3(lnrm.x, lnrm.y, abs(lnrm.z)), vec3(0.857, 0.0, 0.515)) > 0.25) {
			// The eye is a disc that always faces the viewer, as on a sticker: round from every side, and cut only by the head's outline.
			mat4 mv = VIEW_MATRIX * MODEL_MATRIX;
			vec2 up = normalize((mv * vec4(0.0, 1.0, 0.0, 0.0)).xy + vec2(0.0, 0.00001));
			vec2 right = vec2(up.y, -up.x);
			vec2 d2 = (mv * vec4(lpos - vec3(eye_pos.x, eye_pos.y, eye_pos.z * side), 0.0)).xy / length(mv[0].xyz);
			float nose_side = dot((mv * vec4(0.6, 0.0, -side, 0.0)).xy, right) >= 0.0 ? 1.0 : -1.0;
			vec2 q = vec2(dot(d2, right) * nose_side, dot(d2, up));  // across the eye toward the nose, and up the eye
			q.x /= mix(1.0, max(eye_narrow, 0.36), far);            // the far eye narrows as the head turns, so it stays inside the outline
			float disc = length(q) - r_eye;
			float y_top = mix(1.3, -1.05, lid_top) * r_eye - lid_slant * q.x;
			float y_low = mix(-1.3, 0.0, lid_low) * r_eye;
			float open = max(disc, max(q.y - y_top, y_low - q.y));  // below 0 inside the open part of the eye
			float e = min(0.02, fwidth(open) * 0.75);              // capped: at the rim of this branch the slope is not to be trusted
			float s = smoothstep(0.8, 0.95, lid_top);              // shut: one curved line
			if (disc < eye_ring + e && s < 1.0) {
				vec2 pc = vec2(cross_eyed - gaze.x * side * nose_side, gaze.y) * 0.4 * r_eye;
				vec2 pq = (q - pc) / (pupil * r_eye);
				float pd = (length(pq) - 1.0) * min(pupil.x, pupil.y) * r_eye;
				vec3 eye = mix(ink, eye_colour, smoothstep(-e, e, pd));
				col = mix(col, mix(eye, mix(ink, col, smoothstep(eye_ring - e, eye_ring + e, open)), smoothstep(-e, e, open)), 1.0 - s);
			}
			if (s > 0.0) {
				float big = r_eye * 1.15;
				vec2 c2 = vec2(0.0, -arc * big * 0.62);
				float ad = abs(length(q - c2) - big) - eye_ring * 0.55;
				ad = max(ad, -arc * (q.y - c2.y) + big * 0.45);
				float e2 = min(0.02, fwidth(ad) * 0.75);
				col = mix(col, arc_colour, s * (1.0 - smoothstep(-e2, e2, ad)));
			}
		}
		if (lnrm.x > 0.2) {                                     // the nose and the mouth, on the front of the head
			vec2 f = vec2(lpos.z, lpos.y) - nose;
			float e = min(0.01, fwidth(f.y) * 0.75);
			if (mouth > 0.02) {                                  // open: a pink shape ringed in ink, with two teeth
				vec2 half = vec2(0.014 + 0.07 * mouth * mouth, 0.012 + 0.05 * mouth);
				vec2 mc = vec2(0.0, -0.026 - half.y);
				vec2 dq = abs(f - mc) - half + min(half.x, half.y);
				float md = length(max(dq, 0.0)) + min(max(dq.x, dq.y), 0.0) - min(half.x, half.y);
				float teeth = min(seg(f, mc + vec2(-half.x * 0.6, half.y), mc + vec2(-half.x * 0.5, half.y * 0.35)), seg(f, mc + vec2(half.x * 0.6, half.y), mc + vec2(half.x * 0.5, half.y * 0.35))) - 0.011 * smoothstep(0.5, 1.0, mouth);
				vec3 inside = mix(tooth_colour, mouth_colour, smoothstep(-e, e, teeth));
				col = mix(inside, mix(ink, col, smoothstep(0.012 - e, 0.012 + e, md)), smoothstep(-e, e, md));
			}
			vec2 t = vec2(abs(f.x), f.y);                        // the nose: a small ink triangle with its point down
			float nd = max(t.y - 0.008, dot(t - vec2(0.0, -0.01), normalize(vec2(0.018, -0.02))));
			float lines = min(seg(f, vec2(0.0, -0.008), vec2(0.0, -0.02)), seg(t, vec2(0.0, -0.02), vec2(0.014, -0.03))) - 0.004;
			nd = min(nd, mouth > 0.02 ? 1.0 : lines);            // shut: a short stroke down and two out
			col = mix(ink, col, smoothstep(-e, e, nd));
		}
	}

	float fz = freeze * (1.0 - keep);
	if (fz > 0.0) {
		float lum = dot(col, vec3(0.3, 0.55, 0.15));
		col = mix(col, mix(freeze_dark, freeze_light, smoothstep(0.05, 0.75, lum)), fz);
	}
	ALBEDO = mix(col * lit_tint, vec3(1.0, 0.95, 0.85), flash);
}
