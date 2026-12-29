// libmkraster, round 25: the exact path.
//
// Round 24 shipped mkr_render, which takes vertices the image has already rotated and projected
// (as float32) and colour words the image has already shaded. That cannot be byte-identical to
// MK3DRasterizer, and it left the two decisions in docs/ROUND24_MANIFEST.md section 6 open.
//
// This file answers them by moving the whole per-vertex pipeline into C++:
//
//   MK3DPart>>worldVertices:explode:      mkr2 world vertices (rotation X then Y then Z, then + off)
//   MK3DCamera>>prepareFor:height:        mkr2 camera basis
//   MK3DCamera>>project:                  mkr2 project (screen point + 1/depth)
//   MK3DRenderer>>shadeWord:...           mkr2 shadeWord (Gouraud vertex words)
//   MK3DRenderer>>shade:                  mkr2 shade + wordFor (flat parts)
//   MK3DRasterizer>>fillRows:...          mkr2 fill (incremental edge functions, z-buffer, grain)
//
// Every number is a C double, every expression keeps the image's association order, and the build
// uses -ffp-contract=off, so the arithmetic is the same arithmetic. What is not here, and is
// refused instead of approximated: textures (mip, bilinear, trilinear, metal/roughness), phong and
// the environment term, and samples > 1 (the image's own WarpBlt downscale is the aa pass).
//
// The caller checks mkr2_abi first: a struct that moved is a load error, not a frame of noise.
// Round 26 moved the part record (AO pointer at 224, 232 bytes) and took the frame's pad word for the
// AO flag, so MKR2_VERSION was 3: a library built before that answers 2 and is refused at load.
// Round 27 added the band switch (272) and the row stride (276), so MKR2_VERSION is 5.
//
// Round 29 left the record alone and moved its definition into native/mkr2_layout.json: the structs,
// the offsets and the fourteen numbers below are generated from it (scripts/gen_abi.py), and
// scripts/build_native.sh refuses to build when the generated header is stale.

#include <cstdlib>
#include <cstring>
#include <cmath>
#include <new>

// the record itself: Mkr2Frame, Mkr2Part, the flag bits, the magic, the version and the ABI list all
// come from native/mkr2_layout.json through scripts/gen_abi.py. Round 29 made that the only place
// they are written: the structs here used to be hand kept beside the image's byte writers and the
// fourteen numbers MKRasterLib checks, and three hand copies of one layout is three chances to drift.
#include "mkr2_layout.h"

typedef struct {
    int32_t w, h;
    double* depth;         // w*h, cleared every frame
    double* wx;            // world vertices, 3 arrays of cap
    double* wy;
    double* wz;
    double* sx;            // projected, cap
    double* sy;
    double* dep;
    double* uu;            // grain coordinates of the current face, cap
    double* vv;
    double* vd;            // unit view direction per vertex (3 each), the per-pixel band's interpolant
    uint32_t* words;       // per-vertex colour words, cap
    uint8_t* ok;
    int32_t cap;
} Mkr2Ctx;

extern "C" {

uint32_t mkr2_abi(int32_t* out, int32_t n) {
    // the list itself is generated: magic, version, then MKR2_ABI_FIELDS, so the order the image
    // reads and the order this answers cannot disagree
    int32_t i = 2;
    if (!out || n < MKR2_ABI_COUNT) return 0;
    out[0] = (int32_t)MKR2_MAGIC;
    out[1] = (int32_t)MKR2_VERSION;
#define MKR2_ABI_EMIT(v) out[i++] = (int32_t)(v);
    MKR2_ABI_FIELDS(MKR2_ABI_EMIT)
#undef MKR2_ABI_EMIT
    return MKR2_MAGIC;
}

// ---------------------------------------------------------------------------
// the image's arithmetic, in C
// ---------------------------------------------------------------------------

static inline double maxZero(double x) { return x >= 0.0 ? x : 0.0; }
static inline double minOne(double x) { return x <= 1.0 ? x : 1.0; }

// MKVec3>>normalized: self * (1.0 / length), and the zero vector when the length is 0
static inline void normalize3(double* x, double* y, double* z) {
    const double l = std::sqrt((*x * *x) + (*y * *y) + (*z * *z));
    if (l == 0.0) { *x = 0.0; *y = 0.0; *z = 0.0; return; }
    const double r = 1.0 / l;
    *x = *x * r; *y = *y * r; *z = *z * r;
}

// Number>>raisedTo: with an Integer argument answers raisedToInteger:, which squares instead of
// calling pow: 0.7 raisedTo: 22 and 0.7 ** 22.0 differ in the last bit, so this has to be the same
// loop and not std::pow.
static double raisedToInteger(double b, int32_t n) {
    if (n < 0) return 1.0 / raisedToInteger(b, -n);
    if (n == 0) return 1.0;
    int32_t bitProbe = 1;
    { int32_t v = n; int32_t hb = 0; while (v) { ++hb; v >>= 1; } bitProbe = 1 << (hb - 1); }
    double result = 1.0;
    for (;;) {
        if ((n & bitProbe) != 0) result = result * b;
        bitProbe >>= 1;
        if (!(bitProbe > 0)) break;
        result = result * result;
    }
    return result;
}

// Float>>rounded: nearest integer, halves away from zero, computed the way the image computes it
static inline double roundedF(double x) {
    const double t = std::trunc(x);
    const double fp = std::fabs(x - t);
    if (fp < 0.5) return t;
    return t + (x < 0.0 ? -1.0 : 1.0);
}

// (x asInteger bitShift: -16) min: 255 max: 0  -- asInteger truncates, the shift floors
static inline int32_t channel8(double x) {
    if (x != x) return 0;
    if (x >= 1.0e18) return 255;
    if (x <= -1.0e18) return 0;
    const int64_t t = (int64_t)std::trunc(x);
    int64_t s = t >> 16;
    if (s < 0) s = 0;
    if (s > 255) s = 255;
    return (int32_t)s;
}

// Color>>red: a component is stored in 10 bits and read back divided by 1023
static inline double colorComponent(double v) {
    const int32_t q = (int32_t)roundedF(v * 1023.0);
    return (double)(int32_t)((uint32_t)q & 1023u) / 1023.0;
}

}  // extern "C"

