mod base64;
mod bigint;
mod csv;
mod dates;
mod digest;
mod files;
mod json;
mod kit;
mod life;
mod lru;
mod markdown;
mod matrix;
mod mix;
mod nbody;
mod parse;
mod regex;
mod route;
mod shapes;
mod sieve;
mod snapshots;
mod sort;
mod squeeze;
#[cfg(test)]
mod tests;
mod trees;
mod vm;
mod words;

pub fn run(job: &str, n: &[u32]) -> u32 {
    match job {
        "base64" => base64::run(n[0], n[1] as usize),
        "bigint" => bigint::run(n[0], n[1], n[2]),
        "csv" => csv::run(n[0], n[1]).expect("good rows"),
        "dates" => dates::run(n[0], n[1]).expect("good dates"),
        "digest" => digest::run(n[0], n[1], n[2]),
        "files" => files::run(n[0], n[1]).expect("a working disk"),
        "json" => json::run(n[0], n[1]),
        "life" => life::run(n[0], n[1] as usize, n[2]),
        "lru" => lru::run(n[0], n[1], n[2]),
        "markdown" => markdown::run(n[0], n[1]),
        "matrix" => matrix::run(n[0], n[1] as usize),
        "mix" => mix::run(n[0], n[1]),
        "nbody" => nbody::run(n[0], n[1]),
        "parse" => parse::run(n[0], n[1], n[2]),
        "regex" => regex::run(n[0], n[1]),
        "route" => route::run(n[0], n[1]),
        "shapes" => shapes::run(n[0], n[1]),
        "sieve" => sieve::run(n[0], n[1]),
        "snapshots" => snapshots::run(n[0], n[1]),
        "sort" => sort::run(n[0], n[1]),
        "squeeze" => squeeze::run(n[0], n[1] as usize),
        "trees" => trees::run(n[0], n[1], n[2]),
        "vm" => vm::run(n[0], n[1]),
        "words" => words::run(n[0], n[1]),
        _ => panic!("no job called {job}"),
    }
}
