DEBUG = false

Point = Struct.new(:x, :y, :label) do
  def +(other)
    self.class.new(x + other.x, y + other.y)
  end

  def -(other)
    self.class.new(x - other.x, y - other.y)
  end

  def opposite
    {
      LEFT => RIGHT,
      RIGHT => LEFT,
      UP => DOWN,
      DOWN => UP
    }[self]
  end

  def to_s
    inspect
  end

  def inspect
    if label.nil?
      "(#{x}, #{y})"
    else
      "(#{label})"
    end
  end
end

LEFT = Point.new(-1, 0, :left)
RIGHT = Point.new(1, 0, :right)
UP = Point.new(0, -1, :up)
DOWN = Point.new(0, 1, :down)

Cell = Struct.new(:which) do
  def empty?
    which == :"."
  end

  def blocked?
    which == :"#"
  end

  COST_BASIS =
    {
      "|": 2,
      "-": 3,
      F: 5,
      "7": 7,
      L: 11,
      J: 13
    }

  def cost_basis
    COST_BASIS.fetch(which, 0)
  end

  ADJACENCIES = {
    "|": [DOWN, UP],
    "-": [LEFT, RIGHT],
    F: [RIGHT, DOWN],
    "7": [LEFT, DOWN],
    J: [LEFT, UP],
    L: [RIGHT, UP],
    "#": []
  }

  def connect_to(dirs)
    if !empty?
      raise "Oops, tried to connect something that is already connected (hi, I am #{which})"
    end
    candidates = ADJACENCIES.each.filter do |k, v|
      dirs.all? { v.include? it }
    end&.first
    if candidates.empty?
      raise "Cannot find a candidate that connects to #{DIRS}"
    end
    candidates
  end

  def connect_to_any(blocked_dirs, must_dirs)
    if !empty?
      raise "Oops, tried to connect something that is already connected (hi, I am #{which})"
    end
    ADJACENCIES.each.filter do |k, v|
      !v.empty? &&
        blocked_dirs.none? { v.include? it } &&
        must_dirs.all? { v.include? it }
    end.map(&:first)
  end

  def extends_to?(dir, allow_blank = false)
    if empty?
      allow_blank
    else
      ADJACENCIES[which].include?(dir)
    end
  end

  def obstructed_from?(dir)
    !(empty? || ADJACENCIES[which].include?(dir))
  end
end

class Board
  attr_reader :cells, :width, :height

  def initialize(cells)
    @cells = cells
    @width = cells.keys.map(&:x).max + 1
    @height = cells.keys.map(&:y).max + 1
  end

  def clone
    self.class.new(@cells.clone)
  end

  def possibilities_for(coord)
    cell = get coord

    obstructed = [LEFT, RIGHT, UP, DOWN].filter do |dir|
      peer = get(coord + dir)
      peer.nil? || peer.obstructed_from?(dir.opposite)
    end
    connected = [LEFT, UP, RIGHT, DOWN].filter do |dir|
      peer = get(coord + dir)
      peer&.extends_to?(dir.opposite, false)
    end

    cell.connect_to_any(obstructed, connected)
  end

  def solve_part1_iter
    changes = 0
    cells.each do |coord, cell|
      next if !cell.empty?

      unobstructed = [LEFT, UP, RIGHT, DOWN].filter do |dir|
        peer = get(coord + dir)
        peer&.extends_to?(dir.opposite, true)
      end
      connected = [LEFT, UP, RIGHT, DOWN].filter do |dir|
        peer = get(coord + dir)
        peer&.extends_to?(dir.opposite, false)
      end
      obstructed = [LEFT, UP, RIGHT, DOWN].filter { !unobstructed.include?(it) }

      next_sym = if obstructed.length == 2
        cell.connect_to(unobstructed).first
      elsif connected.length == 2
        cell.connect_to(connected).first
      end

      if !next_sym.nil?
        cells[coord] = Cell.new(next_sym)
        changes += 1
      end
    end
    changes
  end

  def solve_part1
    loops = 0
    if DEBUG
      puts "Initial board state"
      dump
      puts ""
    end
    loop do
      changes = solve_part1_iter
      loops += 1
      if DEBUG
        puts "After #{loops} (which did #{changes})"
        dump
        puts ""
      end
      break if changes == 0
    end
  end

  def dump
    (0...height).each do |y|
      line = ""
      (0...width).each do |x|
        line += get(Point.new(x, y)).which.to_s
      end
      puts line
    end
    nil
  end

  def complete?
    cells.values.none? { it.empty? }
  end

  def connected?
    top_left = Point.new(0, 0)
    work = [top_left]
    seen = Set[top_left]

    live_cells = cells.values.filter { !it.blocked? }.length

    until work.empty?
      coord = work.shift
      cell = get coord
      [UP, DOWN, LEFT, RIGHT].each do |dir|
        neighbor = coord + dir
        next if seen.include? neighbor
        neighbor_cell = get(neighbor)
        next if neighbor_cell.nil?
        if neighbor_cell.extends_to?(dir.opposite, false) && cell.extends_to?(dir, false)
          work << neighbor
          seen << neighbor
        end
      end
    end

    seen.length == live_cells
  end

  def unknowns
    cells.filter { _2.empty? }.map(&:first)
  end

  def get(coord)
    @cells[coord]
  end

  def cost
    cells.sum do |coord, cell|
      cell.cost_basis * (1 + coord.y + 1000 * coord.x)
    end
  end
end

def read_input
  cells = STDIN.each_line.each_with_index.flat_map do |line, y|
    line.strip.each_char.each_with_index.map do |char, x|
      [Point.new(x, y), Cell.new(char.to_sym)]
    end
  end.to_h
  Board.new(cells)
end

def solve_part2(board)
  tasks = [board]
  until tasks.empty?
    board = tasks.pop
    if board.complete? && board.connected?
      return board
    end
    puts "there are #{board.unknowns.length} unknowns"

    board.unknowns.each do |unknown|
      board.possibilities_for(unknown).each do |cell|
        next_board = board.clone
        next_board.cells[unknown] = Cell.new(cell)
        next_board.solve_part1_iter

        tasks << next_board
      end
      puts tasks.length
    end
  end
end

board = read_input
board.solve_part1
puts "Part 1: #{board.cost}"
board = solve_part2(board)
puts "Part 2: #{board.cost}"
