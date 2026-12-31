namespace Arena.Tests;

public class SortTest
{
    [Theory]
    [InlineData(1, 100, 0x4469fb69)]
    [InlineData(9, 100, 0xf1ab87d8)]
    [InlineData(2026, 100, 0xd0eca2f6)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Sort.Run(seed, n));
}
