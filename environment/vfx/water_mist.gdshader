shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "particle_card.gdshaderinc"
#include "plume_noise.gdshaderinc"

void vertex() {
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	seed = fract(float(INSTANCE_ID) * 0.618034);
	face_camera(VERTEX, MODEL_MATRIX, VIEW_MATRIX, MODELVIEW_MATRIX);
	VERTEX.xy *= mix(0.18, 1.25, age);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float grain = turbulence(p * 3.0 + seed * 31.0) * 0.6 + turbulence(p * 8.0 + seed * 17.0) * 0.4;
	float body = smoothstep(1.0, 0.1, length(p) + (grain - 0.5) * 0.7);
	ALBEDO = mix(vec3(0.62, 0.74, 0.79), vec3(0.93, 0.97, 0.98), grain);
	ALPHA = COLOR.a * body * (0.35 + grain * 0.65) * (1.0 - smoothstep(0.55, 1.0, age));
}
