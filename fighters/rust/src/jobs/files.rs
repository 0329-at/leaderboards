use super::kit::{fnv, fold, Dice};
use std::fs::{self, File};
use std::io::{self, BufRead, BufReader, BufWriter, Write};

const PATH: &str = "chore.txt";

pub fn run(seed: u32, n: u32) -> io::Result<u32> {
    let mut dice = Dice(seed);
    let mut file = BufWriter::new(File::create(PATH)?);
    for _ in 0..n {
        writeln!(file, "{}", dice.word())?;
    }
    file.flush()?;
    let mut total = 0;
    for line in BufReader::new(File::open(PATH)?).lines() {
        total = fold(total, fnv(line?));
    }
    fs::remove_file(PATH)?;
    Ok(total)
}
