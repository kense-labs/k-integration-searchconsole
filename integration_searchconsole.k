namespace integration_searchconsole;
import std;
import .internal.integration_searchconsole_core;

struct SearchStatsPage {
    ok:              bool = false,
    rc:              i64  = 0,
    rows:            i64  = 0,
    has_next:        bool = false,
    next_start_row:  i64  = -1,
    retry_after_sec: i64  = 0,
}

inline fn searchconsole_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_site_property"; }
    if rc == 2 { return "invalid_date_range_or_row_limit"; }
    if rc == 3 { return "searchconsole_quota_429"; }
    return "unknown_searchconsole_error";
}

inline fn query_stats(
    site_prop:   const u8[:],
    start_day:   i64,
    end_day:     i64,
    total_rows:  i64,
    start_row:   i64,
    row_limit:   i64,
    http_status: i64,
    retry_after: i64,
) -> SearchStatsPage {
    if !integration_searchconsole_core::valid_site_prop(site_prop) {
        return SearchStatsPage { ok: false, rc: 1, .. };
    }
    if start_day > end_day || total_rows < 0 || start_row < 0 || start_row > total_rows || row_limit < 1 || row_limit > 25000 {
        return SearchStatsPage { ok: false, rc: 2, .. };
    }
    if http_status == 429 {
        let w = if retry_after > 0 { retry_after } else { 1 };
        return SearchStatsPage { ok: false, rc: 3, retry_after_sec: w, .. };
    }
    let rem = total_rows - start_row;
    let take = if rem > row_limit { row_limit } else { rem };
    let more = start_row + take < total_rows;
    return SearchStatsPage {
        ok:              true,
        rc:              0,
        rows:            take,
        has_next:        more,
        next_start_row:  if more { start_row + take } else { -1 },
        retry_after_sec: 0,
    };
}
