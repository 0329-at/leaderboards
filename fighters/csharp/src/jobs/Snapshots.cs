namespace Arena;

public static class Snapshots
{
    record Node(uint Key, Node? Left = null, Node? Right = null);

    /// Returns a new tree and leaves the old one as it was.
    static Node Insert(Node? node, uint key)
    {
        if (node is null) return new(key);
        if (key < node.Key) return node with { Left = Insert(node.Left, key) };
        if (key > node.Key) return node with { Right = Insert(node.Right, key) };
        return node;
    }

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var versions = new Node[n];
        Node? tree = null;
        for (var i = 0; i < n; i++) versions[i] = tree = Insert(tree, dice.Roll() >> 12);
        var total = 0u;
        for (var i = 0; i < n; i++)
        {
            Node? node = versions[dice.Roll() % (uint)n];
            uint key = dice.Roll() >> 12, last = 0;
            while (node is not null && last != key)
            {
                last = node.Key;
                node = key < last ? node.Left : node.Right;
            }
            total = total * 31 + last;
        }
        return total;
    }
}
