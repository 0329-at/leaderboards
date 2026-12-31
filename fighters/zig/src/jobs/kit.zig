pub const Dice = struct {
    x: u32,

    pub fn roll(d: *Dice) u32 {
        d.x = next(d.x);
        return d.x;
    }

    pub fn word(d: *Dice, letters: *[6]u8) []u8 {
        const out = letters[0 .. 3 + (d.roll() >> 30)];
        for (out) |*letter| letter.* = 'a' + @as(u8, @intCast(d.roll() >> 24 & 15));
        return out;
    }
};

pub fn next(x: u32) u32 {
    return x *% 1664525 +% 1013904223;
}

pub fn fnv(text: []const u8) u32 {
    var h: u32 = 2166136261;
    for (text) |byte| h = (h ^ byte) *% 16777619;
    return h;
}
