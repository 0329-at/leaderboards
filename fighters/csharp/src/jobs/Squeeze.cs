namespace Arena;

public static class Squeeze
{
    record Node(int Count, int Id, Node? Left = null, Node? Right = null);

    record struct Code(uint Bits, int Size);

    static Node Plant(byte[] data)
    {
        var counts = new int[256];
        foreach (var b in data) counts[b]++;
        var open = new PriorityQueue<Node, (int, int)>();
        void Add(Node node) => open.Enqueue(node, (node.Count, node.Id));

        for (var id = 0; id < 256; id++)
            if (counts[id] > 0) Add(new(counts[id], id));
        for (var id = 256; open.Count > 1; id++)
        {
            Node left = open.Dequeue(), right = open.Dequeue();
            Add(new(left.Count + right.Count, id, left, right));
        }
        return open.Dequeue();
    }

    static void Codes(Node node, Code code, Code[] table)
    {
        if (node is not { Left: { } left, Right: { } right })
        {
            table[node.Id] = code;
            return;
        }
        Codes(left, new(code.Bits << 1, code.Size + 1), table);
        Codes(right, new(code.Bits << 1 | 1, code.Size + 1), table);
    }

    static (byte[] Data, int Total) Pack(byte[] data, Code[] table)
    {
        var packed = new List<byte>();
        var hold = 0u;
        int held = 0, total = 0;
        foreach (var b in data)
        {
            var (bits, size) = table[b];
            hold = hold << size | bits;
            held += size;
            total += size;
            while (held >= 8)
            {
                held -= 8;
                packed.Add((byte)(hold >> held));
            }
        }
        if (held > 0) packed.Add((byte)(hold << 8 - held));
        return ([.. packed], total);
    }

    static byte[] Unpack(byte[] packed, int total, Node tree)
    {
        var data = new List<byte>();
        var node = tree;
        for (var i = 0; i < total; i++)
        {
            node = (packed[i >> 3] >> 7 - (i & 7) & 1) == 1 ? node.Right! : node.Left!;
            if (node.Left is not null) continue;
            data.Add((byte)node.Id);
            node = tree;
        }
        return [.. data];
    }

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var data = new byte[n];
        for (var i = 0; i < n; i++) data[i] = (byte)((dice.Roll() & dice.Roll()) >> 28);
        var tree = Plant(data);
        var table = new Code[256];
        Codes(tree, default, table);
        var (packed, total) = Pack(data, table);
        return Unpack(packed, total, tree).SequenceEqual(data) ? Dice.Fnv(packed) ^ (uint)total : 0;
    }
}
