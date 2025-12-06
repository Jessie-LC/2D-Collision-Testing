import aperture;
import include.objects.buffer;
import include.objects.constants;
import include.physics.constants;

extern static const int PARTICLE_COUNT;
extern static const int PARTICLE_GROUP_SIZE;

struct Input {
    bool moveLeft;
    bool moveRight;
    bool moveUp;
    bool moveDown;
};

ConstantBuffer<Input> input;

struct ComputeInput {
    uint groupIndex : SV_GroupIndex;
    uint3 groupID : SV_GroupID;
    uint3 localID : SV_GroupThreadID;
    uint3 globalID : SV_DispatchThreadID;
};

[[shader("compute")]]
[numthreads(PARTICLE_GROUP_SIZE, 1, 1)]
void CalculateAcceleration(ComputeInput cInput) {
    uint32_t particleID = cInput.globalID.x;

    if (objects[particleID].type == 0) {
        return;
    }
    object_t object = objects[particleID];

    float2 acceleration = float2(0.0f, 0.0f);
    if ((object.status >> 31u) == 1u) {
        if (input.moveLeft) {
            acceleration.x += -300.0f;
        }
        if (input.moveRight) {
            acceleration.x += 300.0f;
        }

        if (input.moveUp) {
            acceleration.y += 300.0f;
        }
        if (input.moveDown) {
            acceleration.y += -300.0f;
        }
    }

    object.acceleration = acceleration;
    objects[particleID] = object;
}