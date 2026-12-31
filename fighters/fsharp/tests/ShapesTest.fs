module ShapesTest

open Xunit

[<Theory>]
[<InlineData(1u, 2000, 0xe1c9c808u)>]
[<InlineData(9u, 2000, 0xf7de4a34u)>]
[<InlineData(2026u, 2000, 0x76c67dffu)>]
let ``gives the known answers`` seed steps answer =
    Assert.Equal(answer, Shapes.run seed steps)
