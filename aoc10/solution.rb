require "fibonacci_heap"

Point = Struct.new(:x, :y) do
  def +(other)
    self.class.new(x + other.x, y + other.y)
  end

  def -(other)
    self.class.new(x - other.x, y - other.y)
  end
end

UP = Point.new(0, -1)
LEFT = Point.new(-1, 0)
DOWN = Point.new(0, 1)
RIGHT = Point.new(1, 0)

Map = Struct.new(:cells, :width, :height) do
  attr_reader :nodes, :points, :distances, :starts, :goals

  def build_graph!
    @goals = Set.new
    @starts = Set.new
    @nodes = {}
    @points = {}
    @distances = Hash.new { |h, k| h[k] = {} }

    node_id = 0

    cells.each_with_index do |row, y|
      row.chars.each_with_index do |cell, x|
        point = Point.new(x, y)
        if cell == "#"
          next
        elsif cell == "@"
          @starts << node_id
        elsif cell == "S"
          @goals << node_id
        end

        @nodes[node_id] = point
        @points[point] = node_id

        node_id += 1
      end
    end

    @nodes.each do |node_id, point|
      [UP, DOWN, LEFT, RIGHT].each do |dir|
        adjacent = point + dir
        if !@points.include?(adjacent)
          next
        end
        other_node_id = @points[adjacent]
        @distances[node_id][other_node_id] = 1
        @distances[other_node_id][node_id] = 1
      end
    end
  end

  def get(point)
    if point.y < 0 || point.y >= height
      "#"
    elsif point.x < 0 || point.x >= width
      "#"
    else
      cells[point.y][point.x]
    end
  end

  def distances_to_shelter
    distances = []
    cells.each_with_index do |row, y|
      row.chars.each_with_index do |cell, x|
        distances << x.times.map { Float::INFINITY }
      end
    end
    @goals.each do |goal|
      goal_c = @nodes[goal]
      distances[goal_c.y][goal_c.x] = 0
      seen = Set[goal]
      q = [[goal, 0]]
      until q.empty?
        node, steps = q.shift
        coord = @nodes[node]
        distances[coord.y][coord.x] = steps
        @distances[node].each do |dest, weight|
          unless seen.include? dest
            seen << dest
            q << [dest, steps + 1]
          end
        end
      end
    end
    distances
  end
end

def read_input
  STDIN.read.split("\n\n").map do |map|
    cells = map.split("\n").map(&:strip).filter { !it.empty? }
    map = Map.new(cells, cells[0].length + 1, cells.length + 1)
    map.build_graph!
    map
  end
end

def part1(maps)
  maps.inject(1) do |p, map|
    distances = map.distances_to_shelter
    d = map.starts.sum do |robot|
      coord = map.nodes[robot]
      score = distances[coord.y][coord.x]
      score
    end
    p * d
  end
end

def part2_one(map)
  distances = map.distances_to_shelter
  initial_state = map.starts.map { map.nodes[it] }

  heuristic = ->(state) { state.map { distances[it.y][it.x] }.max }

  g_score = Hash.new { |h, k| h[k] = Float::INFINITY }
  g_score[initial_state] = 0

  f_score = Hash.new { |h, k| h[k] = Float::INFINITY }
  f_score[initial_state] = heuristic.call(initial_state)

  open_heap = FibonacciHeap::Heap.new
  initial_node = FibonacciHeap::Node.new(f_score[initial_state], initial_state)
  open_set = {initial_state => initial_node}
  open_heap.insert(initial_node)

  until open_set.empty?
    current_node = open_heap.pop
    current = current_node.value
    if heuristic.call(current) == 0
      return g_score[current]
    end
    open_set.delete(current)

    [UP, DOWN, LEFT, RIGHT].each do |dir|
      neighbor = current.map do |p|
        np = p + dir
        if map.get(np) != "#"
          np
        else
          p
        end
      end
      tentative_g_score = g_score[current] + 1
      if tentative_g_score < g_score[neighbor]
        g_score[neighbor] = tentative_g_score
        f_score[neighbor] = tentative_g_score + heuristic.call(neighbor)
        if open_set.include?(neighbor)
          node = open_set[neighbor]
          open_heap.decrease_key(node, f_score[neighbor])
        else
          node = FibonacciHeap::Node.new(f_score[neighbor], neighbor)
          open_heap.insert(node)
          open_set[neighbor] = node
        end
      end
    end
  end
  raise "A* failed to converge"
end

def part2(maps)
  maps.inject(1) do |p, map|
    part2_one(map) * p
  end
end

maps = read_input
puts "Part 1: #{part1(maps)}"
puts "Part 2: #{part2(maps)}"
