package jobs;

import java.util.Arrays;
import java.util.Comparator;

public class Sort {
    record Item(int key, int id) {}

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var items = new Item[n];
        for (int i = 0; i < n; i++) items[i] = new Item(dice.roll() >>> 20, i);
        Arrays.sort(items, Comparator.comparingInt(Item::key).thenComparing(Item::id, Comparator.reverseOrder()));
        int total = 0;
        for (Item item : items) total = total * 31 + (item.id ^ item.key);
        return total;
    }
}
