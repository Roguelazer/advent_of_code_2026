def compatible?(lhs, rhs)
  if rhs.length < lhs.length
    missing = lhs.length - rhs.length
    rhs += (["?"] * missing)
  end
  lhs.zip(rhs).all? { _1 == _2 || _1 == "?" || _2 == "?" }
end

def part1(barcode)
  (1..(barcode.length)).find do |cut_index|
    parts = barcode.each_slice(cut_index).to_a
    if parts.length == 1
      true
    else
      matches = true
      until parts.empty?
        first_part = parts.shift
        if parts.any? { !compatible?(first_part, it) }
          matches = false
          break
        end
      end
      matches
    end
  end
end

codes = STDIN.each_line.map(&:strip).filter { |l| !l.empty? }.map { it.chars.to_a }
puts "Part 1: #{codes.sum { |c| part1(c) }}"
puts "Part 2: #{part1(codes.flatten)}"
