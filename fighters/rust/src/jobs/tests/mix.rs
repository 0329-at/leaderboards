use crate::jobs::mix::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50), 0x18d7f22c);
    assert_eq!(run(9, 50), 0xa3033a3c);
    assert_eq!(run(2026, 50), 0x8ba33c0d);
}
