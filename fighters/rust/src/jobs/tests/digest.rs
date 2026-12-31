use crate::jobs::digest::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 100, 3), 0x096af1d8);
    assert_eq!(run(9, 100, 3), 0x26031f4c);
    assert_eq!(run(2026, 100, 3), 0xe3742221);
}
