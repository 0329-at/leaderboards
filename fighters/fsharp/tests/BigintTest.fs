module BigintTest

open Xunit

[<Theory>]
[<InlineData(1u, 5, 2, 0xb8b10f3du)>]
[<InlineData(9u, 5, 2, 0x0821646cu)>]
[<InlineData(2026u, 5, 2, 0x9079bbb2u)>]
let ``gives the known answers`` seed n rounds answer =
    Assert.Equal(answer, Bigint.run seed n rounds)
