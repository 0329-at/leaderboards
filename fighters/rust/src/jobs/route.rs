use super::kit::{fold, Dice};
use std::cmp::Reverse;
use std::collections::BinaryHeap;

struct Road {
    to: u32,
    cost: u32,
}

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let roads: Vec<Vec<Road>> = (0..n)
        .map(|i| {
            let mut out: Vec<Road> = (0..4)
                .map(|_| Road {
                    to: dice.roll() % n,
                    cost: 1 + (dice.roll() >> 24),
                })
                .collect();
            out.push(Road {
                to: (i + 1) % n,
                cost: 200,
            });
            out
        })
        .collect();
    let mut best = vec![u32::MAX; n as usize];
    best[0] = 0;
    let mut queue = BinaryHeap::from([Reverse((0, 0))]);
    while let Some(Reverse((far, at))) = queue.pop() {
        if far > best[at as usize] {
            continue;
        }
        for &Road { to, cost } in &roads[at as usize] {
            if far + cost < best[to as usize] {
                best[to as usize] = far + cost;
                queue.push(Reverse((far + cost, to)));
            }
        }
    }
    best.into_iter().fold(0, fold)
}