// ---------------------------------------------------------------------------
// shading: MK3DRenderer>>shadeWord:normal:center:r:g:b: and shade:normal:center: + wordFor:alpha:
// ---------------------------------------------------------------------------

typedef struct {
    double light[3], fill[3], eye[3];
    double ambient, diffuse, fillStrength, rimStrength, specular;
    int32_t shininess;
    int32_t studio;
} Mkr2Light;

static inline int32_t comp255(double v) {
    double q = roundedF(v);
    if (q < 0.0) q = 0.0;
    if (q > 255.0) q = 255.0;
    return (int32_t)q;
}

// the light terms both shading paths share
static inline void lightTerms(const Mkr2Light* L, double nx, double ny, double nz,
                              double cx, double cy, double cz, double roughness, double ao,
                              int withBand,
                              double* k, double* spec, double* vdx, double* vdy, double* vdz) {
    const double lam = maxZero(nx * L->light[0] + ny * L->light[1] + nz * L->light[2]);
    const double lam2 = maxZero(nx * L->fill[0] + ny * L->fill[1] + nz * L->fill[2]);
    double dx = cx - L->eye[0], dy = cy - L->eye[1], dz = cz - L->eye[2];
    normalize3(&dx, &dy, &dz);
    const double rim = 1.0 - std::fabs(nx * dx + ny * dy + nz * dz);
    double hx = L->light[0] + dx, hy = L->light[1] + dy, hz = L->light[2] + dz;
    normalize3(&hx, &hy, &hz);
    *spec = raisedToInteger(maxZero(nx * hx + ny * hy + nz * hz), L->shininess);
    double kk = (L->ambient * ao) + (L->diffuse * lam) + (L->fillStrength * lam2) + (L->rimStrength * raisedToInteger(rim, 3));
    if (L->studio && withBand) {
        // MK3DRenderer>>studioTermNormal:vd:roughness:, the same four operations in the same order
        const double ndv = (nx * dx) + (ny * dy) + (nz * dz);
        const double sc = 2.0 * ndv;
        const double rx = dx - (nx * sc);
        const double ry = dy - (ny * sc);
        const double t = (ry - 0.10) / (0.015 + (roughness * 0.20));
        if (t <= 1.0 && t >= -1.0) {
            const double u = 1.0 - (t * t);
            kk = kk + (0.6 * (u * u) * (1.0 - (0.6 * roughness)));
        }
    }
    *k = kk;
    *vdx = dx; *vdy = dy; *vdz = dz;
}

// the packed word the Gouraud path interpolates
static uint32_t shadeWordC(const Mkr2Light* L, double nx, double ny, double nz,
                           double cx, double cy, double cz, double br, double bg, double bb,
                           double roughness, double ao, int withBand) {
    double k, spec, vx, vy, vz;
    lightTerms(L, nx, ny, nz, cx, cy, cz, roughness, ao, withBand, &k, &spec, &vx, &vy, &vz);
    const double r = minOne((br * k) + (spec * L->specular));
    const double g = minOne((bg * k) + (spec * L->specular));
    const double b = minOne((bb * k) + ((spec * L->specular) * 1.1));
    return 0xFF000000u | ((uint32_t)comp255(r * 255.0) << 16) | ((uint32_t)comp255(g * 255.0) << 8)
         | (uint32_t)comp255(b * 255.0);
}

// shade: builds a Color, wordFor:alpha: reads it back: the 10 bit round trip is part of the answer
static uint32_t shadeFlatWordC(const Mkr2Light* L, double nx, double ny, double nz,
                               double cx, double cy, double cz, double br, double bg, double bb,
                               double alpha, double roughness, double ao) {
    double k, spec, vx, vy, vz;
    lightTerms(L, nx, ny, nz, cx, cy, cz, roughness, ao, 1, &k, &spec, &vx, &vy, &vz);
    const double cr = colorComponent(minOne((br * k) + (spec * L->specular)));
    const double cg = colorComponent(minOne((bg * k) + (spec * L->specular)));
    const double cb = colorComponent(minOne((bb * k) + ((spec * L->specular) * 1.1)));
    const int32_t rr = comp255(cr * alpha * 255.0);
    const int32_t gg = comp255(cg * alpha * 255.0);
    const int32_t bb2 = comp255(cb * alpha * 255.0);
    const int32_t aa = (int32_t)roundedF(alpha * 255.0);
    return ((uint32_t)aa << 24) | ((uint32_t)rr << 16) | ((uint32_t)gg << 8) | (uint32_t)bb2;
}

// ---------------------------------------------------------------------------
// MK3DCamera>>prepareFor:height: and project:
// ---------------------------------------------------------------------------

typedef struct {
    double eye[3], right[3], up[3], forward[3];
    double focal, cx, cy;
} Mkr2Cam;

// the basis comes from the image: MK3DCamera>>prepareFor:height: uses the VM's cos and tan, and on
// some arguments those differ from this machine's libm in the last bit (measured: cos 1.11015625),
// which would move every projected vertex. The arithmetic after this point is all here.
static void loadCamera(const Mkr2Frame* f, Mkr2Cam* c) {
    c->eye[0] = f->eye[0]; c->eye[1] = f->eye[1]; c->eye[2] = f->eye[2];
    c->right[0] = f->right[0]; c->right[1] = f->right[1]; c->right[2] = f->right[2];
    c->up[0] = f->up[0]; c->up[1] = f->up[1]; c->up[2] = f->up[2];
    c->forward[0] = f->forward[0]; c->forward[1] = f->forward[1]; c->forward[2] = f->forward[2];
    c->focal = f->focal; c->cx = f->cx; c->cy = f->cy;
}

// answers 0 when the point is behind the near plane; lastDepth is set either way
static inline int projectPoint(const Mkr2Frame* f, const Mkr2Cam* c,
                               double vx, double vy, double vz,
                               double* sx, double* sy, double* lastDepth) {
    const double dx = vx - c->eye[0], dy = vy - c->eye[1], dz = vz - c->eye[2];
    const double rx = (dx * c->right[0]) + (dy * c->right[1]) + (dz * c->right[2]);
    const double ry = (dx * c->up[0]) + (dy * c->up[1]) + (dz * c->up[2]);
    const double rz = (dx * c->forward[0]) + (dy * c->forward[1]) + (dz * c->forward[2]);
    *lastDepth = rz;
    if (rz <= f->nearZ) return 0;
    *sx = c->cx + (rx * c->focal / rz);
    *sy = c->cy - (ry * c->focal / rz);
    return 1;
}

