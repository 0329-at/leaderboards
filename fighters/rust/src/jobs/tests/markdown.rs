use crate::jobs::markdown::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 40), 0xadd0e289);
    assert_eq!(run(9, 40), 0xcea4829b);
    assert_eq!(run(2026, 40), 0x2030048c);
}
