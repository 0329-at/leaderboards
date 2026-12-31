use crate::jobs::life::run;

#[test]
fn gives_the_known_answers() {
    assert_eq!(run(1, 16, 4), 0x63ecb126);
    assert_eq!(run(9, 16, 4), 0x0d6b5feb);
    assert_eq!(run(2026, 16, 4), 0xcf00c721);
}
