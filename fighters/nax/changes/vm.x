mod jobs

import libc

const PROGRAM = `
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt`

type step_t = struct {
    int op
    num arg
}

fn assemble(string program):[step_t] {
    var code = room<step_t>(step_t{}, 0)
    [string;13] names = ['push', 'get', 'set', 'load', 'store', 'add', 'mul', 'xor', 'and', 'shr', 'jump', 'halt', 'rot']
    var token = libc.strtok(libc.strdup(program.to_cstr()), ' \n'.to_cstr())
    for token != null {
        if *(token as ptr<u8>) < 58 { code[code.len() - 1].arg = libc.strtoul(token, null, 10) as num } else {
            int op = 0
            for libc.strcmp(token, names[op].to_cstr()) != 0 { op += 1 }
            code.push(step_t{op: op})
        }
        token = libc.strtok(null, ' \n'.to_cstr())
    }
    return code
}

fn execute([step_t] code, [num;4] slots):num {
    [num;256] memory = []
    [num;16] stack = []
    int top = 0
    int at = 0
    for true {
        var step = code[at]
        at += 1
        match step.op {
            0 -> {
                top += 1
                stack[top] = step.arg
            }
            1 -> {
                top += 1
                stack[top] = slots[step.arg]
            }
            2 -> {
                slots[step.arg] = stack[top]
                top -= 1
            }
            3 -> { stack[top] = memory[stack[top]] }
            4 -> {
                memory[stack[top]] = stack[top - 1]
                top -= 2
            }
            10 -> {
                if stack[top] > 0 { at = step.arg as int }
                top -= 1
            }
            11 -> { return slots[1] }
            _ -> {
                num b = stack[top]
                top -= 1
                num a = stack[top]
                stack[top] = match step.op {
                    5 -> a + b
                    6 -> a * b
                    7 -> a ^ b
                    8 -> a & b
                    12 -> a << b | a >> (32 - b)
                    _ -> a >> b
                }
            }
        }
    }
    return 0
}

fn vm(num seed, num loops, num _):num {
    return execute(assemble(PROGRAM), [seed, 0, 0, loops])
}
