namespace Arena.Tests;

public class DigestTest
{
    [Theory]
    [InlineData(1, 100, 3, 0x096af1d8)]
    [InlineData(9, 100, 3, 0x26031f4c)]
    [InlineData(2026, 100, 3, 0xe3742221)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Digest.Run(seed, n, rounds));
}
