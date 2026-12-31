namespace Arena.Tests;

public class RouteTest
{
    [Theory]
    [InlineData(1, 50, 0x0121baa8)]
    [InlineData(9, 50, 0x40d3c8e8)]
    [InlineData(2026, 50, 0x5f766293)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Route.Run(seed, n));
}
