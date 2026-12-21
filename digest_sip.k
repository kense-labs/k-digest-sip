namespace digest_sip;
import std;
struct State { v: u64[4] = [0; 4], tail: u64 = 0, size: u64 = 0, active: bool = false }
inline fn sip_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } if rc == 2 { return "expected 16-byte key"; } return "inactive context"; }
inline fn round_mix(v: u64[4]&) {
    v[0] += v[1]; v[1] = rotl(v[1], 13) ^ v[0]; v[0] = rotl(v[0], 32);
    v[2] += v[3]; v[3] = rotl(v[3], 16) ^ v[2];
    v[0] += v[3]; v[3] = rotl(v[3], 21) ^ v[0];
    v[2] += v[1]; v[1] = rotl(v[1], 17) ^ v[2]; v[2] = rotl(v[2], 32);
}
inline fn absorb(st: State&, m: u64) {
    st.v[3] ^= m; round_mix(st.v); round_mix(st.v); st.v[0] ^= m;
}
inline fn ld64(b: const u8[:], o: i64) -> u64 {
    return (b[o] as u64) | ((b[o + 1] as u64) << 8) | ((b[o + 2] as u64) << 16) | ((b[o + 3] as u64) << 24)
         | ((b[o + 4] as u64) << 32) | ((b[o + 5] as u64) << 40) | ((b[o + 6] as u64) << 48) | ((b[o + 7] as u64) << 56);
}
fn init(st: State&, alg: const u8[:], key: const u8[:]) -> i64 {
    if alg != "SipHash-2-4" { return 1; } if key.len != 16 { return 2; }
    let low = ld64(key, 0); let high = ld64(key, 8);
    st = State { v: [low ^ 0x736f6d6570736575, high ^ 0x646f72616e646f6d, low ^ 0x6c7967656e657261, high ^ 0x7465646279746573], active: true, .. }; return 0;
}
fn update(st: State&, s: const u8[:]) -> i64 {
    if !st.active { return 3; }
    var pos: i64 = 0;
    let n = s.len;
    let rem = (st.size & 7) as i64;
    if rem > 0 && n > 0 {
        let need = 8 - rem;
        let take = if n < need { n } else { need };
        for i in take {
            st.tail |= (s[i] as u64) << (((st.size & 7) as i64) << 3);
            st.size += 1;
        }
        pos = take;
        if (st.size & 7) == 0 { let v = st.tail; absorb(st, v); st.tail = 0; }
    }
    while pos >= 0 && pos + 8 <= n {
        let m = ld64(s[pos..pos + 8], 0);
        absorb(st, m);
        st.size += 8;
        pos += 8;
    }
    if pos >= 0 && pos < n {
        for c in s[pos..n] {
            st.tail |= (c as u64) << (((st.size & 7) as i64) << 3);
            st.size += 1;
        }
    }
    return 0;
}
fn finish(st: State&, out: u64&) -> i64 {
    if !st.active { return 3; }
    let final = st.tail | (st.size << 56); absorb(st, final); st.v[2] ^= 255;
    round_mix(st.v); round_mix(st.v); round_mix(st.v); round_mix(st.v);
    out = st.v[0] ^ st.v[1] ^ st.v[2] ^ st.v[3]; st = State { .. }; return 0;
}
inline fn sip_hash(alg: const u8[:], key: const u8[:], s: const u8[:], out: u64&) -> i64 {
    var st = State { .. }; let rc = init(st, alg, key); if rc != 0 { return rc; } update(st, s); return finish(st, out);
}