// ---------------------------------------------------------------------------
// MK3DRasterizer>>fillRows:cols:a:b:c:za:zb:zc:ca:cb:cc:area:  (+ the grain branch)
// ---------------------------------------------------------------------------

typedef struct {
    Mkr2Ctx* ctx;
    int W, H;
    int bgra;
    uint8_t* out;
    double* depth;
    int32_t* stats;   // drawn, triangles, facesSkipped, partsSkipped, partsRefused, status
    int32_t stride;   // bytes per row of out
    double gAmp, gFu, gFv;
} Mkr2Run;

static inline void putPixel(Mkr2Run* r, uint8_t* p, int32_t rr, int32_t gg, int32_t bb) {
    if (r->bgra) {
        p[0] = (uint8_t)bb; p[1] = (uint8_t)gg; p[2] = (uint8_t)rr; p[3] = 255;
    } else {
        p[0] = 255; p[1] = (uint8_t)rr; p[2] = (uint8_t)gg; p[3] = (uint8_t)bb;
    }
}

// the grain's integer hash: ((u*fu) floor * 73856093) bitXor: ((v*fv) floor * 19349663) bitAnd: 1023
static inline double grainHash(double uNow, double vNow, double fu, double fv) {
    double a = std::floor(uNow * fu);
    double b = std::floor(vNow * fv);
    if (!(a > -1.0e15 && a < 1.0e15)) a = 0.0;
    if (!(b > -1.0e15 && b < 1.0e15)) b = 0.0;
    const int64_t ai = (int64_t)a * 73856093LL;
    const int64_t bi = (int64_t)b * 19349663LL;
    const int64_t x = ai ^ bi;
    return (double)(int32_t)((uint64_t)x & 1023ULL) / 1023.0;
}

static void fillTriangle(Mkr2Run* r,
                         double x0, double y0, double x1, double y1, double x2, double y2,
                         double za, double zb, double zc,
                         uint32_t wa, uint32_t wb, uint32_t wc,
                         double tu0, double tu1, double tu2,
                         double tv0, double tv1, double tv2) {
    double area = ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0));
    if (std::fabs(area) < 1.0e-9) return;
    if (area < 0) {
        // two sided: the image swaps b and c (points, depths, words and grain coordinates) and retries
        double t;
        t = x1; x1 = x2; x2 = t;
        t = y1; y1 = y2; y2 = t;
        t = zb; zb = zc; zc = t;
        uint32_t u; u = wb; wb = wc; wc = u;
        t = tu1; tu1 = tu2; tu2 = t;
        t = tv1; tv1 = tv2; tv2 = t;
        area = ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0));
        if (std::fabs(area) < 1.0e-9) return;
    }
    r->stats[1] += 1;   // triangles

    const double xmin = x0 < (x1 < x2 ? x1 : x2) ? x0 : (x1 < x2 ? x1 : x2);
    const double xmax = x0 > (x1 > x2 ? x1 : x2) ? x0 : (x1 > x2 ? x1 : x2);
    const double ymin = y0 < (y1 < y2 ? y1 : y2) ? y0 : (y1 < y2 ? y1 : y2);
    const double ymax = y0 > (y1 > y2 ? y1 : y2) ? y0 : (y1 > y2 ? y1 : y2);
    int32_t minX = (int32_t)std::floor(xmin); if (minX < 0) minX = 0;
    int32_t maxX = (int32_t)std::ceil(xmax);  if (maxX > r->W - 1) maxX = r->W - 1;
    int32_t minY = (int32_t)std::floor(ymin); if (minY < 0) minY = 0;
    int32_t maxY = (int32_t)std::ceil(ymax);  if (maxY > r->H - 1) maxY = r->H - 1;
    if (minX > maxX || minY > maxY) return;

    const double inv = 1.0 / area;
    const double d0 = y1 - y2;
    const double d1 = y2 - y0;
    const double d2 = y0 - y1;
    const int32_t r0 = (int32_t)((wa >> 16) & 255), g0 = (int32_t)((wa >> 8) & 255), b0 = (int32_t)(wa & 255);
    const int32_t r1 = (int32_t)((wb >> 16) & 255), g1 = (int32_t)((wb >> 8) & 255), b1 = (int32_t)(wb & 255);
    const int32_t r2 = (int32_t)((wc >> 16) & 255), g2 = (int32_t)((wc >> 8) & 255), b2 = (int32_t)(wc & 255);
    const double amp = r->gAmp, fu = r->gFu, fv = r->gFv;
    double* depth = r->depth;

    for (int32_t y = minY; y <= maxY; ++y) {
        const double py = (double)y + 0.5;
        const double px = (double)minX + 0.5;
        double e0 = ((x2 - x1) * (py - y1)) - ((y2 - y1) * (px - x1));
        double e1 = ((x0 - x2) * (py - y2)) - ((y0 - y2) * (px - x2));
        double e2 = ((x1 - x0) * (py - y0)) - ((y1 - y0) * (px - x0));
        double zinv = ((e0 * za) + (e1 * zb) + (e2 * zc)) * inv;
        const double dzinv = ((d0 * za) + (d1 * zb) + (d2 * zc)) * inv;
        double rF = ((((double)r0 * e0) + ((double)r1 * e1) + ((double)r2 * e2)) * inv) * 65536.0;
        double gF = ((((double)g0 * e0) + ((double)g1 * e1) + ((double)g2 * e2)) * inv) * 65536.0;
        double bF = ((((double)b0 * e0) + ((double)b1 * e1) + ((double)b2 * e2)) * inv) * 65536.0;
        const double dr = ((((double)r0 * d0) + ((double)r1 * d1) + ((double)r2 * d2)) * inv) * 65536.0;
        const double dg = ((((double)g0 * d0) + ((double)g1 * d1) + ((double)g2 * d2)) * inv) * 65536.0;
        const double db = ((((double)b0 * d0) + ((double)b1 * d1) + ((double)b2 * d2)) * inv) * 65536.0;
        double uNow = 0.0, vNow = 0.0, du = 0.0, dv = 0.0;
        if (amp > 0.0) {
            uNow = ((tu0 * e0) + (tu1 * e1) + (tu2 * e2)) * inv;
            vNow = ((tv0 * e0) + (tv1 * e1) + (tv2 * e2)) * inv;
            du = ((tu0 * d0) + (tu1 * d1) + (tu2 * d2)) * inv;
            dv = ((tv0 * d0) + (tv1 * d1) + (tv2 * d2)) * inv;
        }
        const int32_t rowAt = y * r->W;
        uint8_t* row = r->out + (size_t)y * (size_t)r->stride;
        for (int32_t x = minX; x <= maxX; ++x) {
            if (e0 >= 0.0 && e1 >= 0.0 && e2 >= 0.0) {
                const int32_t at = rowAt + x;
                if (depth[at] < zinv) {
                    depth[at] = zinv;
                    int32_t rr = channel8(rF);
                    int32_t gg = channel8(gF);
                    int32_t bb = channel8(bF);
                    if (amp > 0.0) {
                        const double nz = grainHash(uNow, vNow, fu, fv);
                        const double mod = 1.0 + (amp * ((nz * 2.0) - 1.0));
                        rr = comp255((double)rr * mod);
                        gg = comp255((double)gg * mod);
                        bb = comp255((double)bb * mod);
                    }
                    putPixel(r, row + (size_t)x * 4, rr, gg, bb);
                    r->stats[0] += 1;   // drawn
                }
            }
            e0 += d0; e1 += d1; e2 += d2;
            zinv += dzinv;
            rF += dr; gF += dg; bF += db;
            if (amp > 0.0) { uNow += du; vNow += dv; }
        }
    }
}

