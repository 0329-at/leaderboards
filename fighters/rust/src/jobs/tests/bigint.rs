use crate::jobs::bigint::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 5, 2), 0xb8b10f3d);
    assert_eq!(run(9, 5, 2), 0x0821646c);
    assert_eq!(run(2026, 5, 2), 0x9079bbb2);
}
