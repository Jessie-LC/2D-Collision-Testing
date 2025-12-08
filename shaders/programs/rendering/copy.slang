import aperture;
import include.objects.buffer;
import include.objects.constants;
import include.rendering.buffer;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;
extern static const int RENDER_WIDTH;
extern static const int RENDER_HEIGHT;

[[shader("fragment")]]
float4 CopyPixelbuffer(float2 pos : SV_Position) : SV_Target0 {
    float3 color = float3(0.0f, 0.0f, 0.0f);
    float2 halfTexelScreen = float2(0.5f, 0.5f) / ap.game.screenSize;
    float2 halfTexelRaster = float2(0.5f, 0.5f) / float2(RENDER_WIDTH, RENDER_HEIGHT);
    float2 uv = (pos + halfTexelScreen) / ap.game.screenSize;
    uv    = uv * 2.0f - 1.0f;
    uv.x *= 1.0f * ap.game.screenSize.x / ap.game.screenSize.y;
    uv.x *= float32_t(RENDER_HEIGHT) / float32_t(RENDER_WIDTH);
    uv    = uv * 0.5f + 0.5f;

    if (uv.x != clamp(uv.x, 0.0f, 1.0f) || uv.y != clamp(uv.y, 0.0f, 1.0f)) {
        return float4(0.0f);
    }

    uv   *= float2(RENDER_WIDTH, RENDER_HEIGHT);

    int32_t pixelIndex = int32_t(uv.x) + int32_t(uv.y) * RENDER_WIDTH;
    return pixelbuffer[pixelIndex].UnpackPixelColor();
}