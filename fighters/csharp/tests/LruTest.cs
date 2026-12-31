namespace Arena.Tests;

public class LruTest
{
    [Theory]
    [InlineData(1, 10, 200, 0xf352ff62)]
    [InlineData(9, 10, 200, 0x8b90ff8e)]
    [InlineData(2026, 10, 200, 0x72c6d165)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Lru.Run(seed, n, rounds));
}
