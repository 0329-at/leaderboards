module ParseTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 2, 0x918887bdu)>]
[<InlineData(9u, 50, 2, 0x2f8d9551u)>]
[<InlineData(2026u, 50, 2, 0x8cbe556fu)>]
let ``gives the known answers`` seed terms rounds answer =
    Assert.Equal(answer, Parse.run seed terms rounds)
