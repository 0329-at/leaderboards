module JsonTest

open Xunit

[<Theory>]
[<InlineData(1u, 20, 0xf791ede3u)>]
[<InlineData(9u, 20, 0x3b2fa895u)>]
[<InlineData(2026u, 20, 0x23ed4cbau)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Json.run seed n)
