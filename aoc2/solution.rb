COLORS = "roygbv"
INITIAL = "r"

def transform(program)
  program.chars.map do |c|
    COLORS.index(c)
  end
end

def normalize(program)
  program.map do |i|
    COLORS[i]
  end.join("")
end

def distance(initial, destination)
  if initial == destination
    COLORS.length
  else
    (destination - initial) % COLORS.length
  end
end

def part1(program)
  current = COLORS.index(INITIAL)
  program.sum do |index|
    delta = distance(current, index)
    current = index
    delta
  end
end

def part2(program)
  farthest = (0..COLORS.length).map do |i|
    by_distance = (0..COLORS.length).sort_by do |j|
      -1 * distance(i, j)
    end
    [i, by_distance]
  end.to_h
  moves = program.dup
  program = []
  current = COLORS.index(INITIAL)
  until moves.empty?
    moves.sort_by! do |m|
      farthest[current].index(m)
    end
    next_step = moves.shift
    program.push(next_step)
    current = next_step
  end
  program
end

STDIN.each_line do |program|
  program = program.strip
  next if program.empty?
  program = transform(program)
  puts "Part 1: #{part1(program)}"
  rearranged = part2(program)
  puts "Part 2: #{part1(rearranged)}"
end
