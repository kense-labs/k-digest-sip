namespace digest_sip;
import std;
struct State { v: u64[4] = [0; 4], tail: u64 = 0, size: u64 = 0, active: bool = false }
fn sip_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } if rc == 2 { return "expected 16-byte key"; } return "inactive context"; }
fn round_mix(v: u64[:]) {
    v[0] += v[1]; v[1] = rotl(v[1], 13) ^ v[0]; v[0] = rotl(v[0], 32);
    v[2] += v[3]; v[3] = rotl(v[3], 16) ^ v[2];
    v[0] += v[3]; v[3] = rotl(v[3], 21) ^ v[0];
    v[2] += v[1]; v[1] = rotl(v[1], 17) ^ v[2]; v[2] = rotl(v[2], 32);
}
fn absorb(st: State&, m: u64) {
    st.v[3] ^= m; for j in 2 { round_mix(st.v[..]); } st.v[0] ^= m;
}
fn init(st: State&, alg: const u8[:], key: const u8[:]) -> i64 {
    if alg != "SipHash-2-4" { return 1; } if key.len != 16 { return 2; }
    var low: u64 = 0; var high: u64 = 0;
    for j in 8 { low |= (key[j] as u64) << (8 * j); high |= (key[j + 8] as u64) << (8 * j); }
    st = State { v: [low ^ 0x736f6d6570736575, high ^ 0x646f72616e646f6d, low ^ 0x6c7967656e657261, high ^ 0x7465646279746573], active: true, .. }; return 0;
}
fn update(st: State&, s: const u8[:]) -> i64 {
    if !st.active { return 3; }
    for c in s {
        st.tail |= (c as u64) << (8 * ((st.size & 7) as i64)); st.size += 1;
        if (st.size & 7) == 0 { let v = st.tail; absorb(st, v); st.tail = 0; }
    }
    return 0;
}
fn finish(st: State&, out: u64&) -> i64 {
    if !st.active { return 3; }
    let final = st.tail | (st.size << 56); absorb(st, final); st.v[2] ^= 255; for j in 4 { round_mix(st.v[..]); }
    out = st.v[0] ^ st.v[1] ^ st.v[2] ^ st.v[3]; st = State { .. }; return 0;
}
fn sip_hash(alg: const u8[:], key: const u8[:], s: const u8[:], out: u64&) -> i64 {
    var st = State { .. }; let rc = init(st, alg, key); if rc != 0 { return rc; } update(st, s); return finish(st, out);
}
