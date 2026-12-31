use crate::jobs::vm::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50), 0xdda98940);
    assert_eq!(run(9, 50), 0x7d1037e7);
    assert_eq!(run(2026, 50), 0x65ab6881);
}
