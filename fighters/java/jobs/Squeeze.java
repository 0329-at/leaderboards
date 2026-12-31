package jobs;

import java.io.ByteArrayOutputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;

public class Squeeze {
    record Node(int count, int id, Node left, Node right) {}

    record Code(int bits, int size) {}

    record Packed(byte[] data, int total) {}

    static Node plant(byte[] data) {
        int[] counts = new int[256];
        for (byte b : data) counts[b & 255]++;
        var open = new ArrayList<Node>();
        for (int id = 0; id < 256; id++) if (counts[id] > 0) open.add(new Node(counts[id], id, null, null));
        for (int id = 256; open.size() > 1; id++) {
            open.sort(Comparator.comparingInt(Node::count).thenComparingInt(Node::id).reversed());
            Node left = open.remove(open.size() - 1), right = open.remove(open.size() - 1);
            open.add(new Node(left.count + right.count, id, left, right));
        }
        return open.get(0);
    }

    static void codes(Node node, int bits, int size, Code[] table) {
        if (node.left == null) {
            table[node.id] = new Code(bits, size);
            return;
        }
        codes(node.left, bits << 1, size + 1, table);
        codes(node.right, bits << 1 | 1, size + 1, table);
    }

    static Packed pack(byte[] data, Code[] table) {
        var out = new ByteArrayOutputStream();
        int hold = 0, held = 0, total = 0;
        for (byte b : data) {
            Code code = table[b & 255];
            hold = hold << code.size | code.bits;
            held += code.size;
            total += code.size;
            while (held >= 8) {
                held -= 8;
                out.write(hold >>> held);
            }
        }
        if (held > 0) out.write(hold << 8 - held);
        return new Packed(out.toByteArray(), total);
    }

    static byte[] unpack(Packed packed, Node tree) {
        var out = new ByteArrayOutputStream();
        Node node = tree;
        for (int i = 0; i < packed.total; i++) {
            node = (packed.data[i >> 3] >> 7 - (i & 7) & 1) == 1 ? node.right : node.left;
            if (node.left == null) {
                out.write(node.id);
                node = tree;
            }
        }
        return out.toByteArray();
    }

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        byte[] data = new byte[n];
        for (int i = 0; i < n; i++) data[i] = (byte) ((dice.roll() & dice.roll()) >>> 28);
        Node tree = plant(data);
        var table = new Code[256];
        codes(tree, 0, 0, table);
        Packed packed = pack(data, table);
        return Arrays.equals(unpack(packed, tree), data) ? Dice.fnv(packed.data) ^ packed.total : 0;
    }
}
