#include "particle_card.gdshaderinc"

void face_along_velocity(inout vec3 vertex, mat4 model, mat4 view, inout mat4 modelview, float minimum_length) {
	vec3 center = (view * model[3]).xyz;
	vec3 motion = (view * vec4(model[1].xyz, 0.0)).xyz;
	vec2 travel = motion.xy + center.xy * motion.z / max(0.05, -center.z);
	face_camera(vertex, model, view, modelview);
	float projected = length(travel);
	vec2 up = projected > 0.001 ? travel / projected : vec2(0.0, 1.0);
	vertex.y *= clamp(projected, minimum_length, 1.0);
	vertex.xy = vec2(up.y, -up.x) * vertex.x + up * vertex.y;
}
