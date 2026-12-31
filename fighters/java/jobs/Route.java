package jobs;

import java.util.Arrays;
import java.util.Comparator;
import java.util.PriorityQueue;

public class Route {
    record Road(int to, int cost) {}

    record Stop(int far, int at) {}

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var roads = new Road[n][5];
        for (int i = 0; i < n; i++) {
            for (int k = 0; k < 4; k++) roads[i][k] = new Road(Integer.remainderUnsigned(dice.roll(), n), 1 + (dice.roll() >>> 24));
            roads[i][4] = new Road((i + 1) % n, 200);
        }
        int[] best = new int[n];
        Arrays.fill(best, Integer.MAX_VALUE);
        best[0] = 0;
        var queue = new PriorityQueue<Stop>(Comparator.comparingInt(Stop::far));
        queue.add(new Stop(0, 0));
        while (!queue.isEmpty()) {
            Stop stop = queue.remove();
            if (stop.far > best[stop.at]) continue;
            for (Road road : roads[stop.at]) {
                int far = stop.far + road.cost;
                if (far >= best[road.to]) continue;
                best[road.to] = far;
                queue.add(new Stop(far, road.to));
            }
        }
        return Arrays.stream(best).reduce(0, (total, far) -> total * 31 + far);
    }
}
