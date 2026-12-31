use super::kit::{fold, Dice};
use std::rc::Rc;

type Tree = Option<Rc<Node>>;

struct Node {
    key: u32,
    left: Tree,
    right: Tree,
}

/// Returns a new tree and leaves the old one as it was.
fn insert(tree: &Tree, key: u32) -> Tree {
    let Some(node) = tree else {
        return Some(Rc::new(Node {
            key,
            left: None,
            right: None,
        }));
    };
    let (left, right) = match () {
        _ if key < node.key => (insert(&node.left, key), node.right.clone()),
        _ if key > node.key => (node.left.clone(), insert(&node.right, key)),
        _ => return tree.clone(),
    };
    Some(Rc::new(Node {
        key: node.key,
        left,
        right,
    }))
}

pub fn run(seed: u32, n: u32) -> u32 {
    let mut dice = Dice(seed);
    let mut versions = Vec::new();
    let mut tree = None;
    for _ in 0..n {
        tree = insert(&tree, dice.roll() >> 12);
        versions.push(tree.clone());
    }
    let mut total = 0;
    for _ in 0..n {
        let mut at = &versions[(dice.roll() % n) as usize];
        let (key, mut last) = (dice.roll() >> 12, 0);
        while let Some(node) = at.as_ref().filter(|_| last != key) {
            last = node.key;
            at = if key < last { &node.left } else { &node.right };
        }
        total = fold(total, last);
    }
    total
}
