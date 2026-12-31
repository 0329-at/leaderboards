namespace Arena;

public static class Base64
{
    public static uint Run(uint seed, int n)
    {
        var data = new Dice(seed).Bytes(n);
        var text = Convert.ToBase64String(data);
        return Convert.FromBase64String(text).SequenceEqual(data) ? Dice.Fnv(text) : 0;
    }
}
