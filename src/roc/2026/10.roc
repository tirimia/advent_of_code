import "../../../inputs/2026/10/test" as test_input : Str
import "../../../inputs/2026/10/puzzle" as puzzle_input : Str

Tile := [Robot, Path, Crystal, Shelter].{
	is_eq : _

	from_byte : U8 -> Try(Tile, _)
	from_byte = |b| match b {
		'@' => Robot
		'.' => Path
		'#' => Crystal
		'S' => Shelter
		other => Err(InvalidTile(other))?
	}
		|> Ok
}

Region := List(List(Tile)).{
	from_str : Str -> Try(Region, _)
	from_str = |input| Region.(
		input.split_on("\n").map_try(
			|row| {
				row.to_utf8().map_try(Tile.from_byte)
			},
		)?,
	)
		|> Ok

	p1 : Region -> Try(U64, _)
	p1 = |Region.(region)| {
		region.get(1)?.fold_with_index(
			[],
			|acc, tile, col| {
				if tile == Robot {
					acc.append(col)
				} else {
					acc
				}
			},
		).map_try(
			|col| {
				dijkstra({ haystack: region, start: { x: col, y: 1 }, seek: Shelter, path_traversable: |t| t == Path })
			},
		)?.sum()
			|> Ok
	}
}

Regions := List(Region).{
	from_str : Str -> Try(Regions, _)
	from_str = |input| Regions.(input.split_on("\n\n").map_try(Region.from_str)?) |> Ok

	p1 : Regions -> Try(U64, _)
	p1 = |Regions.(regions)| {
		regions.map_try(|r| Region.p1(r))?.fold(1, U64.times) |> Ok
	}
}

dijkstra : { start : { x : U64, y : U64 }, seek : a, path_traversable : (a -> Bool), haystack : List(List(a)) } -> Try(U64, _) where [a.is_eq : a, a -> Bool]
dijkstra = |{ start: { x, y }, seek, path_traversable, haystack }| {
	cell_at = |cx, cy| {
		row = haystack.get(cy)?
		row.get(cx)
	}

	start_tile = cell_at(x, y)?
	if start_tile == seek {
		return Ok(0)
	}

	var $visited = Set.single((x, y))
	var $frontier = [(x, y)]
	var $steps = 0

	while !$frontier.is_empty() {
		var $next = []
		for (cx, cy) in $frontier {
			var $neighbors = [(cx + 1, cy), (cx, cy + 1)]
			if cx > 0 {
				$neighbors = $neighbors.append((cx - 1, cy))
			}
			if cy > 0 {
				$neighbors = $neighbors.append((cx, cy - 1))
			}

			for (nx, ny) in $neighbors {
				if !$visited.contains((nx, ny)) {
					match cell_at(nx, ny) {
						Ok(tile) => {
							if tile == seek {
								return Ok($steps + 1)
							}
							if path_traversable(tile) {
								$visited = $visited.insert((nx, ny))
								$next = $next.append((nx, ny))
							}
						}
						Err(_) => {}
					}
				}
			}
		}
		$frontier = $next
		$steps = $steps + 1
	}

	Err(NotFound)
}

expect {
	check_region = |rows, cases| {
		Region.(region) = Region.from_str(rows |> Str.join_with("\n")) ?? crash "block should have parsed cleanly"
		cases.all(
			|(x, y, expected)| dijkstra({
				start: { x, y },
				seek: Shelter,
				path_traversable: |t| t == Path,
				haystack: region,
			}) == expected,
		)
	}

	region_1 = [
		"###################",
		"#@#...#@....#@....#",
		"#.#.#.#.###.#.#####",
		"#...#.#.#.#.#.#...#",
		"#.#####.#.#.#.#.#.#",
		"#....S#...#S#...#S#",
		"###################",
	]

	down_then_up = [
		"#####",
		"#..S#",
		"###.#",
		"#@#.#",
		"#...#",
		"#####",
	]

	down_left_up = [
		"S#@",
		"...",
	]

	check_region(
		region_1,
		[
			(1, 1, Ok(8)),
			(7, 1, Ok(8)),
			(13, 1, Ok(12)),
			(5, 5, Ok(0)),
			(0, 0, Err(NotFound)),
			(99, 99, Err(OutOfBounds)),
		],
	)
		and check_region(down_then_up, [(1, 3, Ok(6))])
		and check_region(down_left_up, [(2, 0, Ok(4))])
}

main! = |_| {
	test_regions = Regions.from_str(test_input)?
	puzzle_regions = Regions.from_str(puzzle_input)?
	expect test_regions.p1() == Ok(48384)
	expect puzzle_regions.p1() == Ok(41523609600)
	Ok({})
}
