use crate::jobs::words::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 100), 0x2cf3dbba);
    assert_eq!(run(9, 100), 0xb3284208);
    assert_eq!(run(2026, 100), 0xd96834a6);
}