// MK3DRasterizer>>fillRowsBand:...: the per-vertex words carry the classic colour, and the reflection
// band is evaluated at every pixel from the interpolated normal and view direction. Every expression is
// in the order the image uses: the same edge functions, the same association, the same rounding.
static void fillTriangleBand(Mkr2Run* r,
                             double x0, double y0, double x1, double y1, double x2, double y2,
                             double za, double zb, double zc,
                             uint32_t wa, uint32_t wb, uint32_t wc,
                             double tu0, double tu1, double tu2,
                             double tv0, double tv1, double tv2,
                             const double* na, const double* nb, const double* nc,
                             const double* va, const double* vb, const double* vc,
                             const double* ca, const double* cb, const double* cc,
                             double roughness) {
    double area = ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0));
    if (std::fabs(area) < 1.0e-9) return;
    if (area < 0) {
        double t;
        t = x1; x1 = x2; x2 = t;
        t = y1; y1 = y2; y2 = t;
        t = zb; zb = zc; zc = t;
        uint32_t u; u = wb; wb = wc; wc = u;
        t = tu1; tu1 = tu2; tu2 = t;
        t = tv1; tv1 = tv2; tv2 = t;
        const double* d;
        d = nb; nb = nc; nc = d;
        d = vb; vb = vc; vc = d;
        d = cb; cb = cc; cc = d;
        area = ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0));
        if (std::fabs(area) < 1.0e-9) return;
    }
    r->stats[1] += 1;

    const double xmin = x0 < (x1 < x2 ? x1 : x2) ? x0 : (x1 < x2 ? x1 : x2);
    const double xmax = x0 > (x1 > x2 ? x1 : x2) ? x0 : (x1 > x2 ? x1 : x2);
    const double ymin = y0 < (y1 < y2 ? y1 : y2) ? y0 : (y1 < y2 ? y1 : y2);
    const double ymax = y0 > (y1 > y2 ? y1 : y2) ? y0 : (y1 > y2 ? y1 : y2);
    int32_t minX = (int32_t)std::floor(xmin); if (minX < 0) minX = 0;
    int32_t maxX = (int32_t)std::ceil(xmax);  if (maxX > r->W - 1) maxX = r->W - 1;
    int32_t minY = (int32_t)std::floor(ymin); if (minY < 0) minY = 0;
    int32_t maxY = (int32_t)std::ceil(ymax);  if (maxY > r->H - 1) maxY = r->H - 1;
    if (minX > maxX || minY > maxY) return;

    const double inv = 1.0 / area;
    const double d0 = y1 - y2;
    const double d1 = y2 - y0;
    const double d2 = y0 - y1;
    const int32_t r0 = (int32_t)((wa >> 16) & 255), g0 = (int32_t)((wa >> 8) & 255), b0 = (int32_t)(wa & 255);
    const int32_t r1 = (int32_t)((wb >> 16) & 255), g1 = (int32_t)((wb >> 8) & 255), b1 = (int32_t)(wb & 255);
    const int32_t r2 = (int32_t)((wc >> 16) & 255), g2 = (int32_t)((wc >> 8) & 255), b2 = (int32_t)(wc & 255);
    const double amp = r->gAmp, fu = r->gFu, fv = r->gFv;
    double* depth = r->depth;

    for (int32_t y = minY; y <= maxY; ++y) {
        const double py = (double)y + 0.5;
        const double px = (double)minX + 0.5;
        double e0 = ((x2 - x1) * (py - y1)) - ((y2 - y1) * (px - x1));
        double e1 = ((x0 - x2) * (py - y2)) - ((y0 - y2) * (px - x2));
        double e2 = ((x1 - x0) * (py - y0)) - ((y1 - y0) * (px - x0));
        double zinv = ((e0 * za) + (e1 * zb) + (e2 * zc)) * inv;
        const double dzinv = ((d0 * za) + (d1 * zb) + (d2 * zc)) * inv;
        double rF = ((((double)r0 * e0) + ((double)r1 * e1) + ((double)r2 * e2)) * inv) * 65536.0;
        double gF = ((((double)g0 * e0) + ((double)g1 * e1) + ((double)g2 * e2)) * inv) * 65536.0;
        double bF = ((((double)b0 * e0) + ((double)b1 * e1) + ((double)b2 * e2)) * inv) * 65536.0;
        const double dr = ((((double)r0 * d0) + ((double)r1 * d1) + ((double)r2 * d2)) * inv) * 65536.0;
        const double dg = ((((double)g0 * d0) + ((double)g1 * d1) + ((double)g2 * d2)) * inv) * 65536.0;
        const double db = ((((double)b0 * d0) + ((double)b1 * d1) + ((double)b2 * d2)) * inv) * 65536.0;
        double uNow = 0.0, vNow = 0.0, du = 0.0, dv = 0.0;
        if (amp > 0.0) {
            uNow = ((tu0 * e0) + (tu1 * e1) + (tu2 * e2)) * inv;
            vNow = ((tv0 * e0) + (tv1 * e1) + (tv2 * e2)) * inv;
            du = ((tu0 * d0) + (tu1 * d1) + (tu2 * d2)) * inv;
            dv = ((tv0 * d0) + (tv1 * d1) + (tv2 * d2)) * inv;
        }
        const int32_t rowAt = y * r->W;
        uint8_t* row = r->out + (size_t)y * (size_t)r->stride;
        for (int32_t x = minX; x <= maxX; ++x) {
            if (e0 >= 0.0 && e1 >= 0.0 && e2 >= 0.0) {
                const int32_t at = rowAt + x;
                if (depth[at] < zinv) {
                    depth[at] = zinv;
                    int32_t rr = channel8(rF);
                    int32_t gg = channel8(gF);
                    int32_t bb = channel8(bF);
                    double nx = (((na[0] * e0) + (nb[0] * e1)) + (nc[0] * e2)) * inv;
                    double ny = (((na[1] * e0) + (nb[1] * e1)) + (nc[1] * e2)) * inv;
                    double nz = (((na[2] * e0) + (nb[2] * e1)) + (nc[2] * e2)) * inv;
                    const double nl = std::sqrt(((nx * nx) + (ny * ny)) + (nz * nz));
                    if (nl > 0.0) { nx = nx / nl; ny = ny / nl; nz = nz / nl; }
                    double vx = (((va[0] * e0) + (vb[0] * e1)) + (vc[0] * e2)) * inv;
                    double vy = (((va[1] * e0) + (vb[1] * e1)) + (vc[1] * e2)) * inv;
                    double vz = (((va[2] * e0) + (vb[2] * e1)) + (vc[2] * e2)) * inv;
                    const double vl = std::sqrt(((vx * vx) + (vy * vy)) + (vz * vz));
                    if (vl > 0.0) { vx = vx / vl; vy = vy / vl; vz = vz / vl; }
                    const double ndv = ((nx * vx) + (ny * vy)) + (nz * vz);
                    const double sc = 2.0 * ndv;
                    const double rdy = vy - (ny * sc);
                    const double t = (rdy - 0.10) / (0.015 + (roughness * 0.20));
                    double band = 0.0;
                    if (t <= 1.0 && t >= -1.0) {
                        const double u = 1.0 - (t * t);
                        band = (0.6 * (u * u)) * (1.0 - (0.6 * roughness));
                    }
                    if (band > 0.0) {
                        const double br = (((ca[0] * e0) + (cb[0] * e1)) + (cc[0] * e2)) * inv;
                        const double bg = (((ca[1] * e0) + (cb[1] * e1)) + (cc[1] * e2)) * inv;
                        const double bbv = (((ca[2] * e0) + (cb[2] * e1)) + (cc[2] * e2)) * inv;
                        rr = comp255((double)rr + ((band * br) * 255.0));
                        gg = comp255((double)gg + ((band * bg) * 255.0));
                        bb = comp255((double)bb + ((band * bbv) * 255.0));
                    }
                    if (amp > 0.0) {
                        const double nzh = grainHash(uNow, vNow, fu, fv);
                        const double mod = 1.0 + (amp * ((nzh * 2.0) - 1.0));
                        rr = comp255((double)rr * mod);
                        gg = comp255((double)gg * mod);
                        bb = comp255((double)bb * mod);
                    }
                    putPixel(r, row + (size_t)x * 4, rr, gg, bb);
                    r->stats[0] += 1;
                }
            }
            e0 += d0; e1 += d1; e2 += d2;
            zinv += dzinv;
            rF += dr; gF += dg; bF += db;
            if (amp > 0.0) { uNow += du; vNow += dv; }
        }
    }
}

