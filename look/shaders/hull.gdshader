shader_type spatial;
render_mode unshaded, cull_front;
#include "res://look/shaders/hull_core.gdshaderinc"

void vertex() {
	POSITION = hull_clip(VERTEX, NORMAL, MODELVIEW_MATRIX, MODELVIEW_NORMAL_MATRIX, MODEL_MATRIX, PROJECTION_MATRIX, VIEWPORT_SIZE);
}
