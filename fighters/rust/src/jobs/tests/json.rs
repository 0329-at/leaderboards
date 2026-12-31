use crate::jobs::json::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 20), 0xf791ede3);
    assert_eq!(run(9, 20), 0x3b2fa895);
    assert_eq!(run(2026, 20), 0x23ed4cba);
}
