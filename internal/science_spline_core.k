namespace science_spline_core;

import std;

fn thomas_solve(a: const f64[:], b: const f64[:], c: const f64[:], d: const f64[:], x: f64[:], n: i64) {
    var cp: f64[12] = [0.0; 12];
    var dp: f64[12] = [0.0; 12];
    cp[0] = c[0] / b[0];
    dp[0] = d[0] / b[0];
    for i in 1..n {
        let m = 1.0 / (b[i] - a[i] * cp[i - 1]);
        cp[i] = c[i] * m;
        dp[i] = (d[i] - a[i] * dp[i - 1]) * m;
    }
    x[n - 1] = dp[n - 1];
    var i = n - 2;
    while i >= 0 {
        x[i] = dp[i] - cp[i] * x[i + 1];
        i -= 1;
    }
}
