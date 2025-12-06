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

    for(int32_t i = 0; i < PARTICLE_COUNT; ++i) {
        if (i == particleID) {
            continue;
        }

        object_t found = objects[i];

        if (found.type == object.type) {
            continue;
        }

        float32_t leftA   = object.position.x - float32_t(object.size.x / 2);
        float32_t rightA  = object.position.x + float32_t(object.size.x / 2);
        float32_t topA    = object.position.y - float32_t(object.size.y / 2);
        float32_t bottomA = object.position.y + float32_t(object.size.y / 2);

        float32_t leftB   = found.position.x - float32_t(found.size.x / 2);
        float32_t rightB  = found.position.x + float32_t(found.size.x / 2);
        float32_t topB    = found.position.y - float32_t(found.size.y / 2);
        float32_t bottomB = found.position.y + float32_t(found.size.y / 2);

        float2 overlap = float2(
            max(0.0f, min(rightA, rightB) - max(leftA, leftB)),
            max(0.0f, min(bottomA, bottomB) - max(topA, topB))
        );

        bool overlapX = (leftA < rightB) && (rightA > leftB);
        bool overlapY = (bottomA < topB) && (topA > bottomB);

        if ((overlapX && overlapY)) {
            continue;
        }

        if (overlap.x < overlap.y) {
            if (object.velocity.x <= 0.0f) {
                object.position.x += overlap.x;
            } else {
                object.position.x += -overlap.x;
            }
        } else {
            if (object.velocity.y <= 0.0f) {
                object.position.y += overlap.y;
            } else {
                object.position.y += -overlap.y;
            }
        }
    }

    objects[particleID] = object;
}
