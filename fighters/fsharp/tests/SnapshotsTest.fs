module SnapshotsTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 0xe171b969u)>]
[<InlineData(9u, 50, 0x099ec980u)>]
[<InlineData(2026u, 50, 0x1c7081bdu)>]
let ``gives the known answers`` seed n answer =
    Assert.Equal(answer, Snapshots.run seed n)
