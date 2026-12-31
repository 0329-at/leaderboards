module Nbody

open System
open Dice

type Body =
    {
        mutable X: float
        mutable Y: float
        mutable Z: float
        mutable VX: float
        mutable VY: float
        mutable VZ: float
        Mass: float
    }

let body x z vy mass =
    {
        X = x
        Y = 0.0
        Z = z
        VX = 0.0
        VY = vy
        VZ = 0.0
        Mass = mass
    }

let pull a b =
    let x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z
    let near = x * x + y * y + z * z
    let pull = 0.01 / (near * sqrt near)
    let p, q = b.Mass * pull, a.Mass * pull
    a.VX <- a.VX - x * p
    a.VY <- a.VY - y * p
    a.VZ <- a.VZ - z * p
    b.VX <- b.VX + x * q
    b.VY <- b.VY + y * q
    b.VZ <- b.VZ + z * q

let move b =
    b.X <- b.X + b.VX * 0.01
    b.Y <- b.Y + b.VY * 0.01
    b.Z <- b.Z + b.VZ * 0.01

let kinetic b =
    b.Mass * (b.VX * b.VX + b.VY * b.VY + b.VZ * b.VZ) / 2.0

let potential (a, b) =
    let x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z
    a.Mass * b.Mass / sqrt (x * x + y * y + z * z)

let run seed steps =
    let dice = Dice seed
    let sun = 4.0 * Math.PI * Math.PI

    let bodies =
        [|
            body 0.0 0.0 0.0 sun
            for i in 1.0 .. 4.0 do
                let far = 3.0 * i + float (dice.Roll() >>> 24) / 256.0
                body far (far / 16.0) (sqrt (sun / far)) (sun / (1000.0 * i))
        |]

    let pairs =
        [|
            for i in 0..4 do
                for j in i + 1 .. 4 -> bodies[i], bodies[j]
        |]

    for _ in 1..steps do
        for a, b in pairs do
            pull a b

        for b in bodies do
            move b

    let energy = Array.sumBy kinetic bodies - Array.sumBy potential pairs
    uint32 (abs energy * 1e7 + 0.5)
