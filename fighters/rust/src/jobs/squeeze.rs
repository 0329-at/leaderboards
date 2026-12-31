use super::kit::{fnv, Dice};
use std::cmp::Reverse;

struct Node {
    count: u32,
    id: u32,
    children: Option<(Box<Node>, Box<Node>)>,
}

fn plant(data: &[u8]) -> Node {
    let mut counts = [0; 256];
    for &byte in data {
        counts[byte as usize] += 1;
    }
    let mut open: Vec<Node> = (0..)
        .zip(counts)
        .filter(|&(_, count)| count > 0)
        .map(|(id, count)| Node {
            count,
            id,
            children: None,
        })
        .collect();
    for id in 256.. {
        open.sort_by_key(|node| Reverse((node.count, node.id)));
        let left = open.pop().expect("some data");
        let Some(right) = open.pop() else {
            return left;
        };
        open.push(Node {
            count: left.count + right.count,
            id,
            children: Some((left.into(), right.into())),
        });
    }
    unreachable!()
}

#[derive(Clone, Copy, Default)]
struct Code {
    bits: u32,
    size: u32,
}

fn codes(node: &Node, bits: u32, size: u32, table: &mut [Code; 256]) {
    match &node.children {
        Some((left, right)) => {
            codes(left, bits << 1, size + 1, table);
            codes(right, bits << 1 | 1, size + 1, table);
        }
        None => table[node.id as usize] = Code { bits, size },
    }
}

fn pack(data: &[u8], table: &[Code; 256]) -> (Vec<u8>, u32) {
    let (mut out, mut hold, mut held, mut total) = (Vec::new(), 0u32, 0, 0);
    for &byte in data {
        let Code { bits, size } = table[byte as usize];
        hold = hold << size | bits;
        held += size;
        total += size;
        while held >= 8 {
            held -= 8;
            out.push((hold >> held) as u8);
        }
    }
    if held > 0 {
        out.push((hold << (8 - held)) as u8);
    }
    (out, total)
}

fn unpack(packed: &[u8], total: u32, tree: &Node) -> Vec<u8> {
    let (mut out, mut node) = (Vec::new(), tree);
    for i in 0..total {
        if let Some((left, right)) = &node.children {
            node = if packed[(i >> 3) as usize] >> (7 - (i & 7)) & 1 == 1 {
                right
            } else {
                left
            };
        }
        if node.children.is_none() {
            out.push(node.id as u8);
            node = tree;
        }
    }
    out
}

pub fn run(seed: u32, n: usize) -> u32 {
    let mut dice = Dice(seed);
    let data: Vec<u8> = (0..n)
        .map(|_| ((dice.roll() & dice.roll()) >> 28) as u8)
        .collect();
    let tree = plant(&data);
    let mut table = [Code::default(); 256];
    codes(&tree, 0, 0, &mut table);
    let (packed, total) = pack(&data, &table);
    if unpack(&packed, total, &tree) != data {
        return 0;
    }
    fnv(&packed) ^ total
}
