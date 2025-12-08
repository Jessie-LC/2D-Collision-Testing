public module AABB;

struct AABB {
    float2 size;
    float2 halfSize;
    float2 position;
    float2 overlap;

    [mutating]
    void Initialize(uint2 nSize, float2 nPosition) {
        size = float2(nSize.x, nSize.y);
        halfSize = float2(nSize.x, nSize.y) / 2.0f;
        position = nPosition;
    }

    bool CheckCollisionWithPoint(float2 point) {
        float32_t minX1 = position.x - (halfSize.x);
        float32_t maxX1 = position.x + (halfSize.x);

        float32_t minY1 = position.y - (halfSize.y);
        float32_t maxY1 = position.y + (halfSize.y);

        bool overlapX = (minX1 < point.x) && (maxX1 > point.x);
        bool overlapY = (minY1 < point.y) && (maxY1 > point.y);

        return overlapX && overlapY;
    }

    [mutating]
    bool CheckAndResolveCollisionWithAABB(AABB other) {
        float32_t minX1 = position.x - (halfSize.x);
        float32_t maxX1 = position.x + (halfSize.x);

        float32_t minY1 = position.y - (halfSize.y);
        float32_t maxY1 = position.y + (halfSize.y);

        float32_t minX2 = other.position.x - (other.halfSize.x);
        float32_t maxX2 = other.position.x + (other.halfSize.x);

        float32_t minY2 = other.position.y - (other.halfSize.y);
        float32_t maxY2 = other.position.y + (other.halfSize.y);

        bool overlapX = (minX1 < maxX2) && (maxX1 > minX2);
        bool overlapY = (minY1 < maxY2) && (maxY1 > minY2);

        bool hit = false;
        if (overlapX && overlapY) {
            hit = true;

            // 
            // CCW winding order
            // I think, these could be wrong
            // 

            // *this Vertices
            float32_t leftA   = position.x - halfSize.x;
            float32_t rightA  = position.x + halfSize.x;
            float32_t topA    = position.y + halfSize.y;
            float32_t bottomA = position.y - halfSize.y;

            // *other Vertices
            float32_t leftB   = other.position.x - other.halfSize.x;
            float32_t rightB  = other.position.x + other.halfSize.x;
            float32_t topB    = other.position.y + other.halfSize.y;
            float32_t bottomB = other.position.y - other.halfSize.y;

            float2 newOverlap = float2(
                max(0.0f, min(rightA, rightB) - max(leftA, leftB)),
                max(0.0f, min(topA, topB) - max(bottomA, bottomB))
            );

            bool topRight = other.CheckCollisionWithPoint(float2(rightA, topA));
            bool topLeft  = other.CheckCollisionWithPoint(float2(leftA, topA));

            bool bottomRight = other.CheckCollisionWithPoint(float2(rightA, bottomA));
            bool bottomLeft  = other.CheckCollisionWithPoint(float2(leftA, bottomA));

            bool top = topRight && topLeft;
            bool bottom = bottomRight && bottomLeft;
            bool right = topRight && bottomRight;
            bool left = topLeft && bottomLeft;

            if (newOverlap.x > newOverlap.y) {
                if (top) {
                    if (topLeft) {
                        overlap = newOverlap * float2( 1.0f, -1.0f);
                    } else if (topRight) {
                        overlap = newOverlap * float2(-1.0f, -1.0f);
                    }
                }
                if (bottom) {
                    if (bottomLeft) {
                        overlap = newOverlap * float2( 1.0f, 1.0f);
                    } else if (bottomRight) {
                        overlap = newOverlap * float2(-1.0f, 1.0f);
                    }
                }
            } else {
                if (left) {
                    if (topLeft) {
                        overlap = newOverlap * float2( 1.0f, -1.0f);
                    } else if (bottomLeft) {
                        overlap = newOverlap * float2( 1.0f,  1.0f);
                    }
                }
                if (right) {
                    if (topRight) {
                        overlap = newOverlap * float2(-1.0f, -1.0f);
                    } else if (bottomRight) {
                        overlap = newOverlap * float2(-1.0f,  1.0f);
                    }
                }
            }

            if (topLeft) {
                overlap = newOverlap * float2( 1.0f, -1.0f);
            } else if (bottomLeft) {
                overlap = newOverlap * float2( 1.0f,  1.0f);
            }
            if (topRight) {
                overlap = newOverlap * float2(-1.0f, -1.0f);
            } else if (bottomRight) {
                overlap = newOverlap * float2(-1.0f,  1.0f);
            }
        }

        return hit;
    }
};

typedef AABB aabb_t;