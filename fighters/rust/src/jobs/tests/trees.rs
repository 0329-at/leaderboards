use crate::jobs::trees::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 4, 2), 0x1675ebf7);
    assert_eq!(run(9, 4, 2), 0x176ad8af);
    assert_eq!(run(2026, 4, 2), 0xa72148fc);
}
