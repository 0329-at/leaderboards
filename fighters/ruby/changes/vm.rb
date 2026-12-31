PROGRAM = <<~CODE.freeze
  get 0 push 1664525 mul push 1013904223 add set 0
  get 0 push 13 shr push 255 and set 2
  get 2 load get 0 xor push 5 rot get 2 store
  get 1 get 2 load add set 1
  get 3 push 4294967295 add set 3
  get 3 jump 0 halt
CODE

def assemble(text)
  text.split.each_with_object([]) do |token, code|
    if token.match?(/\d/)
      code.last[1] = token.to_i
    else
      code << [token.to_sym, 0]
    end
  end
end

def execute(code, slots)
  memory = Array.new(256, 0)
  stack = []
  at = 0
  loop do
    op, arg = code[at]
    at += 1
    case op
    when :push then stack.push(arg)
    when :get then stack.push(slots[arg])
    when :set then slots[arg] = stack.pop
    when :load then stack.push(memory[stack.pop])
    when :store then memory[stack.pop] = stack.pop
    when :add then stack.push((stack.pop + stack.pop) & MASK)
    when :mul then stack.push((stack.pop * stack.pop) & MASK)
    when :xor then stack.push(stack.pop ^ stack.pop)
    when :and then stack.push(stack.pop & stack.pop)
    when :shr
      by = stack.pop
      stack.push(stack.pop >> by)
    when :rot
      by = stack.pop
      value = stack.pop
      stack.push((value << by | value >> 32 - by) & MASK)
    when :jump then at = arg unless stack.pop.zero?
    when :halt then return slots[1]
    end
  end
end

def vm(seed, loops)
  execute(assemble(PROGRAM), [seed, 0, 0, loops])
end
