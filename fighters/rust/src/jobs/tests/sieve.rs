use crate::jobs::sieve::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 1000), 0x0e64703d);
    assert_eq!(run(9, 1000), 0xbe299b54);
    assert_eq!(run(2026, 1000), 0x6be20e43);
}
