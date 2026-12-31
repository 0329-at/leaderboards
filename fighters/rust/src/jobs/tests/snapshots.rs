use crate::jobs::snapshots::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50), 0xe171b969);
    assert_eq!(run(9, 50), 0x099ec980);
    assert_eq!(run(2026, 50), 0x1c7081bd);
}