// MK3DRasterizer>>uvFor:mesh: on the model space vertices of one face
static void uvForFace(const Mkr2Part* p, const int32_t* idx, int32_t n, double* uu, double* vv) {
    const double* vs = p->verts;
    const double ax = vs[idx[0] * 3 + 0], ay = vs[idx[0] * 3 + 1], az = vs[idx[0] * 3 + 2];
    const double bx = vs[idx[1] * 3 + 0], by = vs[idx[1] * 3 + 1], bz = vs[idx[1] * 3 + 2];
    const double cx = vs[idx[2] * 3 + 0], cy = vs[idx[2] * 3 + 1], cz = vs[idx[2] * 3 + 2];
    const double nx = std::fabs(((by - ay) * (cz - az)) - ((bz - az) * (cy - ay)));
    const double ny = std::fabs(((bz - az) * (cx - ax)) - ((bx - ax) * (cz - az)));
    const double nz = std::fabs(((bx - ax) * (cy - ay)) - ((by - ay) * (cx - ax)));
    int32_t mode;
    if (nz >= nx && nz >= ny) mode = 1;
    else if (nx >= ny) mode = 2;
    else mode = 3;
    for (int32_t k = 0; k < n; ++k) {
        const int32_t vi = idx[k];
        const double px = vs[vi * 3 + 0], py = vs[vi * 3 + 1], pz = vs[vi * 3 + 2];
        if (mode == 1) { uu[k] = px; vv[k] = py; }
        else if (mode == 2) { uu[k] = py; vv[k] = pz; }
        else { uu[k] = px; vv[k] = pz; }
    }
}

