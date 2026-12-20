import std;
import math;
import science_spline from "..";

fn main() {
    let xs = [0.0, 1.0, 2.0, 3.0];
    let ys = [2.0, 5.0, 8.0, 11.0];
    let r = science_spline::fit_curve(xs[..], ys[..], 1.5);
    assert(r.ok && abs(r.value - 6.5) < 1.0e-11 && abs(r.second_deriv_ends) < 1.0e-12);

    let short_x = [0.0, 1.0];
    let short_y = [0.0, 1.0];
    let bad = science_spline::fit_curve(short_x[..], short_y[..], 0.5);
    assert(!bad.ok && bad.rc == 1);
    assert(science_spline::spline_diagnostic(bad.rc) == "need 3..12 matching knots");

    let ys2 = [0.0, 1.0, 4.0, 9.0];
    let r2 = science_spline::fit_curve(xs[..], ys2[..], 2.0);
    assert(r2.ok && abs(r2.value - 4.0) < 1.0e-12);
    print("E2E OK");
}
