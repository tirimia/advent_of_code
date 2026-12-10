import "../../../inputs/2026/09/test/initial" as test_initial : Str
import "../../../inputs/2026/09/test/deduced" as test_deduced : Str
import "../../../inputs/2026/09/test2/initial" as test2_initial : Str
import "../../../inputs/2026/09/test2/deduced" as test2_deduced : Str
import "../../../inputs/2026/09/test2/repaired" as test2_repaired : Str
import "../../../inputs/2026/09/puzzle" as puzzle : Str

Dir := [Up, Right, Down, Left].{
	is_eq : _

	all : List(Dir)
	all = [Up, Right, Down, Left]

	opposite : Dir -> Dir
	opposite = |dir| match dir {
		Up => Down
		Right => Left
		Down => Up
		Left => Right
	}
}

Tile := [Obstruction, Damaged, Vertical, Horizontal, BR, BL, AR, AL].{
	is_eq : _

	traces : List(Tile)
	traces = [Vertical, Horizontal, BR, BL, AR, AL]

	from_byte : U8 -> Try(Tile, _)
	from_byte = |byte| match byte {
		'#' => Ok(Obstruction)
		'.' => Ok(Damaged)
		'|' => Ok(Vertical)
		'-' => Ok(Horizontal)
		'F' => Ok(BR)
		'7' => Ok(BL)
		'L' => Ok(AR)
		'J' => Ok(AL)
		other => Err(UnknownSymbol(other))
	}

	ports : Tile -> Try((Dir, Dir), [NotATrace])
	ports = |tile| match tile {
		Vertical => Ok((Up, Down))
		Horizontal => Ok((Left, Right))
		BR => Ok((Down, Right))
		BL => Ok((Down, Left))
		AR => Ok((Up, Right))
		AL => Ok((Up, Left))
		Obstruction | Damaged => Err(NotATrace)
	}

	connects : Tile, Dir -> Bool
	connects = |tile, dir| match tile.ports() {
		Ok((d1, d2)) => dir == d1 or dir == d2
		Err(NotATrace) => False
	}

	base_print_time : Tile -> U64
	base_print_time = |tile| match tile {
		Obstruction | Damaged => 0
		Vertical => 2
		Horizontal => 3
		BR => 5
		BL => 7
		AR => 11
		AL => 13
	}

	adjusted_print_time : Tile, U64, U64 -> U64
	adjusted_print_time = |tile, x, y| tile.base_print_time() * (1 + y + 1000 * x)
}

