fun mix(seed: UInt, steps: Int): UInt {
    var x = seed
    for (i in 0u..<steps.toUInt()) {
        x = (x xor (x shr 13)) * 1597334677u
        x = (x xor (x shr 15)) + (i xor 2654435761u)
    }
    return x
}
