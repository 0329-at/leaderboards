module CsvTest

open Xunit

[<Theory>]
[<InlineData(1u, 20, 0x1ab336bbu)>]
[<InlineData(9u, 20, 0x0bbafe57u)>]
[<InlineData(2026u, 20, 0x17b9509du)>]
let ``gives the known answers`` seed n answer = Assert.Equal(answer, Csv.run seed n)
