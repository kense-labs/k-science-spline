import std;
import math;
import science_spline from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [2, 3, 6, 12];
    for ni in 0..4 {
        let n = ns[ni];
        var xs: f64[>..] = [];
        var ys: f64[>..] = [];
        for i in 0..n {
            xs.push(i * 1.0);
            ys.push(3.0 * (i * 1.0) + 1.0);
        }
        for q_i in 0..3 {
            let x = if q_i == 0 { -0.5 } else if q_i == 1 { 0.5 } else { (n - 1) * 1.0 };
            let res = science_spline::fit_curve(xs[..], ys[..], x);
            let exp = n >= 3 && n <= 12 && x >= 0.0 && x <= (n - 1) * 1.0;
            let post = if exp {
                res.rc == 0 && abs(res.value - (3.0 * x + 1.0)) < 1.0e-10 && abs(res.second_deriv_ends) < 1.0e-12
            } else {
                res.rc > 0
            };
            law(idx, exp, res.ok, post);
            idx += 1;
        }
    }
}
