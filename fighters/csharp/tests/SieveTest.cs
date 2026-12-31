namespace Arena.Tests;

public class SieveTest
{
    [Theory]
    [InlineData(1, 1000, 0x0e64703d)]
    [InlineData(9, 1000, 0xbe299b54)]
    [InlineData(2026, 1000, 0x6be20e43)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Sieve.Run(seed, n));
}
