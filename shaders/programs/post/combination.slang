import aperture;
import include.objects.buffer;
import include.objects.constants;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;
extern static const int RENDER_WIDTH;
extern static const int RENDER_HEIGHT;

Sampler2D<float4> mainTexture;

float4 InterpolateTexture(in float2 uv) {
    uv -= 0.5f;
    int2 ip = int2(floor(uv));
    float2 fp = fract(uv);

    float4[4] samples;
    for (int i = 0; i < 4; ++i) {
        int2 o = int2(i % 2, i / 2);
        int2 p = (ip + o) % RENDER_WIDTH;
        samples[i] = mainTexture[p];
    }

    return lerp(
        lerp(samples[0], samples[1], fp.x),
        lerp(samples[2], samples[3], fp.x),
        fp.y
    );
}

float4 SampleDisplacementBicubic(in float2 coord) {
    coord = coord - 0.5;

    float2 f = fract(coord);
    coord -= f;

    float2 ff = f * f;
    float4 w0;
    float4 w1;
    w0.xz = 1 - f; w0.xz *= w0.xz * w0.xz;
    w1.yw = ff * f;
    w1.xz = 3 * w1.yw + 4 - 6 * ff;
    w0.yw = 6 - w1.xz - w1.yw - w0.xz;

    float4 s = w0 + w1;
    float4 c = coord.xxyy + float2(-0.5, 1.5).xyxy + w1 / s;
    //c /= res.xxyy;

    float2 m = s.xz / (s.xz + s.yw);
    return lerp(
        lerp(InterpolateTexture(c.yw), InterpolateTexture(c.xw), m.x),
        lerp(InterpolateTexture(c.yz), InterpolateTexture(c.xz), m.x),
        m.y);
}

[[shader("fragment")]]
float4 main(float2 pos : SV_Position) : SV_Target0 {
    return mainTexture[pos];
}