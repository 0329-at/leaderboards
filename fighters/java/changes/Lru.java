package jobs;

import java.util.LinkedHashMap;
import java.util.Map;

public class Lru {
    record Entry(int value, int since) {}

    @SuppressWarnings("serial")
    static class Cache extends LinkedHashMap<Integer, Entry> {
        final int room;

        Cache(int room) {
            super(16, 0.75f, true);
            this.room = room;
        }

        @Override
        protected boolean removeEldestEntry(Map.Entry<Integer, Entry> eldest) {
            return size() > room;
        }

        Integer get(int key, int now) {
            Entry entry = get(key);
            if (entry == null) return null;
            if (now - entry.since < room) return entry.value;
            remove(key);
            return null;
        }
    }

    public static int run(int seed, int room, int steps) {
        var dice = new Dice(seed);
        var cache = new Cache(room);
        int total = 0;
        for (int now = 0; now < steps; now++) {
            int x = dice.roll(), key = (x >>> 8) % (room * 2);
            Integer value = cache.get(key, now);
            if (value == null) cache.put(key, new Entry(x, now));
            total = total * 31 + (value == null ? 1 : value);
        }
        return total;
    }
}
