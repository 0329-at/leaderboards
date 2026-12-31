const val PROGRAM = """
    get 0 push 1664525 mul push 1013904223 add set 0
    get 0 push 13 shr push 255 and set 2
    get 2 load get 0 xor push 5 rot get 2 store
    get 1 get 2 load add set 1
    get 3 push 4294967295 add set 3
    get 3 jump 0 halt
"""

enum class Op { PUSH, GET, SET, LOAD, STORE, ADD, MUL, XOR, AND, SHR, ROT, JUMP, HALT }

class Step(val op: Op, val arg: Int = 0)

fun assemble(text: String) = buildList<Step> {
    for (token in text.trim().split(Regex("\\s+"))) {
        add(if (token[0].isDigit()) Step(removeLast().op, token.toUInt().toInt()) else Step(Op.valueOf(token.uppercase())))
    }
}

fun execute(code: Array<Step>, vararg slots: Int): Int {
    val memory = IntArray(256)
    val stack = IntArray(64)
    var top = 0
    var at = 0
    while (true) {
        val step = code[at++]
        when (step.op) {
            Op.PUSH -> stack[top++] = step.arg
            Op.GET -> stack[top++] = slots[step.arg]
            Op.SET -> slots[step.arg] = stack[--top]
            Op.LOAD -> stack[top - 1] = memory[stack[top - 1]]
            Op.STORE -> {
                top -= 2
                memory[stack[top + 1]] = stack[top]
            }
            Op.ADD -> stack[--top - 1] += stack[top]
            Op.MUL -> stack[--top - 1] *= stack[top]
            Op.XOR -> stack[--top - 1] = stack[top - 1] xor stack[top]
            Op.AND -> stack[--top - 1] = stack[top - 1] and stack[top]
            Op.SHR -> stack[--top - 1] = stack[top - 1] ushr stack[top]
            Op.ROT -> stack[--top - 1] = stack[top - 1].rotateLeft(stack[top])
            Op.JUMP -> if (stack[--top] != 0) at = step.arg
            Op.HALT -> return slots[1]
        }
    }
}

fun vm(seed: UInt, loops: Int) = execute(assemble(PROGRAM).toTypedArray(), seed.toInt(), 0, 0, loops).toUInt()
