module DatesTest

open Xunit

[<Theory>]
[<InlineData(1u, 20, 0xcf77366du)>]
[<InlineData(9u, 20, 0x10e41e19u)>]
[<InlineData(2026u, 20, 0x02a64521u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Dates.run seed n)
