package jobs;

import java.util.Arrays;
import java.util.Base64;

public class Base64s {
    public static int run(int seed, int n) {
        byte[] data = new Dice(seed).bytes(n);
        String text = Base64.getEncoder().encodeToString(data);
        return Arrays.equals(Base64.getDecoder().decode(text), data) ? Dice.fnv(text) : 0;
    }
}
