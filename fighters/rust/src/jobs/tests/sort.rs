use crate::jobs::sort::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 100), 0x4469fb69);
    assert_eq!(run(9, 100), 0xf1ab87d8);
    assert_eq!(run(2026, 100), 0xd0eca2f6);
}
