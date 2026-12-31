using System.Numerics;

namespace Arena;

public static class Vm
{
    const string Program = """
        get 0 push 1664525 mul push 1013904223 add set 0
        get 0 push 13 shr push 255 and set 2
        get 2 load get 0 xor push 5 rot get 2 store
        get 1 get 2 load add set 1
        get 3 push 4294967295 add set 3
        get 3 jump 0 halt
        """;

    enum Op { Push, Get, Set, Load, Store, Add, Mul, Xor, And, Shr, Rot, Jump, Halt }

    record struct Step(Op Op, uint Arg);

    static Step[] Assemble(string text)
    {
        var code = new List<Step>();
        foreach (var token in text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
        {
            if (uint.TryParse(token, out var arg)) code[^1] = code[^1] with { Arg = arg };
            else code.Add(new(Enum.Parse<Op>(token, ignoreCase: true), 0));
        }
        return [.. code];
    }

    static uint Execute(Step[] code, params uint[] slots)
    {
        uint[] memory = new uint[256], stack = new uint[64];
        var top = 0;
        var at = 0u;
        while (true)
        {
            var (op, arg) = code[at++];
            switch (op)
            {
                case Op.Push: stack[top++] = arg; break;
                case Op.Get: stack[top++] = slots[arg]; break;
                case Op.Set: slots[arg] = stack[--top]; break;
                case Op.Load: stack[top - 1] = memory[stack[top - 1]]; break;
                case Op.Store: top -= 2; memory[stack[top + 1]] = stack[top]; break;
                case Op.Add: top--; stack[top - 1] += stack[top]; break;
                case Op.Mul: top--; stack[top - 1] *= stack[top]; break;
                case Op.Xor: top--; stack[top - 1] ^= stack[top]; break;
                case Op.And: top--; stack[top - 1] &= stack[top]; break;
                case Op.Shr: top--; stack[top - 1] >>= (int)stack[top]; break;
                case Op.Rot: top--; stack[top - 1] = BitOperations.RotateLeft(stack[top - 1], (int)stack[top]); break;
                case Op.Jump: if (stack[--top] != 0) at = arg; break;
                case Op.Halt: return slots[1];
            }
        }
    }

    public static uint Run(uint seed, int loops) => Execute(Assemble(Program), seed, 0, 0, (uint)loops);
}
