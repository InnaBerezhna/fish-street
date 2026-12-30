shader_type spatial;
render_mode unshaded, shadows_disabled;
// The flat surface of a soft body: the mesh is bent by the 7 by 5 grid, and its patches stretch with it.
#include "res://look/shaders/flat_core.gdshaderinc"
#include "res://look/shaders/soft.gdshaderinc"

void vertex() {
	lpos = VERTEX;
	lnrm = NORMAL;
	vec3 n = NORMAL;
	VERTEX = soft_bend(VERTEX, n);
	NORMAL = n;
	POSITION = lifted(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX);
}
