using CsvHelper;

namespace Arena;

[CsvRecord]
public partial record Row(string City, string Note, uint Amount);

public static class Csv
{
    static readonly string[] Cities = ["cairo", "lima", "oslo", "tokyo"];

    static Row Someone(Dice dice)
    {
        var city = Cities[dice.Roll() >> 30];
        var quoted = dice.Roll() >> 31 == 1;
        var note = dice.Word();
        if (quoted) note += $", \"{dice.Word()}\"";
        return new(city, note, dice.Roll() >> 20);
    }

    static string Table(Dice dice, int n)
    {
        var text = new StringWriter();
        using (var writer = CsvWriter.Create(text)) writer.WriteRecords(Enumerable.Range(0, n).Select(_ => Someone(dice)));
        return text.ToString();
    }

    public static uint Run(uint seed, int n)
    {
        var sums = new Dictionary<string, uint>();
        using var reader = CsvReader.FromText(Table(new Dice(seed), n));
        foreach (var (city, note, amount) in reader.GetRecords<Row>())
            sums[city] = sums.GetValueOrDefault(city) + amount + (uint)note.Length;
        return Cities.Aggregate(0u, (total, city) => total * 31 + sums.GetValueOrDefault(city));
    }
}
