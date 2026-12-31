namespace Arena;

public static class Dates
{
    static readonly DateOnly Epoch = new(1970, 1, 1);

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var total = 0u;
        for (var i = 0; i < n; i++)
        {
            var date = Epoch.AddDays((int)(dice.Roll() % 40000));
            var text = date.ToString("yyyy-MM-dd");
            if (DateOnly.ParseExact(text, "yyyy-MM-dd") != date) return 0;
            var weekday = date.DayOfWeek == DayOfWeek.Sunday ? 7 : (int)date.DayOfWeek;
            total = total * 31 + Dice.Fnv($"{text} {weekday}");
        }
        return total;
    }
}
