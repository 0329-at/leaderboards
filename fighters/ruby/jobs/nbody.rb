require_relative 'kit'

class Body
  attr_accessor :x, :y, :z, :vx, :vy, :vz
  attr_reader :mass

  def initialize(x, z, vy, mass)
    @x = x
    @z = z
    @vy = vy
    @y = @vx = @vz = 0.0
    @mass = mass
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

def nbody(seed, steps)
  dice = Dice.new(seed)
  sun = 4 * Math::PI**2
  bodies = [Body.new(0.0, 0.0, 0.0, sun)]
  (1..4).each do |i|
    far = 3 * i + (dice.roll >> 24) / 256.0
    bodies << Body.new(far, far / 16, Math.sqrt(sun / far), sun / (1000 * i))
  end
  pairs = bodies.combination(2).to_a #: Array[[Body, Body]]
  steps.times do
    pairs.each { |a, b| a.pull(b) }
    bodies.each(&:move)
  end
  motion = bodies.sum(0.0) { |b| b.mass * (b.vx**2 + b.vy**2 + b.vz**2) / 2 } #: Float
  gravity = pairs.sum(0.0) { |a, b| a.mass * b.mass / Math.sqrt((a.x - b.x)**2 + (a.y - b.y)**2 + (a.z - b.z)**2) } #: Float
  ((motion - gravity).abs * 1e7 + 0.5).to_i
end
