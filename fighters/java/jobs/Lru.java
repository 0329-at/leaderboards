package jobs;

import java.util.LinkedHashMap;
import java.util.Map;

public class Lru {
    @SuppressWarnings("serial")
    static class Cache extends LinkedHashMap<Integer, Integer> {
        final int room;

        Cache(int room) {
            super(16, 0.75f, true);
            this.room = room;
        }

        @Override
        protected boolean removeEldestEntry(Map.Entry<Integer, Integer> eldest) {
            return size() > room;
        }
    }

    public static int run(int seed, int room, int steps) {
        var dice = new Dice(seed);
        var cache = new Cache(room);
        int total = 0;
        for (int i = 0; i < steps; i++) {
            int x = dice.roll(), key = (x >>> 8) % (room * 2);
            Integer value = cache.get(key);
            if (value == null) cache.put(key, x);
            total = total * 31 + (value == null ? 1 : value);
        }
        return total;
    }
}
