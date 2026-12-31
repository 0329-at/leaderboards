namespace Arena.Tests;

public class ParseTest
{
    [Theory]
    [InlineData(1, 50, 2, 0x918887bd)]
    [InlineData(9, 50, 2, 0x2f8d9551)]
    [InlineData(2026, 50, 2, 0x8cbe556f)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Parse.Run(seed, n, rounds));
}
