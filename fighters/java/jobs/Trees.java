package jobs;

public class Trees {
    static class Node {
        Node left, right;
        final int value;

        Node(int depth, int x) {
            value = x;
            if (depth > 0) {
                left = new Node(depth - 1, Dice.next(x));
                right = new Node(depth - 1, Dice.next(x) + 1);
            }
        }

        int sum() {
            return left == null ? value : (left.sum() * 31 ^ right.sum()) + value;
        }
    }

    public static int run(int seed, int depth, int rounds) {
        var kept = new Node(depth, seed);
        int total = 0;
        for (int r = 0; r < rounds; r++) total = total * 33 + new Node(depth, seed + r).sum();
        return total ^ kept.sum();
    }
}
