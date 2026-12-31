namespace Arena;

public static class Trees
{
    class Node
    {
        readonly Node? left, right;
        readonly uint value;

        public Node(int depth, uint x)
        {
            value = x;
            if (depth == 0) return;
            left = new(depth - 1, Dice.Next(x));
            right = new(depth - 1, Dice.Next(x) + 1);
        }

        public uint Sum() => left is null ? value : (left.Sum() * 31 ^ right!.Sum()) + value;
    }

    public static uint Run(uint seed, int depth, int rounds)
    {
        var kept = new Node(depth, seed);
        var total = 0u;
        for (var r = 0u; r < rounds; r++) total = total * 33 + new Node(depth, seed + r).Sum();
        return total ^ kept.Sum();
    }
}
