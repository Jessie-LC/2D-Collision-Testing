public module ParticleBuffer;

struct Object {
    float3 color;

    float2 position;
    float2 origin; // Relative to position, defaults to 0.0f

    float2 velocity;
    float2 acceleration;

    int2 size;

    // 0 : Platform
    // 1 : Physics Object
    int32_t type;

    // Status flags
    // 
    // Bit   |   Name
    // 0     |   Is Grounded
    // 1     |   Is Colliding
    // 2     |   Is Entity
    // 
    // 31    |   Is Player
    // 
    uint32_t status;
};

typedef Object object_t;

RWStructuredBuffer<object_t> objects;