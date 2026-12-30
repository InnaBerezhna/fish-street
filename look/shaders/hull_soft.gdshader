shader_type spatial;
render_mode unshaded, cull_front;
#include "res://look/shaders/hull_core.gdshaderinc"
#include "res://look/shaders/soft.gdshaderinc"

void vertex() {
	vec3 n = NORMAL;
	vec3 v = soft_bend(VERTEX, n);
	POSITION = hull_clip(v, n, MODELVIEW_MATRIX, MODELVIEW_NORMAL_MATRIX, MODEL_MATRIX, PROJECTION_MATRIX, VIEWPORT_SIZE);
}
