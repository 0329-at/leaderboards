package jobs;

import java.util.StringJoiner;
import java.util.regex.Pattern;

public class Regex {
    static final Pattern PATTERN = Pattern.compile("[a-z]+[0-9]+@[a-z]+\\.(?:com|org|net)");
    static final String[] ENDS = {"com", "org", "net"};

    static String letter(Dice dice, int n) {
        var pieces = new StringJoiner(" ");
        for (int i = 0; i < n; i++) {
            int kind = dice.roll() >>> 30;
            String piece = dice.word();
            if (kind == 0 || kind == 2) piece += dice.roll() >>> 20 & 255;
            if (kind < 3) piece += "@" + dice.word() + "." + (kind == 2 ? "xyz" : ENDS[Integer.remainderUnsigned(dice.roll(), 3)]);
            pieces.add(piece);
        }
        return pieces.toString();
    }

    public static int run(int seed, int n) {
        int total = 0;
        for (var match = PATTERN.matcher(letter(new Dice(seed), n)); match.find(); ) total = total * 31 + match.end();
        return total;
    }
}
