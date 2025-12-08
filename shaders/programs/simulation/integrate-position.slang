import aperture;
import include.objects.buffer;
import include.objects.constants;
import include.objects.aabb;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;

struct ComputeInput {
    uint groupIndex : SV_GroupIndex;
    uint3 groupID : SV_GroupID;
    uint3 localID : SV_GroupThreadID;
    uint3 globalID : SV_DispatchThreadID;
};

__generic<T : __BuiltinFloatingPointType, let N : int>
vector<T, N> mod(vector<T, N> x, vector<T, N> y) {
    __intrinsic_asm "mod";
}

[[shader("compute")]]
[numthreads(PARTICLE_GROUP_SIZE, 1, 1)]
void IntegratePosition(ComputeInput input) {
    uint32_t particleID = input.globalID.x;

    if (objects[particleID].type == 0) {
        return;
    }

    object_t object = objects[particleID];

    object.position = object.position + object.velocity * ap.timing.lastFrameTime;

    float2 tmpPosition = object.position;
    tmpPosition = tmpPosition + boundSize / 2.0f;
    tmpPosition = mod(tmpPosition, boundSize);
    tmpPosition = tmpPosition - boundSize / 2.0f;
    object.position = tmpPosition;

    aabb_t objectAABB;
    objectAABB.Initialize(object.size, object.position);
    for(int32_t i = 0; i < PARTICLE_COUNT; ++i) {
        if (i == particleID) {
            continue;
        }

        object_t found = objects[i];

        if (found.type == object.type) {
            continue;
        }

        aabb_t foundAABB;
        foundAABB.Initialize(found.size, found.position);

        bool collision = objectAABB.CheckAndResolveCollisionWithAABB(foundAABB);

        if (!collision) {
            continue;
        }

        if (abs(objectAABB.overlap.x) < abs(objectAABB.overlap.y)) {
            object.position.x += objectAABB.overlap.x;
        } else {
            object.position.y += objectAABB.overlap.y;
        }
    }

    objects[particleID] = object;
}
