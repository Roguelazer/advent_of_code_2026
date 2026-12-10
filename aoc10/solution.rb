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
      cells[y][x]
    end
  end

  def floyd_warshall
    num_nodes = @nodes.length
    dist = []
    num_nodes.times do
      row = num_nodes.times.map { Float::INFINITY }
      dist << row
    end
    @distances.each do |source, dests|
      dests.each do |dest, weight|
        dist[source][dest] = weight
      end
    end
    @nodes.keys.each do |node_id|
      dist[node_id][node_id] = 0
    end
    (0...num_nodes).each do |k|
      (0...num_nodes).each do |i|
        (0...num_nodes).each do |j|
          proposed = dist[i][k] + dist[k][j]
          if proposed == 0 && (i != k || k != j)
            raise "wat k=#{k}, i=#{i}, j=#{j}, i->k = #{dist[i][k]}, k->j = #{dist[k][j]}"
          end
          if proposed < dist[i][j]
            dist[i][j] = proposed
          end
        end
      end
    end
    dist
  end

  def bellman_ford(source)
    num_nodes = @nodes.length
    dist = {}
    @nodes.keys.each do |node|
      dist[node] = Float::INFINITY
    end
    dist[source] = 0
    (num_nodes - 1).times do
      @distances.each do |source, dests|
        dests.each do |dest, weight|
          if dist[source] + weight < dist[dest]
            dist[dest] = dist[source] + weight
          end
        end
      end
    end
    dist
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
    d = map.starts.sum do |source|
      dist = map.bellman_ford(source)
      m = map.goals.map do |goal|
        dist[goal]
      end.min
      m
    end
    p * d
  end
end

maps = read_input
puts "Part 1: #{part1(maps)}"
