use crate::jobs::matrix::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 8), 0x1937b450);
    assert_eq!(run(9, 8), 0x3716b440);
    assert_eq!(run(2026, 8), 0x26c7cb53);
}
