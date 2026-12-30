shader_type spatial;
render_mode unshaded, shadows_disabled;
// The flat, unlit surface of a character. See flat_core.gdshaderinc.
#include "res://look/shaders/flat_core.gdshaderinc"

void vertex() {
	lpos = VERTEX;
	lnrm = NORMAL;
	POSITION = lifted(MODELVIEW_MATRIX * vec4(VERTEX, 1.0), PROJECTION_MATRIX);
}
