require "./kit"

class Body
  property x : Float64, y = 0.0, z : Float64
  property vx = 0.0, vy : Float64, vz = 0.0
  getter mass : Float64

  def initialize(@x, @z, @vy, @mass)
  end

  def move
    @x += @vx * 0.01
    @y += @vy * 0.01
    @z += @vz * 0.01
  end

  def pull(b)
    x = @x - b.x
    y = @y - b.y
    z = @z - b.z
    near = x * x + y * y + z * z
    force = 0.01 / (near * Math.sqrt(near))
    p = b.mass * force
    q = @mass * force
    @vx -= x * p
    @vy -= y * p
    @vz -= z * p
    b.vx += x * q
    b.vy += y * q
    b.vz += z * q
  end
end

def nbody(seed : UInt32, steps : UInt32) : UInt32
  dice = Dice.new(seed)
  sun = 4 * Math::PI**2
  bodies = [Body.new(0.0, 0.0, 0.0, sun)]
  (1..4).each do |i|
    far = 3 * i + (dice.roll >> 24) / 256
    bodies << Body.new(far, far / 16, Math.sqrt(sun / far), sun / (1000 * i))
  end
  pairs = bodies.combinations(2).map { |(a, b)| {a, b} }
  steps.times do
    pairs.each { |a, b| a.pull(b) }
    bodies.each(&.move)
  end
  motion = bodies.sum { |b| b.mass * (b.vx**2 + b.vy**2 + b.vz**2) / 2 }
  gravity = pairs.sum { |a, b| a.mass * b.mass / Math.sqrt((a.x - b.x)**2 + (a.y - b.y)**2 + (a.z - b.z)**2) }
  ((motion - gravity).abs * 1e7 + 0.5).to_u32
end
