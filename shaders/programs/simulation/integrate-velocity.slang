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

[[shader("compute")]]
[numthreads(PARTICLE_GROUP_SIZE, 1, 1)]
void IntegrateVelocity(ComputeInput input) {
    uint32_t particleID = input.globalID.x;

    if (objects[particleID].type == 0) {
        return;
    }

    object_t object = objects[particleID];

    object.velocity = object.velocity + object.acceleration * 0.5f * ap.timing.lastFrameTime;
    object.velocity *= exp(-ap.timing.lastFrameTime / sqrt(1.0f / length(object.velocity + 1e-3f)));

    objects[particleID] = object;
}
