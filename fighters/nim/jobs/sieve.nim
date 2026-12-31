import kit

func run*(seed, n: uint32): uint32 =
  let top = int(n + seed mod 1000)
  var crossed = newSeq[bool](top + 1)
  for i in 2 .. top:
    if not crossed[i]:
      result = fold(result, uint32 i)
      for k in countup(i * i, top, i):
        crossed[k] = true
