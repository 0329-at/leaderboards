package jobs;

import java.time.LocalDate;

public class Dates {
    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        int total = 0;
        for (int i = 0; i < n; i++) {
            int days = Integer.remainderUnsigned(dice.roll(), 40000);
            LocalDate date = LocalDate.ofEpochDay(days);
            if (LocalDate.parse(date.toString()).toEpochDay() != days) return 0;
            total = total * 31 + Dice.fnv(date + " " + date.getDayOfWeek().getValue());
        }
        return total;
    }
}
