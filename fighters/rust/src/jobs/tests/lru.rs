use crate::jobs::lru::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 10, 200), 0xf352ff62);
    assert_eq!(run(9, 10, 200), 0x8b90ff8e);
    assert_eq!(run(2026, 10, 200), 0x72c6d165);
}
