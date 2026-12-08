use std.string.push_str
use std.assert

Inst :: enum {
  At(Pos)
  OffsetFrom(str, Pos)
  Between(str, str)
}

main :: fn {
  m: Map[str, Inst] = Map.new()
  for line in std.file.read_to_string("input/day7.txt").trim().lines().iter() {
    words := line.split(" ")
    point := words.next().or_panic()
    _is := words.next().or_panic()
    c := words.next().or_panic()
    inst := match c {
      "at": .At(Pos.parse(words.next().or_panic())),
      "between": {
        first := words.next().or_panic()
        assert(words.next().or_panic() == "and", "")
        second := words.next().or_panic()
        (.Between(first, second))
      },
      offset: {
        offset := Pos.parse(offset)
        assert(words.next().or_panic() == "from", "")
        from := words.next().or_panic()
        (.OffsetFrom(from, offset))
      },
    }
    m.insert(point, inst)
  }
  print("Part 1: ")
  println(get(m, "SHOVEL"))
}

get :: fn(m Map[str, Inst], point str) -> Pos {
  match m.get(&point).or_panic()^ {
    .At(pos): pos,
    .OffsetFrom(p, pos): get(m, p).add(pos),
    .Between(a, b): {
      a := get(m, a)
      b := get(m, b)
      ab := b.sub(a)
      ab.x /= 2
      ab.y /= 2
      a.add(ab)
    },
  }
}

Pos :: struct {
  x i64
  y i64

  add :: fn(a Pos, b Pos) -> Pos: Pos(x: a.x + b.x, y: a.y + b.y)
  sub :: fn(a Pos, b Pos) -> Pos: Pos(x: a.x - b.x, y: a.y - b.y)

  transform :: fn(this Pos, flip bool) -> Pos {
    if flip: std.swap(&this.x, &this.y)
    ret this
  }

  parse :: fn(s str) -> Pos {
    n := s.split(",")
    ret Pos(x: n.next().or_panic().parse(), y: n.next().or_panic().parse())
  }

  impl Eq {
    eq :: fn(a Pos, b Pos) -> bool: a.x == b.x and a.y == b.y
  }

  impl ToString {
    to_string :: fn(this *Pos) -> str: {
      s := List.new()
      push_str(&s, "[")

      x := ToString.to_string(&this.x)
      push_str(&s, x)
      std.c.free(x.ptr)

      push_str(&s, ", ")

      y := ToString.to_string(&this.y)
      push_str(&s, y)
      std.c.free(y.ptr)

      push_str(&s, "]")

      ret str(ptr: s.buf, len: s.len)
    }
  }
}
