import std;
import integration_searchconsole from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let sites = ["sc-domain:k.io", "ftp://bad"];
    let rlims = [0, 1000, 25000, 25001];
    for si in 2 {
        for ri in 4 {
            for lim429 in 2 {
                let st = if lim429 == 1 { 429 } else { 200 };
                let r = integration_searchconsole::query_stats(sites[si], 10, 20, 500, 0, rlims[ri], st, 15);
                let ok_in = si == 0 && rlims[ri] >= 1 && rlims[ri] <= 25000;
                let exp = ok_in && lim429 == 0;
                let post = if exp {
                    r.rc == 0 && r.rows == 500 && !r.has_next
                } else if ok_in && lim429 == 1 {
                    r.rc == 3 && r.retry_after_sec == 15
                } else {
                    r.rc != 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
