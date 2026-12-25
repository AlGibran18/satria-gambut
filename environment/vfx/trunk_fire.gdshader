shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "plume_noise.gdshaderinc"

instance uniform float flame_height = 6.0;
varying vec3 cylinder_position;
varying float phase;

void vertex() {
	cylinder_position = VERTEX;
	phase = dot(MODEL_MATRIX[3].xz, vec2(0.53, 0.37));
	float metres = (1.0 - UV.y) * flame_height;
	VERTEX.xz *= 1.0 + 0.16 * sin(TIME * 4.1 + phase + metres * 1.9);
	VERTEX.x += sin(TIME * 3.0 + phase + metres * 1.3) * (1.0 - UV.y) * 0.08;
}

void fragment() {
	float h = 1.0 - UV.y;
	float metres = h * flame_height;
	vec2 circle = normalize(cylinder_position.xz);
	vec2 flow = vec2(phase, metres * 1.5 - TIME * 2.9);
	float curl = turbulence(circle * 1.7 + flow);
	float wisps = turbulence(circle * vec2(4.6, 3.9) + flow * vec2(1.0, 1.7) + curl * 1.4);
	float tongue = curl * 0.62 + wisps * 0.38;
	float cover = tongue - mix(0.34, 0.74, h);
	float heat = smoothstep(0.02, 0.34, cover);
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	ALBEDO = mix(vec3(0.72, 0.035, 0.002), vec3(1.0, 0.46, 0.06), heat);
	if (!OUTPUT_IS_SRGB) {
		ALBEDO *= mix(1.0, 2.1, heat * heat);
	}
	ALPHA = smoothstep(0.0, 0.17, cover) * smoothstep(0.12, 0.62, facing)
		* smoothstep(0.0, 0.25, metres) * smoothstep(1.0, 0.82, h) * 0.9;
}
