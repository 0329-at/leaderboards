package jobs;

import java.io.IOException;
import java.io.StringReader;
import java.io.StringWriter;
import java.io.UncheckedIOException;
import java.util.HashMap;
import org.apache.commons.csv.CSVFormat;
import org.apache.commons.csv.CSVPrinter;

public class Csv {
    static final String[] CITIES = {"cairo", "lima", "oslo", "tokyo"};
    static final CSVFormat FORMAT = CSVFormat.RFC4180.builder().setHeader("city", "note", "amount").setSkipHeaderRecord(true).get();

    static String table(Dice dice, int n) throws IOException {
        var out = new StringWriter();
        try (var printer = new CSVPrinter(out, CSVFormat.RFC4180)) {
            printer.printRecord("city", "note", "amount");
            for (int i = 0; i < n; i++) {
                String city = CITIES[dice.roll() >>> 30];
                boolean quoted = dice.roll() >>> 31 == 1;
                String note = dice.word();
                if (quoted) note += ", \"" + dice.word() + '"';
                printer.printRecord(city, note, dice.roll() >>> 20);
            }
        }
        return out.toString();
    }

    public static int run(int seed, int n) {
        var sums = new HashMap<String, Integer>();
        try (var rows = FORMAT.parse(new StringReader(table(new Dice(seed), n)))) {
            for (var row : rows) sums.merge(row.get("city"), Integer.parseInt(row.get("amount")) + row.get("note").length(), Integer::sum);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        int total = 0;
        for (String city : CITIES) total = total * 31 + sums.getOrDefault(city, 0);
        return total;
    }
}
