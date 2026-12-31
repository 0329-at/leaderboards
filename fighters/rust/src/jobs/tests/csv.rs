use crate::jobs::csv::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 20).unwrap(), 0x1ab336bb);
    assert_eq!(run(9, 20).unwrap(), 0x0bbafe57);
    assert_eq!(run(2026, 20).unwrap(), 0x17b9509d);
}
