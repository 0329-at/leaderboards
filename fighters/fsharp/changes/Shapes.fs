module Shapes

open System.Numerics
open Dice

[<AbstractClass>]
type Shape(state: uint32) =
    member val State = state with get, set
    abstract Hit: uint32 -> uint32

type Adder(state) =
    inherit Shape(state)

    override shape.Hit x =
        shape.State <- shape.State + x
        shape.State >>> 3

type Scaler(state) =
    inherit Shape(state)

    override shape.Hit x =
        shape.State <- (shape.State ^^^ x) * 31u
        shape.State >>> 5

type Turner(state) =
    inherit Shape(state)

    override shape.Hit x =
        shape.State <- BitOperations.RotateLeft(shape.State, 5) + x
        shape.State

type Counter(state) =
    inherit Shape(state)

    override shape.Hit x =
        shape.State <- shape.State + 1u
        shape.State * x

type Mixer(state) =
    inherit Shape(state)

    override shape.Hit x =
        shape.State <- (shape.State + x) ^^^ (shape.State >>> 7)
        shape.State >>> 1

let make x : Shape =
    match x % 5u with
    | 0u -> Adder x
    | 1u -> Scaler x
    | 2u -> Turner x
    | 3u -> Counter x
    | _ -> Mixer x

let run seed steps =
    let dice = Dice seed
    let rolls = Array.init 1024 (fun _ -> dice.Roll())
    let shapes = Array.map make rolls
    let mutable x = Array.last rolls

    for _ in 1..steps do
        x <- roll x ^^^ shapes[int (x >>> 12 &&& 1023u)].Hit x

    for shape in shapes do
        x <- x * 33u + shape.Hit 1u

    x
