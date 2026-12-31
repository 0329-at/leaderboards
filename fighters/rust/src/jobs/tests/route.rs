use crate::jobs::route::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50), 0x0121baa8);
    assert_eq!(run(9, 50), 0x40d3c8e8);
    assert_eq!(run(2026, 50), 0x5f766293);
}
