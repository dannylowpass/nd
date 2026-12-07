shader_type canvas_item;

// Alternate costume without extra art: swaps the gi (blue) and the
// sash/wraps (red). Skin, hair, gold trim and outlines keep their colours.

uniform bool swap = false;
uniform float blue_to_hue = 0.99;    // blue cloth becomes this hue (red)
uniform float red_to_hue = 0.63;     // red cloth becomes this hue (navy)
uniform float blue_sat_mul = 2.0;  // gi saturation is ~0.39, val ~0.29
uniform float blue_val_mul = 1.9;  // the gi is dark navy; red needs more light to read
uniform float red_sat_mul = 0.8;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (swap && col.a > 0.0) {
		vec3 hsv = rgb2hsv(col.rgb);
		float deg = hsv.x * 360.0;
		bool coloured = hsv.y > 0.18 && hsv.z > 0.08;
		if (coloured && deg >= 195.0 && deg <= 260.0) {
			hsv.x = blue_to_hue;
			hsv.y = clamp(hsv.y * blue_sat_mul, 0.0, 1.0);
			hsv.z = clamp(hsv.z * blue_val_mul, 0.0, 1.0);
			col.rgb = hsv2rgb(hsv);
		} else if (coloured && hsv.y > 0.4 && (deg >= 325.0 || deg <= 4.0)) {
			hsv.x = red_to_hue;
			hsv.y = clamp(hsv.y * red_sat_mul, 0.0, 1.0);
			col.rgb = hsv2rgb(hsv);
		}
	}
	COLOR = col * COLOR;
}
