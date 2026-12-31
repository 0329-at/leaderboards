package jobs

object Vm:
  val PROGRAM = """
    get 0 push 1664525 mul push 1013904223 add set 0
    get 0 push 13 shr push 255 and set 2
    get 2 load get 0 xor push 5 rot get 2 store
    get 1 get 2 load add set 1
    get 3 push 4294967295 add set 3
    get 3 jump 0 halt
  """

  enum Op:
    case Push, Get, Set, Load, Store, Add, Mul, Xor, And, Shr, Rot, Jump, Halt

  case class Step(op: Op, arg: Int = 0)

  def assemble(text: String): Array[Step] =
    text.trim.split(raw"\s+").foldLeft(Vector.empty[Step]): (code, token) =>
      if token.head.isDigit then code.init :+ code.last.copy(arg = Integer.parseUnsignedInt(token))
      else code :+ Step(Op.valueOf(token.capitalize))
    .toArray

  def execute(code: Array[Step], slots: Array[Int]): Int =
    val memory = new Array[Int](256)
    val stack = new Array[Int](64)
    var top, at = 0

    inline def push(value: Int): Unit =
      stack(top) = value
      top += 1

    inline def pop(): Int =
      top -= 1
      stack(top)

    inline def both(inline f: (Int, Int) => Int): Unit =
      val b = pop()
      stack(top - 1) = f(stack(top - 1), b)

    while code(at).op != Op.Halt do
      val step = code(at)
      at += 1
      step.op match
        case Op.Push => push(step.arg)
        case Op.Get => push(slots(step.arg))
        case Op.Set => slots(step.arg) = pop()
        case Op.Load => push(memory(pop()))
        case Op.Store => memory(pop()) = pop()
        case Op.Add => both(_ + _)
        case Op.Mul => both(_ * _)
        case Op.Xor => both(_ ^ _)
        case Op.And => both(_ & _)
        case Op.Shr => both(_ >>> _)
        case Op.Rot => both(Integer.rotateLeft)
        case Op.Jump => if pop() != 0 then at = step.arg
        case Op.Halt =>
    slots(1)

  def run(seed: Int, loops: Int): Int = execute(assemble(PROGRAM), Array(seed, 0, 0, loops))
