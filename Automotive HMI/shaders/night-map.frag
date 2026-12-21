#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 land;
    vec4 road;
    vec4 water;
    vec4 park;
    vec4 label;
};

void main()
{
    vec4 tile = texture(source, qt_TexCoord0);
    vec3 rgb = tile.rgb;
    float light = dot(rgb, vec3(0.30, 0.59, 0.11));

    // Standard OSM tiles use white streets, pale buildings and dark lettering.
    vec3 color = mix(land.rgb, road.rgb, smoothstep(0.95, 1.0, light));
    color += vec3(0.045) * (1.0 - smoothstep(0.78, 0.93, light));
    color = mix(color, road.rgb, smoothstep(0.12, 0.30, rgb.r - rgb.b));
    color = mix(color, water.rgb, smoothstep(0.08, 0.18, rgb.b - rgb.r));
    color = mix(color, park.rgb, smoothstep(0.025, 0.11, rgb.g - max(rgb.r, rgb.b)));
    color = mix(color, label.rgb, 1.0 - smoothstep(0.34, 0.75, light));
    fragColor = vec4(color * tile.a, tile.a) * qt_Opacity;
}
