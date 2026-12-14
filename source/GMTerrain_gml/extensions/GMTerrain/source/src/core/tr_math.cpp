// Constants and polynomials: fdlibm (Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved. Permission to
// use, copy, modify, and distribute this software is freely granted, provided that this notice is preserved.)
#include "tr_math.h"

#include <cmath>
#include <cstring>

namespace gmterrain
{
    namespace
    {
        // sin / cos of x + y for |x| <= pi/4 (y: the tail of x)
        double k_sin(double x, double y)
        {
            const double z = x * x, w = z * z;
            const double r = 8.33333333332248946124e-03 + z * (-1.98412698298579493134e-04 + z * 2.75573137070700676789e-06)
                           + z * w * (-2.50507602534068634195e-08 + z * 1.58969099521155010221e-10);
            const double v = z * x;
            return x - ((z * (0.5 * y - v * r) - y) - v * -1.66666666666666324348e-01);
        }

        double k_cos(double x, double y)
        {
            const double z = x * x, w0 = z * z;
            const double r = z * (4.16666666666666019037e-02 + z * (-1.38888888888741095749e-03 + z * 2.48015872894767294178e-05))
                           + w0 * w0 * (-2.75573143513906633035e-07 + z * (2.08757232129817482790e-09 + z * -1.13596475577881948265e-11));
            const double hz = 0.5 * z, w = 1.0 - hz;
            return w + (((1.0 - w) - hz) + (z * r - x * y));
        }

        // x = n * pi/2 + (hi + lo)
        int reduce(double x, double& hi, double& lo)
        {
            const std::int64_t n = round_i64(x * 6.36619772367581382433e-01);
            const double fn = static_cast<double>(n);
            const double r = x - fn * 1.57079632673412561417e+00;
            const double w = fn * 6.07710050650619224932e-11;
            hi = r - w;
            lo = (r - hi) - w;
            return static_cast<int>(n & 3);
        }

        double det_atan(double x)
        {
            static const double hi[] = { 4.63647609000806093515e-01, 7.85398163397448278999e-01, 9.82793723247329054082e-01, 1.57079632679489655800e+00 };
            static const double lo[] = { 2.26987774529616870924e-17, 3.06161699786838301793e-17, 1.39033110312309984516e-17, 6.12323399573676603587e-17 };
            static const double a[] = { 3.33333333333329318027e-01, -1.99999999998764832476e-01, 1.42857142725034663711e-01, -1.11111104054623557880e-01,
                                        9.09088713343650656196e-02, -7.69187620504482999495e-02, 6.66107313738753120669e-02, -5.83357013379057348645e-02,
                                        4.97687799461593236017e-02, -3.65315727442169155270e-02, 1.62858201153657823623e-02 };
            const bool neg = x < 0;
            if (neg) x = -x;
            int id = -1;
            if (x >= 1.0e18) return neg ? -hi[3] : hi[3];
            if (x >= 0.4375)
            {
                if (x < 0.6875) { id = 0; x = (2.0 * x - 1.0) / (2.0 + x); }
                else if (x < 1.1875) { id = 1; x = (x - 1.0) / (x + 1.0); }
                else if (x < 2.4375) { id = 2; x = (x - 1.5) / (1.0 + 1.5 * x); }
                else { id = 3; x = -1.0 / x; }
            }
            const double z = x * x, w = z * z;
            const double s1 = z * (a[0] + w * (a[2] + w * (a[4] + w * (a[6] + w * (a[8] + w * a[10])))));
            const double s2 = w * (a[1] + w * (a[3] + w * (a[5] + w * (a[7] + w * a[9]))));
            const double r = id < 0 ? x - x * (s1 + s2) : hi[id] - ((x * (s1 + s2) - lo[id]) - x);
            return neg ? -r : r;
        }
    }  // namespace

    double det_sin(double x)
    {
        double hi, lo;
        switch (reduce(x, hi, lo))
        {
            case 0: return k_sin(hi, lo);
            case 1: return k_cos(hi, lo);
            case 2: return -k_sin(hi, lo);
            default: return -k_cos(hi, lo);
        }
    }

    double det_cos(double x)
    {
        double hi, lo;
        switch (reduce(x, hi, lo))
        {
            case 0: return k_cos(hi, lo);
            case 1: return -k_sin(hi, lo);
            case 2: return -k_cos(hi, lo);
            default: return k_sin(hi, lo);
        }
    }

    double det_atan2(double y, double x)
    {
        if (x == 0.0 && y == 0.0) return 0.0;
        if (x == 0.0) return y > 0.0 ? kPi / 2 : -kPi / 2;
        const double a = det_atan(std::fabs(y / x));
        if (x > 0.0) return y < 0.0 ? -a : a;
        return y < 0.0 ? a - kPi : kPi - a;
    }

    double det_acos(double x)
    {
        if (x >= 1.0) return 0.0;
        if (x <= -1.0) return kPi;
        return det_atan2(std::sqrt((1.0 - x) * (1.0 + x)), x);
    }

    double det_log(double x)
    {
        // x = 2^k * (1 + f), sqrt(2)/2 < 1 + f < sqrt(2)
        std::uint64_t bits;
        std::memcpy(&bits, &x, 8);
        if (!(x > 0.0) || (bits >> 52) == 0 || (bits >> 52) >= 0x7ff) return 0.0;
        int k = static_cast<int>(bits >> 52) - 1023;
        bits = (bits & 0x000fffffffffffffull) | 0x3ff0000000000000ull;
        double m;
        std::memcpy(&m, &bits, 8);
        if (m > 1.41421356237309504880) { m *= 0.5; k++; }
        const double f = m - 1.0, hfsq = 0.5 * f * f, s = f / (2.0 + f), z = s * s, w = z * z;
        const double t1 = w * (3.999999999940941908e-01 + w * (2.222219843214978396e-01 + w * 1.531383769920937332e-01));
        const double t2 = z * (6.666666666666735130e-01 + w * (2.857142874366239149e-01 + w * (1.818357216161805012e-01 + w * 1.479819860511658591e-01)));
        const double dk = static_cast<double>(k);
        return dk * 6.93147180369123816490e-01 - ((hfsq - (s * (hfsq + t2 + t1) + dk * 1.90821492927058770002e-10)) - f);
    }
}  // namespace gmterrain
