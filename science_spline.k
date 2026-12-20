namespace science_spline;

import std;
import .internal.science_spline_core;

struct SplineEval {
    ok:                bool = false,
    rc:                i64  = 0,
    value:             f64  = 0.0,
    second_deriv_ends: f64  = 0.0,
}

fn spline_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "need 3..12 matching knots"; }
    if rc == 2 { return "knots must be strictly increasing"; }
    return "query point outside spline domain";
}

fn fit_curve(xs: const f64[:], ys: const f64[:], x: f64) -> SplineEval {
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
    var h: f64[12] = [0.0; 12];
    for i in 0..(n - 1) { h[i] = xs[i + 1] - xs[i]; }
    var a: f64[12] = [0.0; 12];
    var b: f64[12] = [0.0; 12];
    var c: f64[12] = [0.0; 12];
    var d: f64[12] = [0.0; 12];
    b[0] = 1.0;
    b[n - 1] = 1.0;
    for i in 1..(n - 1) {
        a[i] = h[i - 1];
        b[i] = 2.0 * (h[i - 1] + h[i]);
        c[i] = h[i];
        d[i] = 3.0 * ((ys[i + 1] - ys[i]) / h[i] - (ys[i] - ys[i - 1]) / h[i - 1]);
    }
    var m: f64[12] = [0.0; 12];
    science_spline_core::thomas_solve(a[..], b[..], c[..], d[..], m[..], n);

    var seg: i64 = 0;
    for i in 0..(n - 1) {
        if x >= xs[i] && x <= xs[i + 1] { seg = i; break; }
    }
    let t = x - xs[seg];
    let hi = h[seg];
    let coef_b = (ys[seg + 1] - ys[seg]) / hi - hi * (2.0 * m[seg] + m[seg + 1]) / 3.0;
    let coef_d = (m[seg + 1] - m[seg]) / (3.0 * hi);
    let val = ys[seg] + coef_b * t + m[seg] * t * t + coef_d * t * t * t;
    return SplineEval { ok: true, rc: 0, value: val, second_deriv_ends: m[0] + m[n - 1] };
}
