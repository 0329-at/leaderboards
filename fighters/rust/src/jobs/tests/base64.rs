use crate::jobs::base64::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 100), 0x591991d7);
    assert_eq!(run(9, 100), 0xf282c169);
    assert_eq!(run(2026, 100), 0x0cf7e580);
}
