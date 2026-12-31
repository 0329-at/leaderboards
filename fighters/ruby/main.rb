Dir["#{__dir__}/jobs/*.rb"].each { |file| require file }

$stdout.sync = true
while (line = $stdin.gets)
  job, *numbers = line.split
  puts format('%08x', send(job.to_s, *numbers.map(&:to_i)) & MASK)
end
