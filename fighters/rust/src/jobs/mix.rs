pub fn run(mut x: u32, steps: u32) -> u32 {
    for i in 0..steps {
        x = (x ^ (x >> 13)).wrapping_mul(1597334677);
        x = (x ^ (x >> 15)).wrapping_add(i ^ 2654435761);
    }
    x
}
