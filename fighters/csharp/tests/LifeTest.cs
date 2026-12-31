namespace Arena.Tests;

public class LifeTest
{
    [Theory]
    [InlineData(1, 16, 4, 0x63ecb126)]
    [InlineData(9, 16, 4, 0x0d6b5feb)]
    [InlineData(2026, 16, 4, 0xcf00c721)]
    public void GivesTheKnownAnswers(uint seed, int n, int rounds, uint answer) => Assert.Equal(answer, Life.Run(seed, n, rounds));
}
