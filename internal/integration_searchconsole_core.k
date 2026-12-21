namespace integration_searchconsole_core;
import std;

inline fn valid_site_prop(s: const u8[:]) -> bool {
    let p1 = s.len >= 10 && s[..8] == "https://";
    let p2 = s.len >= 12 && s[..10] == "sc-domain:";
    return p1 || p2;
}
