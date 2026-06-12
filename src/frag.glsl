#version 130
out mediump vec4 color;
in mediump vec2 texcoord;
uniform sampler2D tex;
uniform vec2 cursorPos;
uniform vec2 windowSize;
uniform vec2 screenshotSize;
uniform float flShadow;
uniform float flRadius;
uniform float cameraScale;
uniform bool mirror;

vec4 sample_image(vec2 uv)
{
    if (mirror) {
        uv.x = 1 - uv.x;
    }
    return texture(tex, uv);
}

vec4 blur_image(vec2 uv)
{
    vec2 texel = 2.0 / screenshotSize;

    return (
        sample_image(uv) * 4.0 +
        sample_image(uv + vec2( texel.x, 0.0)) * 2.0 +
        sample_image(uv + vec2(-texel.x, 0.0)) * 2.0 +
        sample_image(uv + vec2(0.0,  texel.y)) * 2.0 +
        sample_image(uv + vec2(0.0, -texel.y)) * 2.0 +
        sample_image(uv + vec2( texel.x,  texel.y)) +
        sample_image(uv + vec2(-texel.x,  texel.y)) +
        sample_image(uv + vec2( texel.x, -texel.y)) +
        sample_image(uv + vec2(-texel.x, -texel.y))
    ) / 16.0;
}

void main()
{
    vec4 cursor = vec4(cursorPos.x, windowSize.y - cursorPos.y, 0.0, 1.0);
    bool outsideFlashlight = length(cursor - gl_FragCoord) >= (flRadius * cameraScale);
    vec4 image = sample_image(texcoord);
    vec4 blurred = blur_image(texcoord);
    float flashlightAmount = clamp(flShadow / 0.8, 0.0, 1.0);
    vec4 outside = mix(image, mix(blurred, vec4(0.0, 0.0, 0.0, 0.0), flShadow), flashlightAmount);

    color = outsideFlashlight ? outside : image;
}
