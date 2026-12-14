shader_type canvas_item;

uniform float intensity : hint_range(0,1,0.01);
uniform sampler2D gradient;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

const float amp = 0.001;
const float sp = 1.0;
const float freq = 20.0;

vec4 lerp(vec4 from, vec4 to, float progress) {
	from *= 1.0-progress;
	to *= progress;
	return from + to;
}

float wave(float base,float amplitude,float speed,float frequency,float offset) {
	return base+sin(TIME*speed+offset*frequency)*amplitude;
}

void fragment() {
	vec2 offsetUV = vec2(wave(SCREEN_UV.x,amp,sp,freq,SCREEN_UV.y),wave(SCREEN_UV.y,amp,sp,freq,SCREEN_UV.x));
	vec4 mapColor = textureLod(screen_texture, offsetUV, 0.0);
	mapColor.rgb = mix(vec3((mapColor.r + mapColor.g + mapColor.b) / 3.0),  vec3(0.299 * mapColor.r + 0.587 * mapColor.g + 0.114 * mapColor.b), 1.0);
	mapColor = texture(gradient,vec2(mapColor.r,0.0));
	COLOR = textureLod(screen_texture, offsetUV, 0.0);
	COLOR = lerp(COLOR,mapColor,intensity);
}
