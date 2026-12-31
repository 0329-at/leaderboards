module Vm

open System
open System.Collections.Generic
open System.Numerics

let program =
    """
    get 0 push 1664525 mul push 1013904223 add set 0
    get 0 push 13 shr push 255 and set 2
    get 2 load get 0 xor push 5 rot get 2 store
    get 1 get 2 load add set 1
    get 3 push 4294967295 add set 3
    get 3 jump 0 halt
    """

type Op =
    | Push = 0
    | Get = 1
    | Set = 2
    | Load = 3
    | Store = 4
    | Add = 5
    | Mul = 6
    | Xor = 7
    | And = 8
    | Shr = 9
    | Jump = 10
    | Halt = 11
    | Rot = 12

let rec assemble tokens =
    match tokens with
    | op :: (arg: string) :: rest when Char.IsDigit arg[0] ->
        struct (Enum.Parse<Op>(op, true), uint32 arg) :: assemble rest
    | op :: rest -> struct (Enum.Parse<Op>(op, true), 0u) :: assemble rest
    | [] -> []

let execute (code: struct (Op * uint32)[]) (slots: uint32[]) =
    let memory = Array.zeroCreate 256
    let stack = Stack()

    let rec step at =
        let struct (op, arg) = code[at]

        match op with
        | Op.Push -> stack.Push arg
        | Op.Get -> stack.Push slots[int arg]
        | Op.Set -> slots[int arg] <- stack.Pop()
        | Op.Load -> stack.Push memory[int (stack.Pop())]
        | Op.Store -> memory[int (stack.Pop())] <- stack.Pop()
        | Op.Add -> stack.Push(stack.Pop() + stack.Pop())
        | Op.Mul -> stack.Push(stack.Pop() * stack.Pop())
        | Op.Xor -> stack.Push(stack.Pop() ^^^ stack.Pop())
        | Op.And -> stack.Push(stack.Pop() &&& stack.Pop())
        | Op.Shr ->
            let places = int (stack.Pop())
            stack.Push(stack.Pop() >>> places)
        | Op.Rot ->
            let places = int (stack.Pop())
            stack.Push(BitOperations.RotateLeft(stack.Pop(), places))
        | _ -> ()

        match op with
        | Op.Halt -> slots[1]
        | Op.Jump when stack.Pop() <> 0u -> step (int arg)
        | _ -> step (at + 1)

    step 0

let run seed loops =
    let tokens = program.Split([| ' '; '\n' |], StringSplitOptions.RemoveEmptyEntries)
    execute (Array.ofList (assemble (List.ofArray tokens))) [| seed; 0u; 0u; uint32 loops |]
