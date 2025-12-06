import aperture;
import include.objects.buffer;
import include.objects.constants;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;

struct ComputeInput {
    uint groupIndex : SV_GroupIndex;
    uint3 groupID : SV_GroupID;
    uint3 localID : SV_GroupThreadID;
    uint3 globalID : SV_DispatchThreadID;
};

struct rngLB32 {
    [mutating]
    void SetSeed(uint32_t _seed) {
        seed = _seed;
    }

    [mutating]
    uint32_t GetUintValue() {
        return (seed = lowbias32(seed + 1u));
    }
    [mutating]
    float32_t GetFloatValue() {
        return (float32_t)GetUintValue() / (float32_t)0xFFFFFFFFFFFFFFFFu;
    }
    [mutating]
    float64_t GetDoubleValue() {
        return (float64_t)GetUintValue() / (float64_t)0xFFFFFFFFFFFFFFFFu;
    }

    uint32_t lowbias32(uint32_t x) {
        x ^= x >> 16;
        x *= 0x7feb352du;
        x ^= x >> 15;
        x *= 0x846ca68bu;
        x ^= x >> 16;
        return x;
    }

    uint32_t seed;
};

[[shader("compute")]]
[numthreads(PARTICLE_GROUP_SIZE, 1, 1)]
void InitializeParticles(ComputeInput input) {
    uint32_t particleID = input.globalID.x;

    rngLB32 rng;

    rng.SetSeed(particleID * PARTICLE_COUNT * 47672051724u);

    object_t object;

    object.size = int2(5, 5);

    object.status = 0;

    object.color = float3(0.0f, 1.0f, 0.0f);
    object.position = float2(0.0f, 0.0f);
    if (particleID == 1) {
        object.color = float3(0.0f, 0.0f, 1.0f);
        object.position = float2(10.0f, 0.0f);
        object.status |= 1u << 31u;
    }

    object.velocity = float2(0.0f, 0.0f);
    object.acceleration = float2(0.0f);

    object.type = 1;

    if (particleID == 0) {
        object.color = float3(0.1f, 0.7f, 0.5f);
        object.position = float2(0.0f, -20.0f);
        object.size = int2(50, 5);
        object.type = 0;
    }
    if (particleID == 2) {
        object.color = 1.0f - float3(0.1f, 0.7f, 0.5f);
        object.position = float2(0.0f, 1.0f);
        object.size = int2(5, 50);
        object.type = 0;
    }


    objects[particleID] = object;
}