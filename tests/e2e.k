import std;
import digest_sip from "..";
fn main() {
    let key = "\x00\x01\x02\x03\x04\x05\x06\x07\x08\x09\x0a\x0b\x0c\x0d\x0e\x0f"; let alg = "SipHash-2-4";
    var result: u64 = 0; assert(digest_sip::sip_hash(alg, key, "", result) == 0 && result == 0x726fdb47dd0e0e31);
    assert(digest_sip::sip_hash(alg, key, "abc", result) == 0 && result == 0x5dbcfa53aa2007a5);
    var st = digest_sip::State { .. }; digest_sip::init(st, alg, key); let large: u8[257] = [255; 257];
    digest_sip::update(st, large[0..7]); assert(digest_sip::sip_diagnostic(digest_sip::init(st, alg, "x")) == "expected 16-byte key");
    digest_sip::update(st, large[7..]); assert(digest_sip::finish(st, result) == 0 && result == 0x7954351b0a747ab1);
    assert(digest_sip::finish(st, result) == 3 && result == 0x7954351b0a747ab1 && !st.active);
    print("E2E OK");
}
