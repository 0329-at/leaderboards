mod jobs;

use std::io::{stdin, BufRead};

fn main() {
    for line in stdin().lock().lines() {
        let line = line.expect("a line of text");
        let mut parts = line.split(' ');
        let job = parts.next().expect("a job");
        let n: Vec<u32> = parts.map(|n| n.parse().expect("a number")).collect();
        println!("{:08x}", jobs::run(job, &n));
    }
}
