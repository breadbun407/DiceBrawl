shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 0.0, 1.0);
uniform float outline_width = 0.0;

void fragment() {
    vec2 pixel_size = TEXTURE_PIXEL_SIZE;
    vec4 base_color = texture(TEXTURE, UV);

    bool draw_outline = false;

    if (base_color.a > 0.0) {
        for (int x = -1; x <= 1; x++) {
            for (int y = -1; y <= 1; y++) {
                vec2 offset = vec2(float(x), float(y)) * pixel_size * outline_width;
                vec4 neighbor = texture(TEXTURE, UV + offset);

                if (neighbor.a == 0.0) {
                    draw_outline = true;
                }
            }
        }
    }

    if (draw_outline) {
        COLOR = outline_color;
    } else {
        COLOR = base_color;
    }
}
