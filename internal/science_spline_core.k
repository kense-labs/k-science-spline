namespace science_spline_core;

import std;

inline fn thomas_solve(a: const f64[16]&, b: const f64[16]&, c: const f64[16]&, d: const f64[16]&, x: f64[16]&, n: i64) {
    var cp: f64[16] = [0.0; 16];
    var dp: f64[16] = [0.0; 16];
    cp[0] = c[0] / b[0];
    dp[0] = d[0] / b[0];
    for i in 1..n {
        let ii = i & 15;
        let ip = (i - 1) & 15;
        let m = 1.0 / (b[ii] - a[ii] * cp[ip]);
        cp[ii] = c[ii] * m;
        dp[ii] = (d[ii] - a[ii] * dp[ip]) * m;
    }
    x[(n - 1) & 15] = dp[(n - 1) & 15];
    var i = n - 2;
    while i >= 0 {
        let ii = i & 15;
        x[ii] = dp[ii] - cp[ii] * x[(i + 1) & 15];
        i -= 1;
    }
}
