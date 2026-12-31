use crate::jobs::regex::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 50), 0x87205c18);
    assert_eq!(run(9, 50), 0x6b5d1a4e);
    assert_eq!(run(2026, 50), 0x09eb6b7f);
}
