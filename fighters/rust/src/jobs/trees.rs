use super::kit::next;

struct Node {
    children: Option<(Box<Node>, Box<Node>)>,
    value: u32,
}

fn make(depth: u32, x: u32) -> Box<Node> {
    let children = (depth > 0).then(|| {
        (
            make(depth - 1, next(x)),
            make(depth - 1, next(x).wrapping_add(1)),
        )
    });
    Box::new(Node { children, value: x })
}

fn sum(node: &Node) -> u32 {
    match &node.children {
        Some((left, right)) => (sum(left).wrapping_mul(31) ^ sum(right)).wrapping_add(node.value),
        None => node.value,
    }
}

pub fn run(seed: u32, depth: u32, rounds: u32) -> u32 {
    let kept = make(depth, seed);
    let mut total = 0u32;
    for r in 0..rounds {
        total = total
            .wrapping_mul(33)
            .wrapping_add(sum(&make(depth, seed.wrapping_add(r))));
    }
    total ^ sum(&kept)
}
