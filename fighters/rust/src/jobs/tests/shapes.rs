use crate::jobs::shapes::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 2000), 0xe1c9c808);
    assert_eq!(run(9, 2000), 0xf7de4a34);
    assert_eq!(run(2026, 2000), 0x76c67dff);
}
