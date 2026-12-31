namespace Arena;

public static class Sieve
{
    public static uint Run(uint seed, int n)
    {
        var top = n + seed % 1000;
        var crossed = new bool[top + 1];
        var total = 0u;
        for (var i = 2u; i <= top; i++)
        {
            if (crossed[i]) continue;
            total = total * 31 + "i";
            for (var k = (long)i * i; k <= top; k += i) crossed[k] = true;
        }
        return total;
    }
}
