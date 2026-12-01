def solve(iter, sign)
  iter.tally.sort_by { |k, v| sign * v }.map { |k, v| k }.take(3).inject(1, :*)
end

def part1(iter) = solve(iter, -1)
def part2(iter) = solve(iter, 1)

data = STDIN.readlines.filter { |l| !l.chomp.empty? }.map { |l| l.to_i }

puts "Part 1: #{part1(data)}"
puts "Part 2: #{part2(data)}"
