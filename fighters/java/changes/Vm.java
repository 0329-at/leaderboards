package jobs;

import java.util.ArrayList;
import java.util.List;

public class Vm {
    static final String PROGRAM = """
        get 0 push 1664525 mul push 1013904223 add set 0
        get 0 push 13 shr push 255 and set 2
        get 2 load get 0 xor push 5 rot get 2 store
        get 1 get 2 load add set 1
        get 3 push 4294967295 add set 3
        get 3 jump 0 halt
        """;

    enum Op { PUSH, GET, SET, LOAD, STORE, ADD, MUL, XOR, AND, SHR, ROT, JUMP, HALT }

    record Step(Op op, int arg) {}

    static List<Step> assemble(String text) {
        var code = new ArrayList<Step>();
        for (String token : text.split("\\s+")) {
            if (Character.isDigit(token.charAt(0))) code.add(new Step(code.remove(code.size() - 1).op, Integer.parseUnsignedInt(token)));
            else code.add(new Step(Op.valueOf(token.toUpperCase()), 0));
        }
        return code;
    }

    static int execute(Step[] code, int... slots) {
        int[] memory = new int[256], stack = new int[64];
        int top = 0, at = 0;
        while (true) {
            Step step = code[at++];
            switch (step.op) {
                case PUSH -> stack[top++] = step.arg;
                case GET -> stack[top++] = slots[step.arg];
                case SET -> slots[step.arg] = stack[--top];
                case LOAD -> stack[top - 1] = memory[stack[top - 1]];
                case STORE -> {
                    top -= 2;
                    memory[stack[top + 1]] = stack[top];
                }
                case ADD -> stack[--top - 1] += stack[top];
                case MUL -> stack[--top - 1] *= stack[top];
                case XOR -> stack[--top - 1] ^= stack[top];
                case AND -> stack[--top - 1] &= stack[top];
                case SHR -> stack[--top - 1] >>>= stack[top];
                case ROT -> stack[--top - 1] = Integer.rotateLeft(stack[top - 1], stack[top]);
                case JUMP -> {
                    if (stack[--top] != 0) at = step.arg;
                }
                case HALT -> {
                    return slots[1];
                }
            }
        }
    }

    public static int run(int seed, int loops) {
        return execute(assemble(PROGRAM).toArray(new Step[0]), seed, 0, 0, loops);
    }
}