Grid :: { width : U64, height : U64, tiles : List(Tile) }.{
	is_eq : _

	from_str : Str -> Try(Grid, _)
	from_str = |input| {
		rows = input.split_on("\n").map_try(|line| line.to_utf8().map_try(Tile.from_byte))?
		Ok({ width: (rows.get(0) ?? []).len(), height: rows.len(), tiles: rows.join() })
	}

	step : Grid, U64, Dir -> Try(U64, [OutOfBounds])
	step = |grid, idx, dir| match dir {
		Up => if idx >= grid.width {
			Ok(idx - grid.width)
		} else {
			Err(OutOfBounds)
		}
		Down => if idx + grid.width < grid.tiles.len() {
			Ok(idx + grid.width)
		} else {
			Err(OutOfBounds)
		}
		Left => if idx % grid.width > 0 {
			Ok(idx - 1)
		} else {
			Err(OutOfBounds)
		}
		Right => if (idx % grid.width) + 1 < grid.width {
			Ok(idx + 1)
		} else {
			Err(OutOfBounds)
		}
	}

	port_neighbors : Grid, U64, Tile -> Try((U64, U64), [Contradiction])
	port_neighbors = |grid, idx, shape| {
		(d1, d2) = shape.ports().map_err(|_| Contradiction)?
		p1 = grid.step(idx, d1).map_err(|_| Contradiction)?
		p2 = grid.step(idx, d2).map_err(|_| Contradiction)?
		Ok((p1, p2))
	}

	tile_with : Grid, Dict(U64, Tile), U64 -> Tile
	tile_with = |grid, placed, idx| placed.get(idx) ?? (grid.tiles.get(idx) ?? Obstruction)

	fits_locally : Grid, Dict(U64, Tile), U64, Tile -> Bool
	fits_locally = |grid, placed, idx, shape| {
		Dir.all.all(
			|dir| {
				neighbor = match grid.step(idx, dir) {
					Ok(n_idx) => grid.tile_with(placed, n_idx)
					Err(OutOfBounds) => Obstruction
				}
				neighbor == Damaged or shape.connects(dir) == neighbor.connects(dir.opposite())
			},
		)
	}

	deduce : Grid -> Grid
	deduce = |grid| {
		next_tiles = grid.tiles.map_with_index(
			|tile, idx| if tile != Damaged {
				tile
			} else {
				match Tile.traces.keep_if(|shape| grid.fits_locally(Dict.empty(), idx, shape)) {
					[deduced] => deduced
					_ => Damaged
				}
			},
		)
		if next_tiles != grid.tiles {
			Grid.deduce({ ..grid, tiles: next_tiles })
		} else {
			grid
		}
	}

	repair : Grid -> Try(Grid, [Unsolvable])
	repair = |grid| if grid.width == 0 or grid.height == 0 {
		Ok(grid)
	} else {
		solved = Solver.from_grid(grid.deduce())?.solve()?
		Ok(solved.to_grid())
	}

	print_duration : Grid -> U64
	print_duration = |grid| if grid.width == 0 {
		0
	} else {
		grid.tiles
			.map_with_index(|tile, idx| tile.adjusted_print_time(idx % grid.width, idx // grid.width))
			.sum()
	}
}

Solver :: {
	grid : Grid,
	total_traces : U64,
	damaged : List(U64),
	placed : Dict(U64, Tile),
	ends : Dict(U64, (U64, U64)),
}.{
	from_grid : Grid -> Try(Solver, [Unsolvable])
	from_grid = |grid| {
		total_traces = grid.tiles.keep_if(|t| t != Obstruction).len()
		damaged = grid.tiles.fold_with_index(
			[],
			|acc, tile, idx| if tile == Damaged {
				acc.append(idx)
			} else {
				acc
			},
		)
		ends = grid.tiles.fold_with_index(
			Ok(Dict.empty()),
			|acc, tile, idx| {
				cur = acc?
				if tile == Obstruction or tile == Damaged {
					Ok(cur)
				} else {
					(p1, p2) = grid.port_neighbors(idx, tile).map_err(|_| Unsolvable)?
					(next, _) = connect_ends(cur, total_traces, idx, p1, p2).map_err(|_| Unsolvable)?
					Ok(next)
				}
			},
		)?
		state : Solver
		state = { grid, total_traces, damaged, placed: Dict.empty(), ends }
		state.propagate(damaged).map_err(|_| Unsolvable)
	}

	to_grid : Solver -> Grid
	to_grid = |s| {
		tiles = s.placed.to_list().fold(s.grid.tiles, |acc, (idx, tile)| acc.set(idx, tile) ?? acc)
		{ ..s.grid, tiles }
	}

	tile_at : Solver, U64 -> Tile
	tile_at = |s, idx| s.grid.tile_with(s.placed, idx)

	candidates_at : Solver, U64 -> List(Tile)
	candidates_at = |s, idx| {
		Tile.traces.keep_if(
			|shape| s.grid.fits_locally(s.placed, idx, shape)
				and match s.grid.port_neighbors(idx, shape) {
					Ok((p1, p2)) => match (s.ends.get(p1), s.ends.get(p2)) {
						(Ok((e1, l1)), Ok(_)) => !(e1 == p2 and l1 + 1 < s.total_traces)
						_ => True
					}
					Err(Contradiction) => False
				},
		)
	}

	place : Solver, U64, Tile -> Try((Solver, List(U64)), [Contradiction])
	place = |s, idx, shape| {
		if !s.grid.fits_locally(s.placed, idx, shape) {
			return Err(Contradiction)
		}
		(p1, p2) = s.grid.port_neighbors(idx, shape)?
		(next_ends, touched) = connect_ends(s.ends, s.total_traces, idx, p1, p2)?
		Ok(({ ..s, placed: s.placed.insert(idx, shape), ends: next_ends }, touched))
	}

	damaged_neighbors : Solver, List(U64) -> List(U64)
	damaged_neighbors = |s, cells| {
		cells.join_map(|cell| Dir.all.keep_oks(|dir| s.grid.step(cell, dir)))
			.keep_if(|n_idx| s.tile_at(n_idx) == Damaged)
	}

	propagate : Solver, List(U64) -> Try(Solver, [Contradiction])
	propagate = |s, frontier| if frontier.is_empty() {
		Ok(s)
	} else {
		(next_s, next_frontier) = frontier.fold_try(
			(s, []),
			|(cur, next_q), idx| if cur.tile_at(idx) != Damaged {
				Ok((cur, next_q))
			} else {
				match cur.candidates_at(idx) {
					[] => Err(Contradiction)
					[only] => {
						(cur2, touched) = cur.place(idx, only)?
						Ok((cur2, next_q.concat(cur2.damaged_neighbors(touched))))
					}
					_ => Ok((cur, next_q))
				}
			},
		)?
		next_s.propagate(next_frontier)
	}

	try_place : Solver, U64, Tile -> Try(Solver, [Contradiction])
	try_place = |s, idx, shape| {
		(s1, touched) = s.place(idx, shape)?
		s1.propagate(s1.damaged_neighbors(touched))
	}

	shave : Solver -> Try(Solver, [Unsolvable])
	shave = |start| {
		(next_s, progressed) = start.damaged.fold_try(
			(start, False),
			|(s, changed), idx| if s.tile_at(idx) != Damaged {
				Ok((s, changed))
			} else {
				match s.candidates_at(idx) {
					[] => Err(Unsolvable)
					[only] => Ok((s.try_place(idx, only).map_err(|_| Unsolvable)?, True))
					[c1, c2] => match (s.try_place(idx, c1), s.try_place(idx, c2)) {
						(Err(Contradiction), Err(Contradiction)) => Err(Unsolvable)
						(Ok(s2), Err(Contradiction)) | (Err(Contradiction), Ok(s2)) => Ok((s2, True))
						(Ok(_), Ok(_)) => Ok((s, changed))
					}
					_ => Ok((s, changed))
				}
			},
		)?
		if progressed {
			next_s.shave()
		} else {
			Ok(next_s)
		}
	}

	solve : Solver -> Try(Solver, [Unsolvable])
	solve = |start| {
		s = start.shave()?
		remaining = s.damaged
			.keep_if(|idx| s.tile_at(idx) == Damaged)
			.map(|idx| (idx, s.candidates_at(idx)))
			.sort_by(|(_, cs)| cs.len())
		match remaining {
			[] => Ok(s)
			[(idx, cands), ..] => cands.fold_until(
				Err(Unsolvable),
				|_, cand| match s.try_place(idx, cand) {
					Ok(next) => match next.solve() {
						Ok(solved) => Break(Ok(solved))
						Err(Unsolvable) => Continue(Err(Unsolvable))
					}
					Err(Contradiction) => Continue(Err(Unsolvable))
				},
			)
		}
	}
}

connect_ends : Dict(U64, (U64, U64)), U64, U64, U64, U64 -> Try((Dict(U64, (U64, U64)), List(U64)), [Contradiction])
connect_ends = |ends, total_traces, idx, p1, p2| {
	link = |d, a, b, len| d.insert(a, (b, len)).insert(b, (a, len))
	match (ends.get(p1), ends.get(p2)) {
		(Err(_), Err(_)) => Ok((ends.insert(idx, (idx, 1)), [idx]))
		(Ok((end, len)), Err(_)) => Ok((link(ends.remove(p1), idx, end, len + 1), [idx, end]))
		(Err(_), Ok((end, len))) => Ok((link(ends.remove(p2), idx, end, len + 1), [idx, end]))
		(Ok((e1, l1)), Ok((e2, l2))) => if e1 == p2 {
			if l1 + 1 < total_traces {
				Err(Contradiction)
			} else {
				Ok((ends.remove(p1).remove(p2), [idx]))
			}
		} else {
			Ok((link(ends.remove(p1).remove(p2), e1, e2, l1 + l2 + 1), [idx, e1, e2]))
		}
	}
}

main! = |_| {
	one_initial = Grid.from_str(test_initial)?
	one_deduced = Grid.from_str(test_deduced)?
	two_initial = Grid.from_str(test2_initial)?
	two_deduced = Grid.from_str(test2_deduced)?
	two_repaired = Grid.from_str(test2_repaired)?
	puzzle_grid = Grid.from_str(puzzle)?
	expect one_initial.deduce() == one_deduced
	expect two_initial.deduce() == two_deduced
	expect two_deduced.print_duration() == 1853455
	expect puzzle_grid.deduce().print_duration() == 8117765593
	expect two_repaired.print_duration() == 2663193
	expect two_initial.repair() == Ok(two_repaired)
	expect two_initial.deduce().repair().map_ok(Grid.print_duration) == Ok(2663193)
	expect puzzle_grid.repair().map_ok(Grid.print_duration) == Ok(8827908951)
	Ok({})
}
