import "../../../inputs/2026/09/test/initial" as test_initial : Str
import "../../../inputs/2026/09/test/deduced" as test_deduced : Str
import "../../../inputs/2026/09/test2/initial" as test2_initial : Str
import "../../../inputs/2026/09/test2/deduced" as test2_deduced : Str
import "../../../inputs/2026/09/puzzle" as puzzle : Str

Grid := List(List(Tile)).{
	is_eq : _

	from_str : Str -> Try(Grid, _)
	from_str = |input| Ok(
		Grid.(
			input.split_on("\n").map_try(
				|line| line.to_utf8().map_try(|b| Tile.from_byte(b)),
			)?,
		),
	)

	deduce : Grid -> Grid
	deduce = |Grid.(grid)| {
		tile_at : List(List(Tile)), U64, U64 -> Tile
		tile_at = |g, x, y| {
			match g.get(y) {
				Ok(row) => row.get(x) ?? Obstruction
				Err(_) => Obstruction
			}
		}

		shapes = [Vertical, Horizontal, BR, BL, AR, AL]
		next = grid.map_with_index(
			|row, y| row.map_with_index(
				|tile, x| {
					if tile != Damaged {
						tile
					} else {
						neighbors = [
							(
								0,
								-1,
								if y == 0 {
									Obstruction
								} else {
									tile_at(grid, x, y - 1)
								},
							),
							(1, 0, tile_at(grid, x + 1, y)),
							(0, 1, tile_at(grid, x, y + 1)),
							(
								-1,
								0,
								if x == 0 {
									Obstruction
								} else {
									tile_at(grid, x - 1, y)
								},
							),
						]
						matches = shapes.keep_if(
							|shape| neighbors.all(
								|(dx, dy, neighbor)| neighbor == Damaged or shape.connects(dx, dy) == neighbor.connects(-dx, -dy),
							),
						)
						match matches {
							[deduced] => deduced
							_ => Damaged
						}
					}
				},
			),
		)

		if next != grid {
			Grid.(next).deduce()
		} else {
			Grid.(grid)
		}
	}

	print_duration : Grid -> U64
	print_duration = |Grid.(g)| {
		g.map_with_index(
			|row, col_idx| row.map_with_index(
				|tile, row_idx| tile.adjusted_print_time(row_idx, col_idx),
			).sum(),
		).sum()
	}
}

Tile := [Obstruction, Damaged, Vertical, Horizontal, BR, BL, AR, AL].{
	is_eq : _

	from_byte : U8 -> Try(Tile, _)
	from_byte = |input| {
		match input {
			35 => Obstruction
			46 => Damaged
			124 => Vertical
			45 => Horizontal
			70 => BR
			55 => BL
			76 => AR
			74 => AL
			other => Err(UnknownSymbol(other))?
		}
			|> Ok
	}

	connects : Tile, I64, I64 -> Bool
	connects = |self, dx, dy| {
		match (self, dx, dy) {
			(Vertical, 0, 1) | (Vertical, 0, -1) => True
			(Horizontal, 1, 0) | (Horizontal, -1, 0) => True
			(BR, 0, 1) | (BR, 1, 0) => True
			(BL, 0, 1) | (BL, -1, 0) => True
			(AR, 0, -1) | (AR, 1, 0) => True
			(AL, 0, -1) | (AL, -1, 0) => True
			_ => False
		}
	}

	base_print_time : Tile -> U64
	base_print_time = |tile| {
		match tile {
			Obstruction => 0
			Damaged => 0
			Vertical => 2
			Horizontal => 3
			BR => 5
			BL => 7
			AR => 11
			AL => 13
		}
	}

	adjusted_print_time : Tile, U64, U64 -> U64
	adjusted_print_time = |tile, x, y| tile.base_print_time() * (1 + y + 1000 * x)
}

main! = |_| {
	one_initial = Grid.from_str(test_initial)?
	one_deduced = Grid.from_str(test_deduced)?
	two_initial = Grid.from_str(test2_initial)?
	two_deduced = Grid.from_str(test2_deduced)?
	puzzle_grid = Grid.from_str(puzzle)?
	expect one_initial.deduce() == one_deduced
	expect two_initial.deduce() == two_deduced
	expect two_deduced.print_duration() == 1853455
	expect puzzle_grid.deduce().print_duration() == 8117765593
	Ok({})
}
