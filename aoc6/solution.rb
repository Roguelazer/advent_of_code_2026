def read_input
  adjacencies = Hash.new { |h, k| h[k] = Set.new }
  STDIN.each_line.map(&:strip).filter { !it.empty? }.map do |line|
    id, _, rest = line.partition("-")
    id = id.to_i
    rest.split(",").map(&:to_i).each do |peer|
      adjacencies[peer] << id
      adjacencies[id] << peer
    end
  end
  adjacencies
end

def part1(adjacencies)
  edges = adjacencies.filter { |k, v| v.length < 4 }.map(&:first).to_set
  remaining = adjacencies.keys.to_set
  frontier = edges
  until remaining.empty?
    next_frontier = Set.new
    frontier.each do |n|
      adjacencies[n].each do |p|
        if remaining.include? p
          next_frontier << p
        end
      end
    end
    remaining -= frontier
    if remaining.length == 1
      return remaining.first
    end
    frontier = next_frontier
  end
end

Point = Struct.new(:x, :y) do
  def +(other)
    self.class.new(x + other.x, y + other.y)
  end

  def -(other)
    self.class.new(x - other.x, y - other.y)
  end

  def ==(other)
    x == other.x && y == other.y
  end

  alias_method :eql?, :==

  def to_s
    "#{x},#{y}"
  end
end

def bfs(adjacencies, init)
  dist = {init => 0}
  work = [init]

  until work.empty?
    item = work.shift
    adjacencies[item].each do |neighbor|
      if !dist.include?(neighbor)
        dist[neighbor] = dist[item] + 1
        work << neighbor
      end
    end
  end
  dist
end

def part2(adjacencies)
  size = Math.sqrt(adjacencies.length).floor
  side_length = size - 1

  corners = adjacencies.filter { |k, v| v.length == 2 }.map(&:first).sort

  top_left = corners[0]
  distance_from_top_left = bfs(adjacencies, top_left)

  top_right = corners.sort_by { distance_from_top_left[it] }.filter { it != top_left }.first
  distance_from_top_right = bfs(adjacencies, top_right)

  coords = {}

  adjacencies.keys.each do |node|
    x = (distance_from_top_left[node] - distance_from_top_right[node] + side_length) / 2
    y = distance_from_top_left[node] - x
    coords[node] = Point.new(x, y)
  end

  given = if adjacencies.size == 9
    {
      1 => Point.new(11, 20),
      2 => Point.new(10, 22),
      3 => Point.new(12, 20)
    }
  else
    {
      1 => Point.new(47, 30),
      2 => Point.new(29, 59),
      3 => Point.new(56, 35)
    }
  end

  target_node = if adjacencies.size == 9
    7
  else
    2026
  end

  transforms = [
    ->(pt) { Point.new(+1 * pt.x, +1 * pt.y) },
    ->(pt) { Point.new(-1 * pt.x, +1 * pt.y) },
    ->(pt) { Point.new(+1 * pt.x, -1 * pt.y) },
    ->(pt) { Point.new(-1 * pt.x, -1 * pt.y) },
    ->(pt) { Point.new(+1 * pt.y, +1 * pt.x) },
    ->(pt) { Point.new(-1 * pt.y, +1 * pt.x) },
    ->(pt) { Point.new(+1 * pt.y, -1 * pt.x) },
    ->(pt) { Point.new(-1 * pt.y, -1 * pt.x) }
  ]

  transforms.each_with_index.filter_map do |xf, idx|
    xformed = xf.call(coords[1])
    bias = given[1] - xformed

    matches = given.all? do |node, target|
      xf.call(coords[node]) + bias == target
    end
    if matches
      xf.call(coords[target_node]) + bias
    end
  end.first
end

adjacencies = read_input
puts "Part 1: #{part1(adjacencies)}"
puts "Part 2: #{part2(adjacencies)}"
