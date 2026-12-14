// GMTerrain core (from GMProcGen): maths with the same result, bit for bit, on every platform.
//
// + - * / and sqrt are exact in IEEE 754, so they already match everywhere, as long as the compiler does not fuse
// a * b + c into one rounding: build every file with -ffp-contract=off (clang / gcc) or /fp:precise (MSVC),
// sin, cos, log... come from the C library, which differs between platforms, so this file has its
// own (the well-known fdlibm polynomials, good to about 1 unit in the last place).
#pragma once

#include <cstdint>

namespace gmterrain
{
    double det_sin(double x);  // |x| up to about 1e5
    double det_cos(double x);
    double det_atan2(double y, double x);
    double det_acos(double x);
    double det_log(double x);  // x > 0

    constexpr double kPi = 3.14159265358979323846;

    // Round to the nearest integer, halves away from zero; 0 for NaN, clamped to +-9e18
    inline std::int64_t round_i64(double v)
    {
        if (!(v > -9.0e18)) return v <= -9.0e18 ? INT64_MIN / 2 : 0;
        if (v > 9.0e18) return INT64_MAX / 2;
        const std::int64_t t = static_cast<std::int64_t>(v);
        const double f = v - static_cast<double>(t);
        if (f >= 0.5) return t + 1;
        if (f <= -0.5) return t - 1;
        return t;
    }
}  // namespace gmterrain
