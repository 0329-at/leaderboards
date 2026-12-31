const PROGRAM: &str = "
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
";

#[derive(Clone, Copy)]
enum Op {
    Push(u32),
    Get(usize),
    Set(usize),
    Load,
    Store,
    Add,
    Mul,
    Xor,
    And,
    Shr,
    Rot,
    Jump(usize),
    Halt,
}

fn assemble(text: &str) -> Vec<Op> {
    let mut tokens = text.split_whitespace();
    let mut code = Vec::new();
    while let Some(name) = tokens.next() {
        let mut arg = || {
            tokens
                .next()
                .and_then(|n| n.parse::<u32>().ok())
                .expect("a number")
        };
        code.push(match name {
            "push" => Op::Push(arg()),
            "get" => Op::Get(arg() as usize),
            "set" => Op::Set(arg() as usize),
            "load" => Op::Load,
            "store" => Op::Store,
            "add" => Op::Add,
            "mul" => Op::Mul,
            "xor" => Op::Xor,
            "and" => Op::And,
            "shr" => Op::Shr,
            "rot" => Op::Rot,
            "jump" => Op::Jump(arg() as usize),
            "halt" => Op::Halt,
            _ => panic!("no instruction called {name}"),
        });
    }
    code
}

fn execute(code: &[Op], mut slots: [u32; 4]) -> u32 {
    let (mut memory, mut stack, mut top, mut at) = ([0u32; 256], [0u32; 64], 0, 0);
    loop {
        let op = code[at];
        at += 1;
        match op {
            Op::Push(n) => {
                stack[top] = n;
                top += 1;
            }
            Op::Get(slot) => {
                stack[top] = slots[slot];
                top += 1;
            }
            Op::Set(slot) => {
                top -= 1;
                slots[slot] = stack[top];
            }
            Op::Load => stack[top - 1] = memory[stack[top - 1] as usize],
            Op::Store => {
                top -= 2;
                memory[stack[top + 1] as usize] = stack[top];
            }
            Op::Jump(to) => {
                top -= 1;
                if stack[top] != 0 {
                    at = to;
                }
            }
            Op::Halt => return slots[1],
            _ => {
                top -= 1;
                let (a, b) = (stack[top - 1], stack[top]);
                stack[top - 1] = match op {
                    Op::Add => a.wrapping_add(b),
                    Op::Mul => a.wrapping_mul(b),
                    Op::Xor => a ^ b,
                    Op::And => a & b,
                    Op::Rot => a.rotate_left(b),
                    _ => a >> b,
                };
            }
        }
    }
}

pub fn run(seed: u32, loops: u32) -> u32 {
    execute(&assemble(PROGRAM), [seed, 0, 0, loops])
}
