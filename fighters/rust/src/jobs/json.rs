use super::kit::{fold, Dice};
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize)]
struct Person {
    id: u32,
    name: String,
    score: u32,
    good: bool,
    tags: Vec<String>,
}

fn person(dice: &mut Dice, id: u32) -> Person {
    Person {
        id,
        name: dice.word(),
        score: dice.roll() >> 12,
        good: dice.roll() >> 31 == 1,
        tags: (0..dice.roll() >> 30).map(|_| dice.word()).collect(),
    }
}

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let people: Vec<Person> = (0..n).map(|id| person(&mut dice, id)).collect();
    let text = serde_json::to_string(&people).expect("people as JSON");
    let people: Vec<Person> = serde_json::from_str(&text).expect("the same people");
    people.iter().fold(0, |total, p| {
        fold(
            total,
            p.id + (p.name.len() + p.tags.len()) as u32 + if p.good { p.score } else { 0 },
        )
    })
}
