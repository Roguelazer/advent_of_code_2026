def read_input
  seed = STDIN.readline.strip.delete_prefix("Seed: ")
  start = STDIN.readline.strip.delete_prefix("Password start: ").to_i
  length = STDIN.readline.strip.delete_prefix("Password length: ").to_i
  [seed, start - 1, length]
end

def quad(n)
  (-0.5 + Math.sqrt(0.25 + 2 * n))
end

def basis(iter)
  (iter * (iter + 1)) / 2
end

def char_at(seed, index)
  if index < seed.length
    seed[index]
  else
    added = index - seed.length + 1
    # this character was created in this iteration
    iteration = quad(added).ceil
    # this iteration started adding characters here
    prev_basis = basis(iteration - 1)
    # we're this many characters into it
    offset = added - prev_basis - 1

    recurse = (iteration - 1) + (iteration - offset - 1)

    if recurse >= index
      raise "nope"
    end

    char_at(seed, recurse)
  end
end

def expand(seed, index, length)
  index.upto(index + length - 1).map { char_at(seed, it) }.join("")
end

seed, start, length = read_input
puts "Part 1: #{expand(seed, start, length)}"
puts "Part 2: #{expand(seed, start + 100000000000000, length)}"
