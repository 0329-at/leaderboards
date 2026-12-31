namespace Arena.Tests;

public class ShapesTest
{
    [Theory]
    [InlineData(1, 2000, 0xe1c9c808)]
    [InlineData(9, 2000, 0xf7de4a34)]
    [InlineData(2026, 2000, 0x76c67dff)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Shapes.Run(seed, n));
}
