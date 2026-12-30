shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled;
// Marks every pixel where this animal (its ink line included) is what the camera sees, so the see-through shape
// (ghost.gdshader) never draws over an animal's own head or body.
stencil_mode write, compare_always, 1;
#include "res://look/shaders/soft.gdshaderinc"
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float lift = 0.0;      // the surface's own: the look kit writes some parts this much nearer than they are
uniform bool bend = false;

void vertex() {
	vec3 n = NORMAL;
	if (bend) {
		VERTEX = soft_bend(VERTEX, n);
	}
	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec2 s = (mat3(PROJECTION_MATRIX) * (MODELVIEW_NORMAL_MATRIX * n)).xy;      // 5 pixels wider: over the ink line
	POSITION.xy += s / max(length(s), 0.0001) * 5.0 * VIEWPORT_SIZE.y / 720.0 * 2.0 / VIEWPORT_SIZE * POSITION.w;
}

void fragment() {
	float deep = textureLod(depth_tex, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	deep = deep * 2.0 - 1.0;       // OpenGL, the fallback of an old driver, counts depth from -1 to 1
#endif
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, deep, 1.0);
	float in_front = v.z / v.w - (VERTEX.z + lift);     // metres what is seen here stands nearer than this surface
	if (in_front > 0.55 || in_front < -0.8) {           // a wall well in front, or something far behind
		discard;
	}
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
