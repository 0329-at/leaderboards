namespace Arena.Tests;

public class TreesTest
{
    [Theory]
    [InlineData(1, 4, 2, 0x1675ebf7)]
    [InlineData(9, 4, 2, 0x176ad8af)]
    [InlineData(2026, 4, 2, 0xa72148fc)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Trees.Run(seed, n, rounds));
}