static int32_t ensureCap(Mkr2Ctx* c, int32_t need) {
    if (c->cap >= need) return 0;
    int32_t n = c->cap < 64 ? 64 : c->cap;
    while (n < need) n *= 2;
    double* p;
    p = (double*)std::realloc(c->wx, (size_t)n * sizeof(double)); if (!p) return -1; c->wx = p;
    p = (double*)std::realloc(c->wy, (size_t)n * sizeof(double)); if (!p) return -1; c->wy = p;
    p = (double*)std::realloc(c->wz, (size_t)n * sizeof(double)); if (!p) return -1; c->wz = p;
    p = (double*)std::realloc(c->sx, (size_t)n * sizeof(double)); if (!p) return -1; c->sx = p;
    p = (double*)std::realloc(c->sy, (size_t)n * sizeof(double)); if (!p) return -1; c->sy = p;
    p = (double*)std::realloc(c->dep, (size_t)n * sizeof(double)); if (!p) return -1; c->dep = p;
    p = (double*)std::realloc(c->uu, (size_t)n * sizeof(double)); if (!p) return -1; c->uu = p;
    p = (double*)std::realloc(c->vv, (size_t)n * sizeof(double)); if (!p) return -1; c->vv = p;
    p = (double*)std::realloc(c->vd, (size_t)n * 3 * sizeof(double)); if (!p) return -1; c->vd = p;
    uint32_t* w = (uint32_t*)std::realloc(c->words, (size_t)n * sizeof(uint32_t)); if (!w) return -1; c->words = w;
    uint8_t* o = (uint8_t*)std::realloc(c->ok, (size_t)n); if (!o) return -1; c->ok = o;
    c->cap = n;
    return 0;
}

// project n points exactly as MK3DCamera>>project: does, so the parity harness can check the
// projection on its own: out is 3 doubles per point (x, y, lastDepth), ok is 1 when the point was in
// front of the near plane.
static void projectAll(const Mkr2Frame* f, const double* xyz, int32_t n, double* out, uint8_t* ok) {
    Mkr2Cam c;
    loadCamera(f, &c);
    for (int32_t i = 0; i < n; ++i) {
        double sx = 0.0, sy = 0.0, last = 0.0;
        const int vis = projectPoint(f, &c, xyz[i * 3 + 0], xyz[i * 3 + 1], xyz[i * 3 + 2], &sx, &sy, &last);
        out[i * 3 + 0] = sx;
        out[i * 3 + 1] = sy;
        out[i * 3 + 2] = last;
        ok[i] = (uint8_t)vis;
    }
}

