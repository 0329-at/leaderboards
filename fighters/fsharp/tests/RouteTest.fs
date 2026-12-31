module RouteTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 0x0121baa8u)>]
[<InlineData(9u, 50, 0x40d3c8e8u)>]
[<InlineData(2026u, 50, 0x5f766293u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Route.run seed n)
