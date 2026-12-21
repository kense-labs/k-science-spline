namespace science_spline;

import std;
import .internal.science_spline_core;

struct SplineEval {
    ok:                bool = false,
    rc:                i64  = 0,
    value:             f64  = 0.0,
    second_deriv_ends: f64  = 0.0,
}

inline fn spline_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "need 3..12 matching knots"; }
    if rc == 2 { return "knots must be strictly increasing"; }
    return "query point outside spline domain";
}

inline fn fit_curve(xs: const f64[:], ys: const f64[:], x: f64) -> SplineEval {
    let n = xs.len;
    if n < 3 || n > 12 || ys.len != n {
        return SplineEval { ok: false, rc: 1, .. };
    }
    for i in 1..n {
        if xs[i] <= xs[i - 1] {
            return SplineEval { ok: false, rc: 2, .. };
        }
    }
    if x < xs[0] || x > xs[n - 1] {
        return SplineEval { ok: false, rc: 3, .. };
    }
    var lx: f64[16] = [0.0; 16];
    var ly: f64[16] = [0.0; 16];
    for i in 0..n { lx[i & 15] = xs[i]; ly[i & 15] = ys[i]; }
    var h: f64[16] = [0.0; 16];
    for i in 0..(n - 1) { h[i & 15] = lx[(i + 1) & 15] - lx[i & 15]; }
    var a: f64[16] = [0.0; 16];
    var b: f64[16] = [0.0; 16];
    var c: f64[16] = [0.0; 16];
    var d: f64[16] = [0.0; 16];
    b[0] = 1.0;
    b[(n - 1) & 15] = 1.0;
    for i in 1..(n - 1) {
        let ii = i & 15;
        let ip = (i - 1) & 15;
        let inx = (i + 1) & 15;
        a[ii] = h[ip];
        b[ii] = 2.0 * (h[ip] + h[ii]);
        c[ii] = h[ii];
        d[ii] = 3.0 * ((ly[inx] - ly[ii]) / h[ii] - (ly[ii] - ly[ip]) / h[ip]);
    }
    var m: f64[16] = [0.0; 16];
    science_spline_core::thomas_solve(a, b, c, d, m, n);

    var seg: i64 = 0;
    for i in 0..(n - 1) {
        if x >= lx[i & 15] && x <= lx[(i + 1) & 15] { seg = i; break; }
    }
    let s0 = seg & 15;
    let s1 = (seg + 1) & 15;
    let t = x - lx[s0];
    let hi = h[s0];
    let coef_b = (ly[s1] - ly[s0]) / hi - hi * (2.0 * m[s0] + m[s1]) / 3.0;
    let coef_d = (m[s1] - m[s0]) / (3.0 * hi);
    let val = ly[s0] + coef_b * t + m[s0] * t * t + coef_d * t * t * t;
    return SplineEval { ok: true, rc: 0, value: val, second_deriv_ends: m[0] + m[(n - 1) & 15] };
}
