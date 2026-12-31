module Base64Test

open Xunit

[<Theory>]
[<InlineData(1u, 100, 0x591991d7u)>]
[<InlineData(9u, 100, 0xf282c169u)>]
[<InlineData(2026u, 100, 0x0cf7e580u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Base64.run seed n)
