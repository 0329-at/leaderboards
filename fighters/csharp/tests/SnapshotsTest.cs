namespace Arena.Tests;

public class SnapshotsTest
{
    [Theory]
    [InlineData(1, 50, 0xe171b969)]
    [InlineData(9, 50, 0x099ec980)]
    [InlineData(2026, 50, 0x1c7081bd)]
    public void GivesTheKnownAnswers(uint seed, int n, uint answer) => Assert.Equal(answer, Snapshots.Run(seed, n));
}
