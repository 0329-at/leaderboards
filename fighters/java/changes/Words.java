package jobs;

import java.util.Comparator;
import java.util.HashMap;
import java.util.Map;

public class Words {
    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var counts = new HashMap<String, Integer>();
        for (int i = 0; i < n; i++) counts.merge(dice.word(), 1, Integer::sum);
        var order = Map.Entry.<String, Integer>comparingByValue(Comparator.reverseOrder()).thenComparing(Map.Entry.comparingByKey());
        int total = 0;
        for (var entry : counts.entrySet().stream().sorted(order).limit(10).toList()) {
            total = total * 31 + Dice.fnv(entry.getKey()) + entry.getValue();
        }
        return total;
    }
}
