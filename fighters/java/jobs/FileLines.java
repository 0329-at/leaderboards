package jobs;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.stream.IntStream;

public class FileLines {
    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        var path = Path.of("chore.txt");
        try {
            Files.write(path, IntStream.range(0, n).mapToObj(i -> dice.word()).toList());
            int total = 0;
            for (String line : Files.readAllLines(path)) total = total * 31 + Dice.fnv(line);
            Files.delete(path);
            return total;
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }
}
