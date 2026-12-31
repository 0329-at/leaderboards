require 'minitest/autorun'
Dir["#{__dir__}/../jobs/*.rb"].each { |file| require file }
