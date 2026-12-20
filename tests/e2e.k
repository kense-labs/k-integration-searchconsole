import std;
import integration_searchconsole from "..";

fn main() {
    // 01: valid sc-domain and https property queries
    let r1 = integration_searchconsole::query_stats("sc-domain:kense.dev", 20260101, 20260131, 30000, 0, 25000, 200, 0);
    assert(r1.ok && r1.rows == 25000 && r1.has_next && r1.next_start_row == 25000);
    let r2 = integration_searchconsole::query_stats("https://kense.dev/", 20260101, 20260101, 30000, 25000, 25000, 200, 0);
    assert(r2.ok && r2.rows == 5000 && !r2.has_next);

    // 02: diagnostics for bad site, row_limit=25001, inverted date, 429 quota
    let e1 = integration_searchconsole::query_stats("http://k.io", 1, 2, 10, 0, 10, 200, 0);
    assert(!e1.ok && e1.rc == 1 && integration_searchconsole::searchconsole_diagnostic(e1.rc) == "invalid_site_property");
    let e2 = integration_searchconsole::query_stats("sc-domain:k.io", 1, 2, 10, 0, 25001, 200, 0);
    assert(!e2.ok && e2.rc == 2 && integration_searchconsole::searchconsole_diagnostic(e2.rc) == "invalid_date_range_or_row_limit");
    let e3 = integration_searchconsole::query_stats("sc-domain:k.io", 1, 2, 10, 0, 10, 429, 20);
    assert(!e3.ok && e3.rc == 3 && e3.retry_after_sec == 20 && integration_searchconsole::searchconsole_diagnostic(e3.rc) == "searchconsole_quota_429");

    // 03: empty stats page
    let r0 = integration_searchconsole::query_stats("sc-domain:k.io", 1, 1, 0, 0, 100, 200, 0);
    assert(r0.ok && r0.rows == 0 && !r0.has_next);
    // diagnostic coverage
    assert(integration_searchconsole::searchconsole_diagnostic(0) == "ok");
    assert(integration_searchconsole::searchconsole_diagnostic(1) == "invalid_site_property");
    assert(integration_searchconsole::searchconsole_diagnostic(2) == "invalid_date_range_or_row_limit");
    assert(integration_searchconsole::searchconsole_diagnostic(3) == "searchconsole_quota_429");
    assert(integration_searchconsole::searchconsole_diagnostic(99) == "unknown_searchconsole_error");
    assert(integration_searchconsole::searchconsole_diagnostic(-1) == "unknown_searchconsole_error");
    print("E2E OK");
}
