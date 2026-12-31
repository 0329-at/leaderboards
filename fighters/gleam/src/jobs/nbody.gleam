import gleam/float
import gleam/int.{bitwise_shift_right as shr}
import gleam/list
import jobs/kit

const pi = 3.141592653589793

type Body {
  Body(
    x: Float,
    y: Float,
    z: Float,
    vx: Float,
    vy: Float,
    vz: Float,
    mass: Float,
  )
}

fn root(x: Float) -> Float {
  let assert Ok(root) = float.square_root(x)
  root
}

fn planet(number: Int, x: Int) -> Body {
  let sun = 4.0 *. pi *. pi
  let far = int.to_float(3 * number) +. int.to_float(shr(x, 24)) /. 256.0
  let mass = sun /. int.to_float(1000 * number)
  Body(far, 0.0, far /. 16.0, 0.0, root(sun /. far), 0.0, mass)
}

/// The first body and each of the others pull at each other. Then it's the next one's turn.
fn pull(bodies: List(Body)) -> List(Body) {
  case bodies {
    [] -> []
    [a, ..others] -> {
      let #(a, others) =
        list.map_fold(others, a, fn(a, b) {
          let x = a.x -. b.x
          let y = a.y -. b.y
          let z = a.z -. b.z
          let near = x *. x +. y *. y +. z *. z
          let pull = 0.01 /. { near *. root(near) }
          let p = b.mass *. pull
          let q = a.mass *. pull
          #(
            Body(
              ..a,
              vx: a.vx -. x *. p,
              vy: a.vy -. y *. p,
              vz: a.vz -. z *. p,
            ),
            Body(
              ..b,
              vx: b.vx +. x *. q,
              vy: b.vy +. y *. q,
              vz: b.vz +. z *. q,
            ),
          )
        })
      [a, ..pull(others)]
    }
  }
}

fn move(b: Body) -> Body {
  Body(
    ..b,
    x: b.x +. b.vx *. 0.01,
    y: b.y +. b.vy *. 0.01,
    z: b.z +. b.vz *. 0.01,
  )
}

fn energy(bodies: List(Body), sum: Float) -> Float {
  let sum =
    list.fold(bodies, sum, fn(sum, b) {
      let speed = b.vx *. b.vx +. b.vy *. b.vy +. b.vz *. b.vz
      sum +. b.mass *. speed /. 2.0
    })
  use sum, #(a, b) <- list.fold(list.combination_pairs(bodies), sum)
  let x = a.x -. b.x
  let y = a.y -. b.y
  let z = a.z -. b.z
  sum -. a.mass *. b.mass /. root(x *. x +. y *. y +. z *. z)
}

pub fn run(seed: Int, steps: Int) -> Int {
  let sun = Body(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 4.0 *. pi *. pi)
  let planets =
    list.index_map(kit.rolls(seed, 4).0, fn(x, i) { planet(i + 1, x) })
  let bodies =
    int.range(0, steps, [sun, ..planets], fn(bodies, _) {
      list.map(pull(bodies), move)
    })
  float.truncate(float.absolute_value(energy(bodies, 0.0)) *. 1.0e7 +. 0.5)
}
