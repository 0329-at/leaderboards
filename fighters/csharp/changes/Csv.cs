using CsvHelper;

namespace Arena;

[CsvRecord]
public partial record Row(string City, string Note, string Amount);

public static class Csv
{
    static readonly string[] Cities = ["cairo", "lima", "oslo", "tokyo"];

    static Row Someone(Dice dice)
    {
        var city = Cities[dice.Roll() >> 30];
        var quoted = dice.Roll() >> 31 == 1;
        var note = dice.Word();
        if (quoted) note += $", \"{dice.Word()}\"";
        var amount = dice.Roll() >> 20;
        return new(city, note, dice.Roll() >> 29 == 0 ? "n/a" : $"{amount}");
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
        var bad = new List<uint>();
        using var reader = CsvReader.FromText(Table(new Dice(seed), n));
        foreach (var (city, note, text) in reader.GetRecords<Row>())
        {
            if (uint.TryParse(text, out var amount)) sums[city] = sums.GetValueOrDefault(city) + amount + (uint)note.Length;
            else bad.Add((uint)reader.RowNumber);
        }
        return Cities.Select(city => sums.GetValueOrDefault(city)).Concat(bad).Aggregate(0u, (total, number) => total * 31 + number);
    }
}
