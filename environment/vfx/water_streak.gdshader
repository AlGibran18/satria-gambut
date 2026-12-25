shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "velocity_card.gdshaderinc"

void vertex() {
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	seed = fract(float(INSTANCE_ID) * 0.618034);
	face_along_velocity(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX, 0.30);
	VERTEX.xy *= mix(0.75, 1.35, age);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float core = exp(-p.x * p.x * 5.0);
	float tail = smoothstep(1.0, 0.25, abs(p.y));
	float glint = exp(-p.x * p.x * 26.0) * step(0.45, seed);
	ALBEDO = mix(vec3(0.30, 0.58, 0.74), vec3(0.94, 0.99, 1.0), glint * 0.8 + 0.2);
	ALPHA = core * tail * (0.30 + glint * 0.55) * (1.0 - smoothstep(0.82, 1.0, age)) * smoothstep(1.0, 0.8, abs(p.x));
}
