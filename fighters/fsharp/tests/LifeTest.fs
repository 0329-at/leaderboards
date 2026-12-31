module LifeTest

open Xunit

[<Theory>]
[<InlineData(1u, 16, 4, 0x63ecb126u)>]
[<InlineData(9u, 16, 4, 0x0d6b5febu)>]
[<InlineData(2026u, 16, 4, 0xcf00c721u)>]
let ``gives the known answers`` seed size rounds answer =
    Assert.Equal(answer, Life.run seed size rounds)
