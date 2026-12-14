shader_type canvas_item;

uniform float intensity : hint_range(0,1,0.01);
uniform sampler2D gradient;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

vec4 lerp(vec4 from, vec4 to, float progress) {
	from *= 1.0-progress;
	to *= progress;
	return from + to;
}

void fragment() {
	vec4 mapColor = textureLod(screen_texture, SCREEN_UV, 0.0);
	mapColor.rgb = mix(vec3((mapColor.r + mapColor.g + mapColor.b) / 3.0),  vec3(0.299 * mapColor.r + 0.587 * mapColor.g + 0.114 * mapColor.b), 1.0);
	mapColor = texture(gradient,vec2(mapColor.r,0.0));
	COLOR = textureLod(screen_texture, SCREEN_UV, 0.0);
	COLOR = lerp(COLOR,mapColor,intensity);
}