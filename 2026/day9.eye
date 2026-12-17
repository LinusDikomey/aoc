
Tile :: enum {
  Damaged
  Obstruction
  TB
  LR
  BL
  BR
  TL
  TR

  cost :: fn(this Tile) -> u64: match this {
    .Damaged: 0,
    .Obstruction: 0,
    .TB: 2,
    .LR: 3,
    .BR: 5,
    .BL: 7,
    .TL: 13,
    .TR: 11,
  }

  connects_right :: fn(this Tile) -> bool: match this {
    .LR: true,
    .BR: true,
    .TR: true,
    _: false,
  }

  blocks_right :: fn(this Tile) -> bool {
    if .Damaged := this: ret false
    ret !this.connects_right()
  }

  connects_left :: fn(this Tile) -> bool: match this {
    .LR: true,
    .BL: true,
    .TL: true,
    _: false,
  }

  blocks_left :: fn(this Tile) -> bool {
    if .Damaged := this: ret false
    ret !this.connects_left()
  }

  connects_top :: fn(this Tile) -> bool: match this {
    .TB: true,
    .TL: true,
    .TR: true,
    _: false,
  }

  blocks_top :: fn(this Tile) -> bool {
    if .Damaged := this: ret false
    ret !this.connects_top()
  }

  connects_bottom :: fn(this Tile) -> bool: match this {
    .TB: true,
    .BL: true,
    .BR: true,
    _: false,
  }

  blocks_bottom :: fn(this Tile) -> bool {
    if .Damaged := this: ret false
    ret !this.connects_bottom()
  }

  impl ToString {
    to_string :: fn(t *Tile) -> str: (match t^ {
      .Damaged: ".",
      .Obstruction: "#",
      .TB: "│",
      .LR: "─",
      .BL: "┓",
      .BR: "┏",
      .TL: "┛",
      .TR: "┗",
    }).clone()
  }
}

main :: fn {
  input := collect(
    map(
      std.file.read_to_string("input/day9.txt").trim().lines().iter()
      fn(line str): collect(
        map(
          line
          fn(c str) -> Tile: match c {
            ".": .Damaged,
            "#": .Obstruction,
            "-": .LR,
            "|": .TB,
            "F": .BR,
            "7": .BL,
            "L": .TR,
            "J": .TL,
            _: panic("Invalid tile character"),
          }
        )
      )
    )
  )
  show(input)
  part1(&input)
  show(input)
  print("Part 1: ")
  println(cost(input))
}

cost :: fn(grid List[List[Tile]]) -> u64 {
  cost := 0
  for y in range(0, grid.len) {
    for x in range(0, grid.get(0).len) {
      cost += grid.get(y).get(x).cost() * (1000 * x + y + 1)
    }
  }
  ret cost
}

show :: fn(grid List[List[Tile]]) {
  for row in grid.iter() {
    for tile in row.iter() {
      print(tile)
    }
    println("")
  }
  println("")
}

update_tile :: fn(grid *List[List[Tile]], x u64, y u64) -> bool {
  c := grid.get_ptr(y).get_ptr(x)
  do := false
  if .Damaged := c^: do = true
  if !do: ret false
  # borders
  h := if x == 0 {
    .Left
  } else if x + 1 == grid.get(0).len {
    .Right
  } else {
    .Middle
  }
  v := if y == 0 {
    .Top
  } else if y + 1 == grid.len {
    .Bottom
  } else {
    .Middle
  }

  l := if .Left := h {
    .Obstruction
  } else {
    grid.get(y).get(x - 1)
  }
  r := if .Right := h {
    .Obstruction
  } else {
    grid.get(y).get(x + 1)
  }
  t := if .Top := v {
    .Obstruction
  } else {
    grid.get(y - 1).get(x)
  }
  b := if .Bottom := v {
    .Obstruction
  } else {
    grid.get(y + 1).get(x)
  }
  c^ = if t.connects_bottom() and b.connects_top() {
    .TB
  } else if r.connects_left() and b.connects_top() {
    .BR
  } else if r.connects_left() and t.connects_bottom() {
    .TR
  } else if l.connects_right() and b.connects_top() {
    .BL
  } else if l.connects_right() and t.connects_bottom() {
    .TL
  } else if l.connects_right() and r.connects_left() {
    .LR
  } else if t.blocks_bottom() and b.blocks_top() {
    .LR
  } else if r.blocks_left() and b.blocks_top() {
    .TL
  } else if r.blocks_left() and t.blocks_bottom() {
    .BL
  } else if l.blocks_right() and b.blocks_top() {
    .TR
  } else if l.blocks_right() and t.blocks_bottom() {
    .BR
  } else if l.blocks_right() and r.blocks_left() {
    .TB
  } else ret false
  true
}

part1 :: fn(grid *List[List[Tile]]) {
  # fill in the corners first
  i := 0
  while true {
    print("Iteration ")
    println(i)
    i += 1
    changed := false
    y := 0
    while y < grid.len {
      x := 0
      while x < grid.get(0).len {
        before := grid.get(y).get(x)
        tile_changed := update_tile(grid, x, y)
        changed = tile_changed or changed
        x += 1
      }
      y += 1
    }
    if !changed: ret
  }
}
