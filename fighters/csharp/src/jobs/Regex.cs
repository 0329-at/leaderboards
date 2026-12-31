using System.Text.RegularExpressions;

namespace Arena;

public static partial class Regexes
{
    static readonly string[] Ends = ["com", "org", "net"];

    [GeneratedRegex(@"[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)")]
    private static partial Regex Address { get; }

    static string Letter(Dice dice, int n)
    {
        var pieces = new string[n];
        for (var i = 0; i < n; i++)
        {
            var kind = dice.Roll() >> 30;
            var piece = dice.Word();
            if (kind is 0 or 2) piece += dice.Roll() >> 20 & 255;
            if (kind < 3) piece += $"@{dice.Word()}.{(kind == 2 ? "xyz" : Ends[dice.Roll() % 3])}";
            pieces[i] = piece;
        }
        return string.Join(' ', pieces);
    }

    public static uint Run(uint seed, int n)
    {
        var total = 0u;
        foreach (var match in Address.EnumerateMatches(Letter(new Dice(seed), n))) total = total * 31 + (uint)(match.Index + match.Length);
        return total;
    }
}
