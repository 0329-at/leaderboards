PROGRAM = <<-CODE
  get 0 push 1664525 mul push 1013904223 add set 0
  get 0 push 13 shr push 255 and set 2
  get 2 load get 0 xor push 5 rot get 2 store
  get 1 get 2 load add set 1
  get 3 push 4294967295 add set 3
  get 3 jump 0 halt
  CODE

enum Op
  Push
  Get
  Set
  Load
  Store
  Add
  Mul
  Xor
  And
  Shr
  Rot
  Jump
  Halt
end

def assemble(text)
  code = [] of {Op, UInt32}
  text.split do |token|
    if arg = token.to_u32?
      code << {code.pop[0], arg}
    else
      code << {Op.parse(token), 0_u32}
    end
  end
  code
end

def execute(code, slots)
  memory = Array.new(256, 0_u32)
  stack = [] of UInt32
  at = 0_u32
  loop do
    op, arg = code[at]
    at += 1
    case op
    in .push?  then stack << arg
    in .get?   then stack << slots[arg]
    in .set?   then slots[arg] = stack.pop
    in .load?  then stack << memory[stack.pop]
    in .store? then memory[stack.pop] = stack.pop
    in .add?   then stack << stack.pop &+ stack.pop
    in .mul?   then stack << stack.pop &* stack.pop
    in .xor?   then stack << (stack.pop ^ stack.pop)
    in .and?   then stack << (stack.pop & stack.pop)
    in .shr?
      by = stack.pop
      stack << (stack.pop >> by)
    in .rot?
      by = stack.pop
      stack << stack.pop.rotate_left(by)
    in .jump? then at = arg if stack.pop != 0
    in .halt? then return slots[1]
    end
  end
end

def vm(seed : UInt32, loops : UInt32) : UInt32
  execute(assemble(PROGRAM), [seed, 0_u32, 0_u32, loops])
end
