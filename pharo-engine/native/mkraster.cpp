// libmkraster: the native half of round 24.
//
// One entry point renders a frame of indexed meshes into a caller supplied buffer. Everything at
// this boundary is extern "C", POD and fixed width; nothing throws across it, and the caller checks
// mkr_abi before it renders anything, so a changed struct layout fails at load instead of producing
// a frame of noise.
//
// Build (see scripts/build_native.sh):
//   Linux:  g++ -std=c++17 -O2 -fPIC -shared -ffp-contract=off -o libmkraster.so native/mkraster.cpp
//   macOS:  clang++ -std=c++17 -O2 -dynamiclib -ffp-contract=off -o libmkraster.dylib native/mkraster.cpp
//
// The renderer is the depth path of MK3DRasterizer in C: per triangle z-buffer (1/z), Gouraud from
// the per-vertex ARGB words the image computes, optional two-sided fill, optional supersampling.
// Textures, phong and the environment term are not here yet; the flag bits are reserved for them.

#include <cstdint>
#include <cstddef>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <new>

#define MKR_MAGIC 0x4D4B5231
#define MKR_VERSION 1

// flags
#define MKR_TWO_SIDED 1   // draw back faces by swapping the winding, as MK3DRasterizer>>triangleA: does
#define MKR_CAIRO_OUT 4   // output premultiplied BGRA (cairo ARGB32) instead of the Form order A,R,G,B

typedef struct {
    int32_t width, height;      // logical canvas
    int32_t samples;            // 1 or 2 (2 renders at twice the size and filters down)
    int32_t flags;
    double  eye[3], right[3], up[3], forward[3];
    double  focal, cx, cy, nearZ;
} MkrCamera;

typedef struct {
    const float*    verts;      // n*3, world space: the image has already rotated and moved the part
    const float*    normals;    // n*3, or NULL (reserved: per-pixel lighting)
    const uint32_t* colors;     // n ARGB per-vertex words, or NULL for flatColor
    int32_t         nverts;
    const uint32_t* idx;        // triangles, three indices each
    int32_t         nidx;
    uint32_t        flatColor;
    float           alpha;      // < 1 skips the mesh, the same rule as the depth path in the image
    int32_t         pad;
} MkrMesh;

typedef struct {
    int32_t drawn;      // pixels written
    int32_t triangles;  // triangles filled
    int32_t culled;     // back faces or fully off screen
    int32_t status;     // 0, or the negative code of the last failure
} MkrStats;

