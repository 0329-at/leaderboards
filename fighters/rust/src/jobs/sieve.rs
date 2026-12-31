use super::kit::fold;

pub fn run(seed: u32, n: u32) -> u32 {
    let top = (n + seed % 1000) as usize;
    let mut crossed = vec![false; top + 1];
    let mut total = 0;
    for i in 2..=top {
        if crossed[i] {
            continue;
        }
        total = fold(total, i as u32);
        for k in (i * i..=top).step_by(i) {
            crossed[k] = true;
        }
    }
    total
}
