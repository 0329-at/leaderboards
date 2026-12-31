use crate::jobs::nbody::run;

#[test]
fn gives_the_known_answers() {
    assert!(run(1, 10).abs_diff(0x00347cb1) <= 1);
    assert!(run(9, 10).abs_diff(0x0034cda5) <= 1);
    assert!(run(2026, 10).abs_diff(0x0037d10c) <= 1);
}
