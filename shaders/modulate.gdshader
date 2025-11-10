shader_type canvas_item;

uniform bool modulate = true;
uniform vec3 color : source_color;

void vertex() {
	if (modulate) {
		COLOR.rgb = COLOR.rgb * color;
	}
}

