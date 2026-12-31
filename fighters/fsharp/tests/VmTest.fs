module VmTest

open Xunit

[<Theory>]
[<InlineData(1u, 50, 0xdda98940u)>]
[<InlineData(9u, 50, 0x7d1037e7u)>]
[<InlineData(2026u, 50, 0x65ab6881u)>]
let ``gives the known answers`` seed loops answer = Assert.Equal(answer, Vm.run seed loops)
