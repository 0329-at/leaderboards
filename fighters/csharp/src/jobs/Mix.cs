namespace Arena;

public static class Mix
{
    public static uint Run(uint x, int steps)
    {
        for (var i = 0u; i < steps; i++)
        {
            x = (x ^ x >> 13) * 1597334677;
            x = (x ^ x >> 15) + (i ^ 2654435761);
        }
        return x;
    }
}
