namespace Arena.Tests;

public class RegexTest
{
    [Theory]
    [InlineData(1, 50, 0x87205c18)]
    [InlineData(9, 50, 0x6b5d1a4e)]
    [InlineData(2026, 50, 0x09eb6b7f)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Regexes.Run(seed, n));
}
