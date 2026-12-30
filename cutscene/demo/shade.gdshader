shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;
// A hidden animal, seen through a house or a wall: drawn only where something stands well in front of it.
// Used twice: grown by a few pixels in ink, then at its own size in one flat colour on top of that.
stencil_mode read, write, compare_not_equal, 2;    // each pixel once: the fill first, the ink only in the ring round it
#include "res://look/shaders/soft.gdshaderinc"
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 colour : source_color;
uniform float alpha = 0.55;   // memory: see-through pale, as the faded numbers are
uniform float grow = 0.0;      // pixels on a 720 pixel tall screen
uniform float margin = 0.6;    // metres something must stand nearer than this surface
uniform float lift = 0.0;      // the surface's own (see ghost_mark.gdshader), so a part drawn over a wall is not a ghost
uniform bool bend = false;     // true for the soft torso, which follows the same 35 points as its surface

void vertex() {
	vec3 n = NORMAL;
	if (bend) {
		VERTEX = soft_bend(VERTEX, n);
	}
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	if (grow > 0.0) {
		vec2 s = (mat3(PROJECTION_MATRIX) * (MODELVIEW_NORMAL_MATRIX * n)).xy;
		POSITION.xy += s / max(length(s), 0.0001) * grow * VIEWPORT_SIZE.y / 720.0 * 2.0 / VIEWPORT_SIZE * POSITION.w;
	}
}

void fragment() {
	float deep = textureLod(depth_tex, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	deep = deep * 2.0 - 1.0;       // OpenGL, the fallback of an old driver, counts depth from -1 to 1
#endif
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, deep, 1.0);
	if (v.z / v.w - (VERTEX.z + lift) < margin) {
		discard;
	}
	ALBEDO = colour;
	ALPHA = alpha;
}
