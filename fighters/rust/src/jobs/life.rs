use super::kit::{fold, Dice};

type Grid = Vec<Vec<u8>>;

fn step(grid: &Grid) -> Grid {
    let size = grid.len();
    (0..size)
        .map(|y| {
            let (above, row, below) = (
                &grid[(y + size - 1) % size],
                &grid[y],
                &grid[(y + 1) % size],
            );
            (0..size)
                .map(|x| {
                    let left = if x > 0 { x - 1 } else { size - 1 };
                    let right = if x + 1 < size { x + 1 } else { 0 };
                    let near = above[left]
                        + above[x]
                        + above[right]
                        + row[left]
                        + row[right]
                        + below[left]
                        + below[x]
                        + below[right];
                    u8::from(near == 3 || near == 2 && row[x] == 1)
                })
                .collect()
        })
        .collect()
}

pub fn run(seed: u32, size: usize, rounds: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut grid: Grid = (0..size)
        .map(|_| {
            (0..size)
                .map(|_| u8::from(dice.roll() >> 30 == 0))
                .collect()
        })
        .collect();
    for _ in 0..rounds {
        grid = step(&grid);
    }
    grid.iter()
        .flatten()
        .fold(0, |total, &cell| fold(total, cell.into()))
}
