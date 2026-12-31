namespace Arena.Tests;

public class WordsTest
{
    [Theory]
    [InlineData(1, 100, 0x2cf3dbba)]
    [InlineData(9, 100, 0xb3284208)]
    [InlineData(2026, 100, 0xd96834a6)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Words.Run(seed, n));
}
