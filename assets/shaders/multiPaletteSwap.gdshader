shader_type canvas_item;

uniform sampler2D original_colors : filter_nearest;
uniform sampler2D palette : filter_nearest;
uniform int palette_count : hint_range(1,50);
uniform int color_count;
uniform int palette_options;
uniform int selected_palettes[50];

void fragment() {
	vec3 returnColor = COLOR.rgb;
	vec2 paletteUVCheck = vec2(0.5/float(palette_count),0.5/float(color_count));
	int paletteID = 0;
	for (int i = 0; i < palette_count; i++) {
		for (int j = 0; j < color_count; j++) {
			if (COLOR.rgb == texture(original_colors,paletteUVCheck).rgb) {
				returnColor = texture(palette,vec2(float(selected_palettes[paletteID])/float(palette_options)+0.5/float(palette_options),paletteUVCheck.y)).rgb;
			};
			paletteUVCheck.y += 1.0/float(color_count);
		};
		paletteUVCheck.x += 1.0/float(palette_count);
		paletteUVCheck.y = 0.5/float(color_count);
		paletteID += 1;
	};
	COLOR = vec4(returnColor,COLOR.a);
}
