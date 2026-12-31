module MatrixTest

open Xunit

[<Theory>]
[<InlineData(1u, 8, 0x1937b450u)>]
[<InlineData(9u, 8, 0x3716b440u)>]
[<InlineData(2026u, 8, 0x26c7cb53u)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Matrix.run seed n)
