shader_type canvas_item;
// Tô màu cho lớp sprite nhân vật: CHỈ tô các pixel xám trung tính (da, tóc, vải),
// giữ nguyên pixel có màu (viền tím, vàng kim, ngọc, môi...). Bóng đổ hơi ngả tím lạnh.
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	float m = 1.0 - smoothstep(0.035, 0.07, sat);
	float lum = c.r;
	vec3 t = c.rgb * tint.rgb;
	float shd = clamp((0.95 - lum) * 2.0, 0.0, 1.0);
	t = mix(t, t * vec3(0.84, 0.78, 1.0), shd);
	t += vec3(pow(lum, 8.0) * 0.12);
	c.rgb = mix(c.rgb, t, m);
	COLOR = c * COLOR;
}
