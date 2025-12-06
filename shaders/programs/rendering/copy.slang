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
    int32_t pixelIndex = int32_t(pos.x) + int32_t(pos.y) * RENDER_WIDTH;
    return pixelbuffer[pixelIndex].UnpackPixelColor();
}