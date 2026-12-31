package jobs;

public class Snapshots {
    record Node(int key, Node left, Node right) {}

    /** Returns a new tree and leaves the old one as it was. */
    static Node insert(Node node, int key) {
        if (node == null) return new Node(key, null, null);
        if (key < node.key) return new Node(node.key, insert(node.left, key), node.right);
        if (key > node.key) return new Node(node.key, node.left, insert(node.right, key));
        return node;
    }

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var versions = new Node[n];
        Node tree = null;
        for (int i = 0; i < n; i++) versions[i] = tree = insert(tree, dice.roll() >>> 12);
        int total = 0;
        for (int i = 0; i < n; i++) {
            Node node = versions[Integer.remainderUnsigned(dice.roll(), n)];
            int key = dice.roll() >>> 12, last = 0;
            while (node != null && last != key) {
                last = node.key;
                node = key < last ? node.left : node.right;
            }
            total = total * 31 + last;
        }
        return total;
    }
}
