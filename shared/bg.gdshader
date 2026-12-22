shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 size = vec2(2048.0);
	vec2 uv = UV;
	vec2 px = (uv - 0.5) * size.xy;
	float time = TIME;
	px /= 7.0;
	px = floor(px);

	vec3 c = vec3(0.0);
	float factor = float(
		int(
			px.y
			+ sin(time * 1.5 + px.x / (3.0 - (cos(time + px.x * 0.02 + px.y * 0.03) * 0.9 - 0.3))) * 5.0 // 2 и 3. Вернули 0.03 и правильные скобки
			- px.x * 0.5
			+ 500.0
		) % 10
	) * 0.1;

	float v = 0.6;
	float x = px.x * 0.02;
	float y = px.y * 0.02;
	float mx = cos(time * 0.5 + x * v + cos(y * 0.1 + x * 0.03) * 8.0) * 0.5 + 0.5;
	vec3 a = vec3(0.4, 0.2, 1.0);
	vec3 b = vec3(1.0, 0.1, 0.6);
	vec3 accent = mix(a, b, mx);

	if (factor < 0.2) {
		c = mix(accent, vec3(1.0), 0.1);
	} else if (factor < 0.4) {
		c = accent * 0.2;
	} else if (factor < 0.6) {
		c = accent * factor * 2.0;
	} else if (factor < 0.8) {
		c = accent * factor * 0.4;
	} else {
		c = accent * 0.1;
	}
	c *= 0.1;
	COLOR = vec4(c, 1.0);
}
