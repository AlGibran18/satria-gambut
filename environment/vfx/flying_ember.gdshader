shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add;
#include "velocity_card.gdshaderinc"

void vertex() {
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	seed = fract(float(INSTANCE_ID) * 0.618034);
	face_along_velocity(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, 0.5);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r2 = dot(p, p);
	float flicker = 0.75 + 0.25 * sin(TIME * 23.0 + seed * 40.0);
	ALBEDO = mix(vec3(1.0, 0.20, 0.02), vec3(1.0, 0.78, 0.36), exp(-r2 * 7.0)) * (OUTPUT_IS_SRGB ? 1.0 : 2.4);
	ALPHA = exp(-r2 * 4.5) * smoothstep(1.0, 0.7, r2) * flicker * (1.0 - smoothstep(0.45, 1.0, age));
}
