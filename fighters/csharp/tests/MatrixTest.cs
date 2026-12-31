namespace Arena.Tests;

public class MatrixTest
{
    [Theory]
    [InlineData(1, 8, 0x1937b450)]
    [InlineData(9, 8, 0x3716b440)]
    [InlineData(2026, 8, 0x26c7cb53)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Matrix.Run(seed, n));
}
