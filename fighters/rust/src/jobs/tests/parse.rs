use crate::jobs::parse::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50, 2), 0x918887bd);
    assert_eq!(run(9, 50, 2), 0x2f8d9551);
    assert_eq!(run(2026, 50, 2), 0x8cbe556f);
}
