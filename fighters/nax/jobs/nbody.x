mod jobs

import arch.arm64
import libc

type body_t = struct {
    f64 x
    f64 y
    f64 z
    f64 vx
    f64 vy
    f64 vz
    f64 mass
}

// a * b + c, rounded once.
#inline always
asm muladd(f64 a, f64 b, f64 c):f64 {
    f64 sum = arm64.FMADD a, b, c
    RET sum
}

fn nbody(num dice, num steps, num _):num {
    f64 sun = 39.47841760435743
    [body_t;5] all = [body_t{mass: sun}]
    for i in 1..5 {
        f64 far = (3 * i) as f64 + (dice.roll() >> 24) as f64 / 256.0
        all[i] = body_t{x: far, z: far / 16.0, vy: libc.sqrt(sun / far), mass: sun / (1000 * i) as f64}
    }
    for step in 0..steps {
        for i in 0..5 {
            var a = &all[i]
            f64 vx = a.vx
            f64 vy = a.vy
            f64 vz = a.vz
            for j in (i + 1)..5 {
                var b = &all[j]
                f64 x = a.x - b.x
                f64 y = a.y - b.y
                f64 z = a.z - b.z
                f64 near = muladd(x, x, muladd(y, y, z * z))
                f64 pull = 0.01 / (near * libc.sqrt(near))
                f64 p = b.mass * pull
                f64 q = a.mass * pull
                vx = muladd(x, -p, vx)
                vy = muladd(y, -p, vy)
                vz = muladd(z, -p, vz)
                b.vx = muladd(x, q, b.vx)
                b.vy = muladd(y, q, b.vy)
                b.vz = muladd(z, q, b.vz)
            }
            a.vx = vx
            a.vy = vy
            a.vz = vz
            a.x += vx * 0.01
            a.y += vy * 0.01
            a.z += vz * 0.01
        }
    }
    f64 energy = 0.0
    for i in 0..5 {
        var a = all[i]
        energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2.0
        for j in (i + 1)..5 {
            var b = all[j]
            energy -= a.mass * b.mass / libc.hypot(libc.hypot(a.x - b.x, a.y - b.y), a.z - b.z)
        }
    }
    return (libc.fabs(energy) * 10000000.0 + 0.5) as num
}
