use crate::jobs::squeeze::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 200), 0x49bb9b88);
    assert_eq!(run(9, 200), 0x5bc7375a);
    assert_eq!(run(2026, 200), 0x42df79ba);
}
