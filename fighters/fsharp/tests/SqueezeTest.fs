module SqueezeTest

open Xunit

[<Theory>]
[<InlineData(1u, 200, 0x49bb9b88u)>]
[<InlineData(9u, 200, 0x5bc7375au)>]
[<InlineData(2026u, 200, 0x42df79bau)>]
let ``gives the known answers`` seed n answer =
    Assert.Equal(answer, Squeeze.run seed n)
