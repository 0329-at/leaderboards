using System.Text;

namespace Arena;

public class Dice(uint seed)
{
    public uint X { get; private set; } = seed;

    public static uint Next(uint x) => x * 1664525 + 1013904223;

    public uint Roll() => X = Next(X);

    public string Word()
    {
        var letters = new char[3 + (Roll() >> 30)];
        for (var i = 0; i < letters.Length; i++) letters[i] = (char)('a' + (Roll() >> 24 & 15));
        return new string(letters);
    }

    public byte[] Bytes(int n)
    {
        var data = new byte[n];
        for (var i = 0; i < n; i++) data[i] = (byte)(Roll() >> 24);
        return data;
    }

    public static uint Fnv(ReadOnlySpan<byte> data)
    {
        var h = 2166136261;
        foreach (var b in data) h = (h ^ b) * 16777619;
        return h;
    }

    public static uint Fnv(string text) => Fnv(Encoding.UTF8.GetBytes(text));
}