// the part loop: every part of f is projected, shaded and filled into a depth buffer and pixel memory.
// Since round 35 those two buffers are arguments rather than the context's own, because the mixed
// route hands this loop the reference path's frame: the parts the native path accepts and the parts
// it refuses then land in one depth buffer, in scene order, and the frame is the one the reference
// path alone would have drawn. first and count pick the run of parts to draw, so a caller that
// interleaves the two paths calls this once per run. Nothing here allocates or clears a buffer: the
// caller owns them and the clearing is renderFrame2's or the image's.
static int32_t renderParts(Mkr2Ctx* ctx, const Mkr2Frame* f, double* depth, uint8_t* out,
                           int32_t stride, int32_t first, int32_t count) {
    const int32_t W = f->width, H = f->height;
    Mkr2Run run;
    run.ctx = ctx; run.W = W; run.H = H;
    run.bgra = (f->flags & MKR2_OUT_BGRA) != 0;
    run.out = out; run.depth = depth; run.stats = f->stats;
    run.stride = stride > 0 ? stride : W * 4;
    run.gAmp = 0.0; run.gFu = 0.0; run.gFv = 0.0;

    Mkr2Cam cam;
    loadCamera(f, &cam);

    Mkr2Light L;
    L.light[0] = f->light[0]; L.light[1] = f->light[1]; L.light[2] = f->light[2];
    L.fill[0] = f->fill[0]; L.fill[1] = f->fill[1]; L.fill[2] = f->fill[2];
    L.eye[0] = cam.eye[0]; L.eye[1] = cam.eye[1]; L.eye[2] = cam.eye[2];
    L.ambient = f->ambient; L.diffuse = f->diffuse; L.fillStrength = f->fillStrength;
    L.rimStrength = f->rimStrength; L.specular = f->specular; L.shininess = f->shininess;
    L.studio = f->studio;

    // the per-pixel band is a studio-only term: classic never carries a band, so asking for the pixel
    // evaluation in classic changes nothing, exactly as MK3DRenderer>>bandPerPixel says
    const int bandPixel = (f->band != 0) && (f->studio != 0);

    const Mkr2Part* parts = (const Mkr2Part*)f->parts;
    for (int32_t pi = first; pi < first + count; ++pi) {
        const Mkr2Part* p = &parts[pi];
        if (!p->verts || !p->faceStart || !p->faceIdx) { f->stats[4] += 1; continue; }
        if (p->alpha <= 0.02) { f->stats[3] += 1; continue; }
        if (p->nverts <= 0 || p->nfaces <= 0) { f->stats[3] += 1; continue; }
        if (ensureCap(ctx, p->nverts) != 0) return -3;

        // worldVertices:explode: -- rotate X then Y then Z, then add off
        const double cxr = p->rotCos[0], sxr = p->rotSin[0];
        const double cyr = p->rotCos[1], syr = p->rotSin[1];
        const double czr = p->rotCos[2], szr = p->rotSin[2];
        const double offx = p->pos[0] + (p->explodeDir[0] * p->explodeAmount);
        const double offy = p->pos[1] + (p->explodeDir[1] * p->explodeAmount);
        const double offz = p->pos[2] + (p->explodeDir[2] * p->explodeAmount);
        for (int32_t i = 0; i < p->nverts; ++i) {
            const double x = p->verts[i * 3 + 0], y = p->verts[i * 3 + 1], z = p->verts[i * 3 + 2];
            const double ax = x;
            const double ay = (y * cxr) - (z * sxr);
            const double az = (y * sxr) + (z * cxr);
            const double bx = (ax * cyr) + (az * syr);
            const double by = ay;
            const double bz = (az * cyr) - (ax * syr);
            const double rx = (bx * czr) - (by * szr);
            const double ry = (bx * szr) + (by * czr);
            ctx->wx[i] = rx + offx;
            ctx->wy[i] = ry + offy;
            ctx->wz[i] = bz + offz;
        }
        // project every vertex and keep 1/depth (the image keeps lastDepth even for a nil point)
        for (int32_t i = 0; i < p->nverts; ++i) {
            double last = 0.0;
            ctx->ok[i] = (uint8_t)projectPoint(f, &cam, ctx->wx[i], ctx->wy[i], ctx->wz[i],
                                               &ctx->sx[i], &ctx->sy[i], &last);
            ctx->dep[i] = 1.0 / (last >= 1.0e-6 ? last : 1.0e-6);
        }
        // the AO buffer is per vertex and in model space, so it needs no rotation with the part
        const int useAo = f->ao != 0 && p->ao != NULL;
        // the per-pixel band interpolates the unit view direction, so it needs one per vertex
        if (bandPixel && p->smooth != 0 && p->normals != NULL) {
            for (int32_t i = 0; i < p->nverts; ++i) {
                double dx = ctx->wx[i] - cam.eye[0], dy = ctx->wy[i] - cam.eye[1], dz = ctx->wz[i] - cam.eye[2];
                normalize3(&dx, &dy, &dz);
                ctx->vd[i * 3 + 0] = dx; ctx->vd[i * 3 + 1] = dy; ctx->vd[i * 3 + 2] = dz;
            }
        }
        // vertexWords: one lit colour per vertex, once per part (Gouraud), or the flat part colour
        const int smooth = p->smooth != 0 && p->normals != NULL;
        if (smooth) {
            for (int32_t i = 0; i < p->nverts; ++i) {
                const double br = p->colors ? p->colors[i * 3 + 0] : p->color[0];
                const double bg = p->colors ? p->colors[i * 3 + 1] : p->color[1];
                const double bb = p->colors ? p->colors[i * 3 + 2] : p->color[2];
                const double ao = useAo ? p->ao[i] : 1.0;
                ctx->words[i] = shadeWordC(&L, p->normals[i * 3 + 0], p->normals[i * 3 + 1], p->normals[i * 3 + 2],
                                           ctx->wx[i], ctx->wy[i], ctx->wz[i], br, bg, bb, p->roughness, ao,
                                           bandPixel ? 0 : 1);
            }
        }
        run.gAmp = p->grainAmp;
        run.gFu = p->grainFu;
        run.gFv = p->grainFv;
        for (int32_t fi = 0; fi < p->nfaces; ++fi) {
            const int32_t s0 = p->faceStart[fi], s1 = p->faceStart[fi + 1];
            const int32_t n = s1 - s0;
            if (n < 3) { f->stats[2] += 1; continue; }
            const int32_t* idx = p->faceIdx + s0;
            bool allOk = true;
            for (int32_t k = 0; k < n; ++k) {
                const int32_t vi = idx[k];
                if (vi < 0 || vi >= p->nverts) { allOk = false; break; }
                if (!ctx->ok[vi]) { allOk = false; break; }
            }
            if (!allOk || p->alpha < 1.0) { f->stats[2] += 1; continue; }
            // normalOf:verts: and centerOf:verts: on the world vertices
            const double ax = ctx->wx[idx[0]], ay = ctx->wy[idx[0]], az = ctx->wz[idx[0]];
            double ux = ctx->wx[idx[1]] - ax, uy = ctx->wy[idx[1]] - ay, uz = ctx->wz[idx[1]] - az;
            double vx = ctx->wx[idx[2]] - ax, vy = ctx->wy[idx[2]] - ay, vz = ctx->wz[idx[2]] - az;
            double nx = (uy * vz) - (uz * vy);
            double ny = (uz * vx) - (ux * vz);
            double nz = (ux * vy) - (uy * vx);
            normalize3(&nx, &ny, &nz);
            double sx0 = 0.0, sy0 = 0.0, sz0 = 0.0;
            for (int32_t k = 0; k < n; ++k) {
                sx0 = sx0 + ctx->wx[idx[k]];
                sy0 = sy0 + ctx->wy[idx[k]];
                sz0 = sz0 + ctx->wz[idx[k]];
            }
            const double invn = 1.0 / (double)n;
            const double ctx2 = sx0 * invn, cty2 = sy0 * invn, ctz2 = sz0 * invn;
            const double sees = ((ctx2 - cam.eye[0]) * nx) + ((cty2 - cam.eye[1]) * ny) + ((ctz2 - cam.eye[2]) * nz);
            if (!(sees < 0.0)) continue;
            if (p->grainAmp > 0.0) uvForFace(p, idx, n, ctx->uu, ctx->vv);
            uint32_t flatWord = 0;
            if (!smooth) {
                // MK3DMesh>>aoForFace: the mean of the face's vertex values, summed in face order
                double aoFlat = 1.0;
                if (useAo) {
                    double sum = 0.0;
                    for (int32_t k = 0; k < n; ++k) sum = sum + p->ao[idx[k]];
                    aoFlat = sum / (double)n;
                }
                flatWord = shadeFlatWordC(&L, nx, ny, nz, ctx2, cty2, ctz2,
                                          p->color[0], p->color[1], p->color[2], p->alpha, p->roughness, aoFlat);
            }
            for (int32_t k = 1; k + 1 < n; ++k) {
                const int32_t i0 = idx[0], i1 = idx[k], i2 = idx[k + 1];
                const uint32_t w0 = smooth ? ctx->words[i0] : flatWord;
                const uint32_t w1 = smooth ? ctx->words[i1] : flatWord;
                const uint32_t w2 = smooth ? ctx->words[i2] : flatWord;
                if (bandPixel) {
                    const double* base0 = p->colors ? p->colors + i0 * 3 : p->color;
                    const double* base1 = p->colors ? p->colors + i1 * 3 : p->color;
                    const double* base2 = p->colors ? p->colors + i2 * 3 : p->color;
                    fillTriangleBand(&run,
                             ctx->sx[i0], ctx->sy[i0], ctx->sx[i1], ctx->sy[i1], ctx->sx[i2], ctx->sy[i2],
                             ctx->dep[i0], ctx->dep[i1], ctx->dep[i2],
                             w0, w1, w2,
                             ctx->uu[0], ctx->uu[k], ctx->uu[k + 1],
                             ctx->vv[0], ctx->vv[k], ctx->vv[k + 1],
                             p->normals + i0 * 3, p->normals + i1 * 3, p->normals + i2 * 3,
                             ctx->vd + i0 * 3, ctx->vd + i1 * 3, ctx->vd + i2 * 3,
                             base0, base1, base2, p->roughness);
                } else {
                    fillTriangle(&run,
                             ctx->sx[i0], ctx->sy[i0], ctx->sx[i1], ctx->sy[i1], ctx->sx[i2], ctx->sy[i2],
                             ctx->dep[i0], ctx->dep[i1], ctx->dep[i2],
                             w0, w1, w2,
                             ctx->uu[0], ctx->uu[k], ctx->uu[k + 1],
                             ctx->vv[0], ctx->vv[k], ctx->vv[k + 1]);
                }
            }
        }
    }
    return 0;
}
static int32_t renderFrame2(Mkr2Ctx* ctx, const Mkr2Frame* f) {
    if (!ctx || !f || !f->out || !f->stats) return -1;
    if (f->samples != 1) return -11;                    // aa lives in the image's own downscale
    const int32_t W = f->width, H = f->height;
    if (W <= 0 || H <= 0 || W > MKR2_MAX_DIM || H > MKR2_MAX_DIM) return -2;
    if (ctx->w != W || ctx->h != H) {
        double* d = (double*)std::realloc(ctx->depth, (size_t)W * (size_t)H * sizeof(double));
        if (!d) return -3;
        ctx->depth = d; ctx->w = W; ctx->h = H;
    }
    std::memset(ctx->depth, 0, (size_t)W * (size_t)H * sizeof(double));
    // a direct frame writes into a live surface: clearing it would erase what is already there, and
    // every pixel the fill does not draw has to keep the surface's own content, exactly as the blit
    // path's transparent pixels leave the canvas alone
    const int direct = (f->flags & MKR2_DIRECT) != 0;
    if (!direct) std::memset(f->out, 0, (size_t)W * (size_t)H * 4);
    return renderParts(ctx, f, ctx->depth, f->out, f->stride, 0, f->nparts);
}

