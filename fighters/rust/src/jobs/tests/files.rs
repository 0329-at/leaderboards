use crate::jobs::files::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 20).unwrap(), 0x8540c784);
    assert_eq!(run(9, 20).unwrap(), 0x49280aa7);
    assert_eq!(run(2026, 20).unwrap(), 0xf8275eee);
}
