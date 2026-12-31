package jobs;

import java.util.HashMap;

public class Words {
    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var counts = new HashMap<String, Integer>();
        for (int i = 0; i < n; i++) counts.merge(dice.word(), 1, Integer::sum);
        int total = 0;
        for (var entry : counts.entrySet()) total += Dice.fnv(entry.getKey()) * entry.getValue() * entry.getValue();
        return total ^ counts.size();
    }
}
