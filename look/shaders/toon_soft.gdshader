shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// The lit surface of a soft body: the mesh is bent by the 7 by 5 grid before it is lit.
#include "res://look/shaders/toon_core.gdshaderinc"
#include "res://look/shaders/soft.gdshaderinc"

void vertex() {
	lpos = VERTEX;                 // blots are painted where the body was at rest, so they stretch with it
	vec3 n = NORMAL;
	VERTEX = soft_bend(VERTEX, n);
	NORMAL = n;
	lnrm = NORMAL;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
	scl = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
}
