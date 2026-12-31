require "./jobs/*"

STDIN.each_line do |line|
  job, *numbers = line.split
  seed, a = numbers.map(&.to_u32)
  b = numbers[2]?.try(&.to_u32) || 0_u32
  answer = {% begin %}
    case job
    {% for name in %w[base64 csv dates files json markdown matrix mix nbody regex route shapes sieve snapshots sort squeeze vm words] %}
      when {{name}} then {{name.id}}(seed, a)
    {% end %}
    {% for name in %w[bigint digest life lru parse trees] %}
      when {{name}} then {{name.id}}(seed, a, b)
    {% end %}
    else abort "no job called #{job}"
    end
  {% end %}
  puts answer.to_s(16, precision: 8)
  STDOUT.flush
end
