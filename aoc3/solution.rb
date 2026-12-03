Point = Struct.new(:x, :y)

def read_map
  Enumerator.new do |enum|
    STDIN.each_line.map(&:strip).each_with_index.each do |line, y|
      next if line.empty?

      line.chars.each_with_index.each do |char, x|
        if char == "#"
          enum << Point.new(x, y)
        end
      end
    end
  end.to_set
end

def part1(points)
  by_x = points.group_by { |p| p.x }

  points.sum do |point|
    x_candidates = by_x[point.x].filter { |p| p.y > point.y }

    x_candidates.count do |x|
      delta = x.y - point.y
      y = Point.new(point.x + delta, point.y)
      z = Point.new(point.x + delta, x.y)
      points.include?(y) && points.include?(z)
    end
  end
end

def part2(points)
  points.sum do |point|
    # there needs to be at least one corner that dominates the starting point
    candidates = points.filter { |p| p.x >= point.x && p.y > point.y }
    candidates.count do |x|
      dx = x.x - point.x
      dy = x.y - point.y

      y = Point.new(point.x - dy, point.y + dx)
      z = Point.new(x.x - dy, x.y + dx)
      points.include?(y) && points.include?(z)
    end
  end
end

points = read_map
puts "Part 1: #{part1(points)}"
puts "Part 2: #{part2(points)}"