extern "C" {


int32_t mkr2_project(const Mkr2Frame* f, const double* xyz, int32_t n, double* out, uint8_t* ok) {
    if (!f || !xyz || !out || !ok || n < 0) return -1;
    try { projectAll(f, xyz, n, out, ok); } catch (...) { return -9; }
    return 0;
}

void* mkr2_open(int32_t width, int32_t height) {
    Mkr2Ctx* c = (Mkr2Ctx*)std::calloc(1, sizeof(Mkr2Ctx));
    if (!c) return NULL;
    c->w = width; c->h = height; c->cap = 0;
    if (width > 0 && height > 0) {
        c->depth = (double*)std::calloc((size_t)width * (size_t)height, sizeof(double));
        if (!c->depth) { std::free(c); return NULL; }
    }
    return c;
}

void mkr2_close(void* p) {
    Mkr2Ctx* c = (Mkr2Ctx*)p;
    if (!c) return;
    std::free(c->depth);
    std::free(c->wx); std::free(c->wy); std::free(c->wz);
    std::free(c->sx); std::free(c->sy); std::free(c->dep);
    std::free(c->uu); std::free(c->vv); std::free(c->vd); std::free(c->words); std::free(c->ok);
    std::free(c);
}

// Round 35: the same part loop into a frame this library does not own. The mixed route draws the parts
// the native path accepts with this call and the parts it refuses with the image's reference path,
// into one depth buffer (double, 1/z, w*h) and one pixel buffer (4 bytes each, the caller's order),
// so occlusion between the two sets of parts is decided once, by the same comparisons. Neither buffer
// is allocated or cleared here; the caller clears them once per frame and the run's parts are drawn in
// the order the frame record lists them.
int32_t mkr2_frame_into(void* p, const Mkr2Frame* f, void* depth, void* out, int32_t stride,
                        int32_t first, int32_t count) {
    int32_t r = -9;
    try {
        if (!p || !f || !depth || !out) return -1;
        if (f->samples != 1) return -11;
        const int32_t W = f->width, H = f->height;
        if (W <= 0 || H <= 0 || W > MKR2_MAX_DIM || H > MKR2_MAX_DIM) return -2;
        if (first < 0 || count < 0 || first + count > f->nparts) return -5;
        r = renderParts((Mkr2Ctx*)p, f, (double*)depth, (uint8_t*)out, stride, first, count);
    } catch (const std::bad_alloc&) {
        r = -3;
    } catch (...) {
        r = -9;
    }
    if (f && f->stats) f->stats[5] = r;
    return r;
}

int32_t mkr2_frame(void* p, const Mkr2Frame* f) {
    int32_t r = -9;
    try {
        if (f && f->stats) std::memset(f->stats, 0, 6 * sizeof(int32_t));
        r = renderFrame2((Mkr2Ctx*)p, f);
    } catch (const std::bad_alloc&) {
        r = -3;
    } catch (...) {
        r = -9;
    }
    if (f && f->stats) f->stats[5] = r;
    return r;
}

// Round 31: the downscale of a supersampled frame, as one entry point instead of an image side pass.
// A frame drawn at n times the canvas size is averaged back down n x n at a time, per byte, with
// rounding at half. The four bytes are averaged independently: the buffer's byte order is the
// caller's business and this must not assume one.
int32_t mkr2_resolve(const uint8_t* src, int32_t sw, int32_t sh,
                     uint8_t* dst, int32_t dw, int32_t dh, int32_t n) {
    if (!src || !dst || n < 2 || sw <= 0 || sh <= 0 || dw <= 0 || dh <= 0) return -1;
    if (sw != dw * n || sh != dh * n) return -2;
    const int32_t area = n * n;
    for (int32_t y = 0; y < dh; ++y) {
        for (int32_t x = 0; x < dw; ++x) {
            uint32_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
            for (int32_t j = 0; j < n; ++j) {
                const uint8_t* row = src + (((size_t)(y * n + j) * (size_t)sw) + (size_t)x * (size_t)n) * 4;
                for (int32_t i = 0; i < n; ++i) {
                    s0 += row[i * 4 + 0]; s1 += row[i * 4 + 1];
                    s2 += row[i * 4 + 2]; s3 += row[i * 4 + 3];
                }
            }
            uint8_t* o = dst + (((size_t)y * (size_t)dw) + (size_t)x) * 4;
            o[0] = (uint8_t)((s0 + (uint32_t)(area / 2)) / (uint32_t)area);
            o[1] = (uint8_t)((s1 + (uint32_t)(area / 2)) / (uint32_t)area);
            o[2] = (uint8_t)((s2 + (uint32_t)(area / 2)) / (uint32_t)area);
            o[3] = (uint8_t)((s3 + (uint32_t)(area / 2)) / (uint32_t)area);
        }
    }
    return 0;
}

}  // extern "C"
