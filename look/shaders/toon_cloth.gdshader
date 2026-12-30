shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
// A sheet of cloth, drawn on both sides: awnings, washing, pennants, sails, mats. The sheet is a grid of 7 by 5
// points lying flat (x across, z away from its fixed edge). It sags, moves in the wind and dips where something lands.
#include "res://look/shaders/toon_core.gdshaderinc"

uniform int pin = 0;               // what is held still: 0 the edge at v = 0, 1 both ends in u, 2 the four corners, 3 all four edges, 4 the edge at u = 0 (a flag)
uniform float sag = 0.0;           // metres the loose part hangs down
uniform float wind = 0.03;         // metres the loose part moves in the wind
instance uniform float dip : instance_index(3) = 0.0;                  // metres it is pushed down right now (driven by a spring)
instance uniform vec2 dip_at : instance_index(4) = vec2(0.5, 0.5);     // where on the sheet, in UV

float lift(vec2 uv, float phase) {
	float a = 4.0 * uv.x * (1.0 - uv.x);
	float b = 4.0 * uv.y * (1.0 - uv.y);
	float loose = pin == 0 ? uv.y : (pin == 1 ? a : (pin == 2 ? 1.0 - (1.0 - a) * (1.0 - b) : (pin == 3 ? a * b : uv.x)));
	vec2 q = uv - dip_at;
	return loose * (wind * sin(TIME * 2.6 + uv.x * 5.0 + uv.y * 3.0 + phase) - sag - dip * exp(-dot(q, q) * 5.0));
}

void vertex() {
	scl = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	float phase = MODEL_MATRIX[3].x * 1.7 + MODEL_MATRIX[3].z * 2.3;      // no two sheets move in step
	float e = 0.02;
	float h = lift(UV, phase);
	vec3 n = normalize(vec3((h - lift(UV + vec2(e, 0.0), phase)) / (e * scl.x), 1.0, (h - lift(UV + vec2(0.0, e), phase)) / (e * scl.z)));
	lpos = VERTEX;
	VERTEX.y += h / scl.y;
	NORMAL = normalize(n * scl);
	lnrm = vec3(0.0, 1.0, 0.0);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize(mat3(MODEL_MATRIX) * (n / scl));
}