extern "C" {

uint32_t mkr_abi(int32_t* out, int32_t n) {
    if (!out || n < 8) return 0;
    out[0] = (int32_t)MKR_MAGIC;
    out[1] = MKR_VERSION;
    out[2] = (int32_t)sizeof(MkrCamera);
    out[3] = (int32_t)sizeof(MkrMesh);
    out[4] = (int32_t)sizeof(MkrStats);
    out[5] = (int32_t)offsetof(MkrCamera, focal);
    out[6] = (int32_t)offsetof(MkrCamera, eye);
    out[7] = (int32_t)offsetof(MkrMesh, idx);
    return MKR_MAGIC;
}

void* mkr_alloc(size_t bytes) { return std::malloc(bytes); }
void  mkr_free(void* p) { std::free(p); }

static int32_t renderFrame(const MkrCamera* cam, const MkrMesh* meshes, int32_t nMesh,
                           uint8_t* out, MkrStats* stats) {
    if (!cam || !meshes || !out || !stats) return -1;
    if (cam->width <= 0 || cam->height <= 0 || cam->width > 8192 || cam->height > 8192) return -2;
    const int S = cam->samples < 1 ? 1 : (cam->samples > 2 ? 2 : cam->samples);
    const int W = cam->width * S, H = cam->height * S;
    const int twoSided = (cam->flags & MKR_TWO_SIDED) != 0;
    const int cairoOrder = (cam->flags & MKR_CAIRO_OUT) != 0;

    float* depth = (float*)std::calloc((size_t)W * H, sizeof(float));
    uint32_t* pix = (uint32_t*)std::calloc((size_t)W * H, sizeof(uint32_t));
    if (!depth || !pix) { std::free(depth); std::free(pix); return -3; }

    const double *e = cam->eye, *rt = cam->right, *up = cam->up, *fw = cam->forward;
    for (int32_t m = 0; m < nMesh; ++m) {
        const MkrMesh& me = meshes[m];
        if (!me.verts || !me.idx || me.nverts <= 0 || me.nidx < 3) continue;
        if (me.alpha < 1.0f) continue;          // the depth path in the image skips translucent parts
        const int nv = me.nverts;
        float* sx = (float*)std::malloc((size_t)nv * sizeof(float));
        float* sy = (float*)std::malloc((size_t)nv * sizeof(float));
        float* sz = (float*)std::malloc((size_t)nv * sizeof(float));
        unsigned char* ok = (unsigned char*)std::malloc((size_t)nv);
        if (!sx || !sy || !sz || !ok) {
            std::free(sx); std::free(sy); std::free(sz); std::free(ok);
            std::free(depth); std::free(pix);
            return -3;
        }
        for (int i = 0; i < nv; ++i) {
            const double x = me.verts[i*3+0] - e[0], y = me.verts[i*3+1] - e[1], z = me.verts[i*3+2] - e[2];
            const double rx = x*rt[0] + y*rt[1] + z*rt[2];
            const double ry = x*up[0] + y*up[1] + z*up[2];
            const double rz = x*fw[0] + y*fw[1] + z*fw[2];
            if (rz <= cam->nearZ) { ok[i] = 0; continue; }
            ok[i] = 1;
            sx[i] = (float)((cam->cx + rx * cam->focal / rz) * S);
            sy[i] = (float)((cam->cy - ry * cam->focal / rz) * S);
            sz[i] = (float)(1.0 / rz);
        }
        for (int32_t t = 0; t + 2 < me.nidx; t += 3) {
            const uint32_t i0 = me.idx[t], i1 = me.idx[t+1], i2 = me.idx[t+2];
            if (i0 >= (uint32_t)nv || i1 >= (uint32_t)nv || i2 >= (uint32_t)nv) {
                std::free(sx); std::free(sy); std::free(sz); std::free(ok);
                std::free(depth); std::free(pix);
                return -4;
            }
            if (!ok[i0] || !ok[i1] || !ok[i2]) { stats->culled++; continue; }
            float x0 = sx[i0], y0 = sy[i0], x1 = sx[i1], y1 = sy[i1], x2 = sx[i2], y2 = sy[i2];
            float z0 = sz[i0], z1 = sz[i1], z2 = sz[i2];
            uint32_t j1 = i1, j2 = i2;
            float area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
            if (std::fabs(area) < 1e-9f) { stats->culled++; continue; }
            if (area < 0) {
                if (!twoSided) { stats->culled++; continue; }
                float tmp;
                tmp = x1; x1 = x2; x2 = tmp;
                tmp = y1; y1 = y2; y2 = tmp;
                tmp = z1; z1 = z2; z2 = tmp;
                j1 = i2; j2 = i1;
                area = -area;
            }
            stats->triangles++;
            const float inv = 1.0f / area;
            int minX = (int)std::floor(std::fmin(x0, std::fmin(x1, x2)));
            int maxX = (int)std::ceil (std::fmax(x0, std::fmax(x1, x2)));
            int minY = (int)std::floor(std::fmin(y0, std::fmin(y1, y2)));
            int maxY = (int)std::ceil (std::fmax(y0, std::fmax(y1, y2)));
            if (minX < 0) minX = 0;
            if (minY < 0) minY = 0;
            if (maxX > W - 1) maxX = W - 1;
            if (maxY > H - 1) maxY = H - 1;
            if (minX > maxX || minY > maxY) { stats->culled++; continue; }
            const float d0 = y1 - y2, d1 = y2 - y0, d2 = y0 - y1;
            uint32_t c0 = me.flatColor, c1 = me.flatColor, c2 = me.flatColor;
            if (me.colors) { c0 = me.colors[i0]; c1 = me.colors[j1]; c2 = me.colors[j2]; }
            const float r0 = (float)((c0 >> 16) & 255), g0 = (float)((c0 >> 8) & 255), b0 = (float)(c0 & 255);
            const float r1 = (float)((c1 >> 16) & 255), g1 = (float)((c1 >> 8) & 255), b1 = (float)(c1 & 255);
            const float r2 = (float)((c2 >> 16) & 255), g2 = (float)((c2 >> 8) & 255), b2 = (float)(c2 & 255);
            const uint32_t aW = ((uint32_t)(me.alpha * 255.0f + 0.5f)) << 24;
            for (int y = minY; y <= maxY; ++y) {
                const float py = (float)y + 0.5f;
                const float px = (float)minX + 0.5f;
                float e0 = (x2 - x1) * (py - y1) - (y2 - y1) * (px - x1);
                float e1 = (x0 - x2) * (py - y2) - (y0 - y2) * (px - x2);
                float e2 = (x1 - x0) * (py - y0) - (y1 - y0) * (px - x0);
                float zi = (e0 * z0 + e1 * z1 + e2 * z2) * inv;
                const float dzi = (d0 * z0 + d1 * z1 + d2 * z2) * inv;
                float rn = (r0 * e0 + r1 * e1 + r2 * e2) * inv;
                float gn = (g0 * e0 + g1 * e1 + g2 * e2) * inv;
                float bn = (b0 * e0 + b1 * e1 + b2 * e2) * inv;
                const float dr = (r0 * d0 + r1 * d1 + r2 * d2) * inv;
                const float dg = (g0 * d0 + g1 * d1 + g2 * d2) * inv;
                const float db = (b0 * d0 + b1 * d1 + b2 * d2) * inv;
                for (int x = minX; x <= maxX; ++x) {
                    if (e0 >= 0 && e1 >= 0 && e2 >= 0) {
                        const int at = y * W + x;
                        if (depth[at] < zi) {
                            depth[at] = zi;
                            int rr = (int)(rn + 0.5f), gg = (int)(gn + 0.5f), bb = (int)(bn + 0.5f);
                            rr = rr < 0 ? 0 : (rr > 255 ? 255 : rr);
                            gg = gg < 0 ? 0 : (gg > 255 ? 255 : gg);
                            bb = bb < 0 ? 0 : (bb > 255 ? 255 : bb);
                            pix[at] = aW | ((uint32_t)rr << 16) | ((uint32_t)gg << 8) | (uint32_t)bb;
                            stats->drawn++;
                        }
                    }
                    e0 += d0; e1 += d1; e2 += d2;
                    zi += dzi; rn += dr; gn += dg; bn += db;
                }
            }
        }
        std::free(sx); std::free(sy); std::free(sz); std::free(ok);
    }

    // the image reads a Bitmap's bytes as big-endian words, so a Form wants A,R,G,B; cairo wants
    // premultiplied B,G,R,A. One flag, no copy on either side.
    for (int y = 0; y < H; y += S) for (int x = 0; x < W; x += S) {
        uint32_t a = 0, r = 0, g = 0, b = 0;
        for (int j = 0; j < S; ++j) for (int i = 0; i < S; ++i) {
            const uint32_t p = pix[(y + j) * W + x + i];
            a += p >> 24; r += (p >> 16) & 255; g += (p >> 8) & 255; b += p & 255;
        }
        const uint32_t n = (uint32_t)(S * S);
        a /= n; r /= n; g /= n; b /= n;
        uint8_t* o = out + (((size_t)(y / S) * cam->width) + (x / S)) * 4;
        if (cairoOrder) {
            o[0] = (uint8_t)(b * a / 255); o[1] = (uint8_t)(g * a / 255);
            o[2] = (uint8_t)(r * a / 255); o[3] = (uint8_t)a;
        } else {
            o[0] = (uint8_t)a; o[1] = (uint8_t)r; o[2] = (uint8_t)g; o[3] = (uint8_t)b;
        }
    }
    std::free(depth); std::free(pix);
    return 0;
}

int32_t mkr_render(const MkrCamera* cam, const MkrMesh* meshes, int32_t nMesh,
                   uint8_t* out, MkrStats* stats) {
    int32_t r = -9;
    try {
        if (stats) std::memset(stats, 0, sizeof(*stats));
        r = renderFrame(cam, meshes, nMesh, out, stats);
    } catch (const std::bad_alloc&) {
        r = -3;
    } catch (...) {
        r = -9;
    }
    if (stats) stats->status = r;
    return r;
}

}  // extern "C"
