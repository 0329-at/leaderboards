use super::kit::{fold, Dice};

fn square(dice: &mut Dice, n: usize) -> Vec<Vec<f64>> {
    (0..n)
        .map(|_| {
            (0..n)
                .map(|_| f64::from((dice.roll() >> 8) % 1000))
                .collect()
        })
        .collect()
}

pub fn run(seed: u32, n: usize) -> u32 {
    let mut dice = Dice(seed);
    let (a, b) = (square(&mut dice, n), square(&mut dice, n));
    let turned: Vec<Vec<f64>> = (0..n)
        .map(|j| b.iter().map(|row| row[j]).collect())
        .collect();
    let mut total = 0;
    for row in &a {
        for column in &turned {
            let cell: f64 = row.iter().zip(column).map(|(p, q)| p * q).sum();
            total = fold(total, cell as u32);
        }
    }
    total
}
