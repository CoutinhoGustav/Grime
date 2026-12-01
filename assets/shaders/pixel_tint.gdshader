shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 accent_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.1) {
		discard;
	}
	// Contornos escuros permanecem escuros
	if (tex.r < 0.16 && tex.g < 0.16 && tex.b < 0.16) {
		COLOR = tex;
	} else if (tex.b > tex.r + 0.18 && tex.b > tex.g + 0.18) {
		// Marcador azul recebe accent_color
		float lum = clamp(tex.b * 1.05, 0.35, 1.05);
		COLOR = vec4(accent_color.rgb * lum, tex.a);
	} else if (tex.r > 0.92 && tex.g > 0.92 && tex.b > 0.92) {
		// Detalhes brancos puros (olhos, solas, cordões)
		COLOR = tex;
	} else {
		float lum = clamp(dot(tex.rgb, vec3(0.299, 0.587, 0.114)) * 1.15, 0.35, 1.05);
		COLOR = vec4(tint_color.rgb * lum, tex.a);
	}
}
