import aperture;
import include.objects.buffer;
import include.objects.constants;
import include.rendering.buffer;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;
extern static const int RENDER_WIDTH;
extern static const int RENDER_HEIGHT;

struct ComputeInput {
    uint groupIndex : SV_GroupIndex;
    uint3 groupID : SV_GroupID;
    uint3 localID : SV_GroupThreadID;
    uint3 globalID : SV_DispatchThreadID;
};

__generic<T : __BuiltinFloatingPointType, let N : int32_t>
vector<T, N> mod(vector<T, N> x, vector<T, N> y) {
    __intrinsic_asm "mod";
}

static const int32_t BayerN = 4;

uint32_t BitInterleave(uint32_t x, uint32_t y) {
    const uint32_t B[4] = {
        0x55555555, 
        0x33333333, 
        0x0F0F0F0F, 
        0x00FF00FF
    };
    const uint32_t S[4] = {
        1,
        2,
        4,
        8
    };

    uint32_t z = 0u;

    x = (x | (x << S[3])) & B[3];
    x = (x | (x << S[2])) & B[2];
    x = (x | (x << S[1])) & B[1];
    x = (x | (x << S[0])) & B[0];

    y = (y | (y << S[3])) & B[3];
    y = (y | (y << S[2])) & B[2];
    y = (y | (y << S[1])) & B[1];
    y = (y | (y << S[0])) & B[0];

    z = x | (y << 1);

    return z;
}

uint32_t MortonCode(uint32_t x, uint32_t y) {
    // Calculate a 2D morton code
    uint32_t m = 0u;
    for (uint32_t n = 1u; n < 64u; n++) {
        uint32_t x_n = x & (1u << (n - 1));
        uint32_t y_n = y & (1u << (n - 1));

        uint32_t x_s = (2u * (n - 1) + 0u) - (n - 1);
        uint32_t y_s = (2u * (n - 1) + 1u) - (n - 1);

        m += x_n << x_s | y_n << y_s;
    }
    return m;
}

// https://cplusplus.com/forum/general/109866/
uint32_t ReverseBits(uint32_t input) {
    uint32_t output = input;
    for (int32_t i = sizeof(input) * 8-1; i; --i) {
        output <<= 1;
        input  >>= 1;
        output |=  input & 1;
    }
    return output;
}

float32_t Bayer(in float2 coord) {
    uint32_t M[BayerN*BayerN];
    uint32_t maxM = 0u;
    for(int32_t i = 0; i < BayerN; ++i) {
        for(int32_t j = 0; j < BayerN; ++j) {
            int32_t index = i + j * BayerN;
            uint32_t bayer = ReverseBits(MortonCode(i ^ j, i)) / uint32_t(pow(2.0, 2.0 * float32_t(BayerN) + 2.0));
            M[index] = bayer;
            maxM = max(bayer, maxM);
        }
    }
	int32_t index = int32_t(mod(coord.x, float32_t(BayerN))) + int32_t(mod(coord.y, float32_t(BayerN))) * BayerN;
    return float32_t(M[index]) / float32_t(maxM); // This works so I am keeping it
}

void DrawCircle(in object_t object) {
    int2 objectPixelPosition = int2(((object.position + boundSize / 2.0f) / boundSize) * float2(RENDER_WIDTH, RENDER_HEIGHT));
    int2 rasterSize = int2(
        ((float32_t(RENDER_HEIGHT) / float32_t(RENDER_WIDTH)) * float32_t(object.size.x) / boundSize.x) * RENDER_WIDTH,
        ((float32_t(RENDER_WIDTH) / float32_t(RENDER_HEIGHT)) * float32_t(object.size.y) / boundSize.y) * RENDER_HEIGHT
    );

    for(int32_t x = -rasterSize.x / 2; x < rasterSize.x / 2; ++x) {
        for(int32_t y = -rasterSize.y / 2; y < rasterSize.y / 2; ++y) {
            int2 pixelCoordinate = (objectPixelPosition + int2(x, y)) % int2(RENDER_WIDTH, RENDER_HEIGHT);
            float32_t dither = Bayer(float2(pixelCoordinate.x, pixelCoordinate.y));

            float2 coord = float2(pixelCoordinate.x, pixelCoordinate.y) / float2(RENDER_WIDTH, RENDER_HEIGHT);
            coord = coord - float2((float2(RENDER_WIDTH, RENDER_HEIGHT) / 2.0f) / float2(RENDER_WIDTH, RENDER_HEIGHT));

            float2 spatialPosition = coord * boundSize;
            float2 clampedPosition = clamp(spatialPosition, -boundSize/2.0f, boundSize/2.0f);

            if ((spatialPosition.x != clampedPosition.x) || (spatialPosition.y != clampedPosition.y)) {
                continue;
            }

            float2 tmpPosition = object.position;
            tmpPosition = tmpPosition + boundSize / 2.0f;
            tmpPosition = fmod(tmpPosition, boundSize);
            tmpPosition = tmpPosition - boundSize / 2.0f;

            float3 color = object.color;

            int32_t pixelIndex = pixelCoordinate.x + pixelCoordinate.y * RENDER_WIDTH;
            InterlockedMax<uint32_t>(pixelbuffer[pixelIndex].pixel, PackPixelColor(float4(color, 1.0f)));
        }
    }
}

[[shader("compute")]]
[numthreads(PARTICLE_GROUP_SIZE, 1, 1)]
void DrawParticles(ComputeInput input) {
    uint32_t particleID = input.globalID.x;

    object_t object = objects[particleID];

    DrawCircle(object);
}