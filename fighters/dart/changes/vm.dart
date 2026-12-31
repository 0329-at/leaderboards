import 'dart:typed_data';

const program = '''
get 0 push 1664525 mul push 1013904223 add set 0
get 0 push 13 shr push 255 and set 2
get 2 load get 0 xor push 5 rot get 2 store
get 1 get 2 load add set 1
get 3 push 4294967295 add set 3
get 3 jump 0 halt
''';

enum Op {
  // Only push, get, set and jump use the argument that comes with them.
  push,
  get,
  set,
  load,
  store,
  add,
  mul,
  xor,
  and,
  shr,
  rot,
  jump,
  halt,
}

class Instruction(final Op op, final int arg);

List<Instruction> assemble(String text) => [
  for (final match in RegExp(r'([a-z]+)(?: (\d+))?').allMatches(text))
    Instruction(.values.byName(match[1]!), .parse(match[2] ?? '0')),
];

int execute(List<Instruction> code, Uint32List slots) {
  final memory = Uint32List(256);
  final stack = Uint32List(64);
  var top = 0;
  var at = 0;
  while (true) {
    final Instruction(:op, :arg) = code[at++];
    switch (op) {
      case .push:
        stack[top++] = arg;
      case .get:
        stack[top++] = slots[arg];
      case .set:
        slots[arg] = stack[--top];
      case .load:
        stack[top - 1] = memory[stack[top - 1]];
      case .store:
        top -= 2;
        memory[stack[top + 1]] = stack[top];
      case .add:
        top--;
        stack[top - 1] += stack[top];
      case .mul:
        top--;
        stack[top - 1] *= stack[top];
      case .xor:
        top--;
        stack[top - 1] ^= stack[top];
      case .and:
        top--;
        stack[top - 1] &= stack[top];
      case .shr:
        top--;
        stack[top - 1] >>= stack[top];
      case .rot:
        top--;
        final value = stack[top - 1];
        stack[top - 1] = value << stack[top] | value >> 32 - stack[top];
      case .jump:
        if (stack[--top] != 0) at = arg;
      case .halt:
        return slots[1];
    }
  }
}

int vm(int seed, int loops) =>
    execute(assemble(program), .fromList([seed, 0, 0, loops]));
