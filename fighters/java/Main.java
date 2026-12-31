import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.util.Map;
import jobs.*;

public class Main {
    interface Job {
        int run(int seed, int a, int b);
    }

    static final Map<String, Job> JOBS = Map.ofEntries(
        Map.entry("base64", (seed, a, b) -> Base64s.run(seed, a)),
        Map.entry("bigint", Bigint::run),
        Map.entry("csv", (seed, a, b) -> Csv.run(seed, a)),
        Map.entry("dates", (seed, a, b) -> Dates.run(seed, a)),
        Map.entry("digest", Digest::run),
        Map.entry("files", (seed, a, b) -> FileLines.run(seed, a)),
        Map.entry("json", (seed, a, b) -> Json.run(seed, a)),
        Map.entry("life", Life::run),
        Map.entry("lru", Lru::run),
        Map.entry("markdown", (seed, a, b) -> Markdown.run(seed, a)),
        Map.entry("matrix", (seed, a, b) -> Matrix.run(seed, a)),
        Map.entry("mix", (seed, a, b) -> Mix.run(seed, a)),
        Map.entry("nbody", (seed, a, b) -> Nbody.run(seed, a)),
        Map.entry("parse", Parse::run),
        Map.entry("regex", (seed, a, b) -> Regex.run(seed, a)),
        Map.entry("route", (seed, a, b) -> Route.run(seed, a)),
        Map.entry("shapes", (seed, a, b) -> Shapes.run(seed, a)),
        Map.entry("sieve", (seed, a, b) -> Sieve.run(seed, a)),
        Map.entry("snapshots", (seed, a, b) -> Snapshots.run(seed, a)),
        Map.entry("sort", (seed, a, b) -> Sort.run(seed, a)),
        Map.entry("squeeze", (seed, a, b) -> Squeeze.run(seed, a)),
        Map.entry("trees", Trees::run),
        Map.entry("vm", (seed, a, b) -> Vm.run(seed, a)),
        Map.entry("words", (seed, a, b) -> Words.run(seed, a)));

    public static void main(String[] args) throws IOException {
        var lines = new BufferedReader(new InputStreamReader(System.in));
        for (String line; (line = lines.readLine()) != null; ) {
            String[] parts = line.split(" ");
            int[] n = new int[3];
            for (int i = 1; i < parts.length; i++) n[i - 1] = Integer.parseUnsignedInt(parts[i]);
            String hex = Integer.toHexString(JOBS.get(parts[0]).run(n[0], n[1], n[2]));
            System.out.println("0".repeat(8 - hex.length()) + hex);
        }
    }
}
