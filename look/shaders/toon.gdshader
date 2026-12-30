shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// The plain lit surface of look two. See toon_core.gdshaderinc.
#include "res://look/shaders/toon_core.gdshaderinc"

void vertex() {
	lpos = VERTEX;
	lnrm = NORMAL;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
	scl = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
}
