use crate::jobs::dates::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 20).unwrap(), 0xcf77366d);
    assert_eq!(run(9, 20).unwrap(), 0x10e41e19);
    assert_eq!(run(2026, 20).unwrap(), 0x02a64521);
}
