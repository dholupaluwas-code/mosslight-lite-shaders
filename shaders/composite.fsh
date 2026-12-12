#version 120

uniform sampler2D colortex0;
uniform float rainStrength;
uniform float worldTime;
uniform int world;

varying vec2 texcoord;

float smoothBand(float value, float low, float high) {
    return smoothstep(low, high, value);
}

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    float luminance = dot(color, vec3(0.2126, 0.7152, 0.0722));

    // Keep the familiar block palette, with a little extra color and depth.
    color = (color - 0.5) * 1.045 + 0.5;
    color = mix(vec3(luminance), color, 1.055);

    if (world == 0) {
        float dusk = smoothBand(worldTime, 10500.0, 12000.0)
                   * (1.0 - smoothBand(worldTime, 12000.0, 14500.0));
        float night = smoothBand(worldTime, 12800.0, 14500.0)
                    * (1.0 - smoothBand(worldTime, 22500.0, 23800.0));
        float shadow = 1.0 - smoothBand(luminance, 0.08, 0.62);
        color += vec3(-0.006, 0.004, 0.020) * night * shadow;
        color += vec3(0.010, 0.004, -0.003) * dusk * (1.0 - night);
    } else if (world == -1) {
        color = mix(color, color * vec3(1.055, 0.91, 0.84), 0.22);
        color += vec3(0.012, 0.002, -0.006) * smoothBand(luminance, 0.35, 0.85);
    } else if (world == 1) {
        color = mix(color, color * vec3(0.91, 0.88, 1.08), 0.25);
        color += vec3(0.008, 0.004, 0.022) * smoothBand(luminance, 0.2, 0.8);
    }

    // Rain gets a cooler, gently dampened look without expensive extra passes.
    float rain = clamp(rainStrength, 0.0, 1.0);
    color = mix(color, color * vec3(0.91, 0.96, 1.04), rain * 0.12);
    color *= 1.0 - rain * 0.025;

    gl_FragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
