import "../../../inputs/2026/06/test" as test_input : Str
import "../../../inputs/2026/06/puzzle" as puzzle_input : Str

main! = |_| {
	test_links = to_nodes(test_input)?
	puzzle_links = to_nodes(puzzle_input)?
	expect p1(test_links) == Ok("6")
	expect p1(puzzle_links) == Ok("943")
	test_grid = to_grid(test_links)?
	puzzle_grid = to_grid(puzzle_links)?
	expect coordinate_triangulator((11, 20), (10, 22), (12, 20), test_grid)("7") == (12, 22)
	expect coordinate_triangulator((47, 30), (29, 59), (56, 35), puzzle_grid)("2026") == (43, 58)
	Ok({})
}

NodeToLinks : Dict(Str, List(Str))

to_nodes : Str -> Try(NodeToLinks, _)
to_nodes = |input| {
	input.split_on("\n").fold_try(
		Dict.empty(),
		|nodes, line| {
			{ before: node, after: conns } = line.split_first("-")?
			connections = conns.split_on(",")
			with_current_connections = nodes.update(
				node,
				|val| {
					match val {
						Ok(connected) => Ok([connected, connections].join())
						Err(_) => Ok(connections)
					}
				},
			)
			Ok(
				connections.fold(
					with_current_connections,
					|acc, conn| {
						acc.update(
							conn,
							|val| {
								match val {
									Ok(connected) => Ok(connected.append(node))
									Err(_) => Ok([node])
								}
							},
						)
					},
				),
			)
		},
	)
}

p1 : NodeToLinks -> Try(Str, _)
p1 = |nodes| {
	nodes_with_four_connections = nodes.to_list().keep_if(|(_, conns)| conns.len() == 4)
	match nodes_with_four_connections {
		[] => Err("Ran out of nodes with four connections")
		[single] => Ok(single.0)
		_ => {
			corners = nodes.to_list().keep_if(|(_, cs)| cs.len() == 2)
			corners.fold(
				nodes,
				|new, (id, neighbors)| {
					neighbors.fold(
						new.remove(id),
						|acc, neigh| {
							acc.update(
								neigh,
								|val| {
									match val {
										Ok(ns) => Ok(ns.drop_if(|n| n == id))
										Err(_) => crash "neighbor should not be missing"
									}
								},
							)
						},
					)
				},
			)
				|> p1
		}
	}
}

Coord : (I64, I64)

ID : Str

to_grid : NodeToLinks -> Try(List(List(ID)), _)
to_grid = |nodes| {
	first_corner = nodes.to_list().find_first(
		|(_, neighbors)| {
			neighbors.len() == 2
		},
	)?

	side = nodes.len().to_f64().sqrt().floor_to_u64_try()?
	var $seen_nodes = Set.empty().insert(first_corner.0)
	var $next = first_corner.0
	var $first_row = [first_corner.0]
	while $first_row.len() < side {
		edges = nodes.get($next)?
		next_neighbor = edges.find_first(
			|edge| {
				edge_conns = nodes.get(edge) ?? []
				!$seen_nodes.contains(edge) and edge_conns.len() <= 3
			},
		)?
		$next = next_neighbor
		$seen_nodes = $seen_nodes.insert($next)
		$first_row = $first_row.append($next)
	}

	var $grid = [$first_row]
	var $prev_row = $first_row
	while $grid.len() < side {
		next_row = $prev_row.fold_try(
			[],
			|row, node| {
				edges = nodes.get(node)?
				below = edges.find_first(|edge| !$seen_nodes.contains(edge))?
				Ok(row.append(below))
			},
		)?
		$seen_nodes = next_row.fold($seen_nodes, |acc, node| acc.insert(node))
		$grid = $grid.append(next_row)
		$prev_row = next_row
	}

	Ok($grid)
}

rotate : List(List(a)) -> List(List(a))
rotate = |grid| {
	match grid {
		[] => []
		[first, ..] => {
			cols = first.len()
			var $result = []
			var $col = 0
			while $col < cols {
				new_row = grid.fold_rev(
					[],
					|row, acc| {
						match row.get($col) {
							Ok(cell) => acc.append(cell)
							Err(_) => acc
						}
					},
				)
				$result = $result.append(new_row)
				$col = $col + 1
			}
			$result
		}
	}
}

mirror : List(List(a)) -> List(List(a))
mirror = |grid| {
	grid.map(List.rev)
}

expect rotate([[1, 2, 3], [4, 5, 6], [7, 8, 9]]) == [[7, 4, 1], [8, 5, 2], [9, 6, 3]]
expect mirror([[1, 2, 3], [4, 5, 6], [7, 8, 9]]) == [[3, 2, 1], [6, 5, 4], [9, 8, 7]]

grid_to_coords : List(List(ID)) -> Dict(ID, Coord)
grid_to_coords = |grid| {
	grid.fold(
		(Dict.empty(), 0),
		|(coords, y), row| {
			(row_coords, _) = row.fold(
				(coords, 0),
				|(acc, x), id| (acc.insert(id, (x, y)), x + 1),
			)
			(row_coords, y + 1)
		},
	).0
}

coordinate_triangulator : Coord, Coord, Coord, List(List(ID)) -> (ID -> Coord)
coordinate_triangulator = |point1, point2, point3, input| {
	d12 : Coord
	d12 = (point2.0 - point1.0, point2.1 - point1.1)
	d23 : Coord
	d23 = (point3.0 - point2.0, point3.1 - point2.1)

	as_is = |a| a
	steps = [as_is, rotate, rotate, rotate, mirror, rotate, rotate, rotate]

	matched =
		match steps.fold_until(
			Searching(input),
			|state, transform| {
				match state {
					Found(_) => Break(state)
					Searching(grid) => {
						next_grid = transform(grid)
						coords = grid_to_coords(next_grid)
						is_match =
							match (coords.get("1"), coords.get("2"), coords.get("3")) {
								(Ok(c1), Ok(c2), Ok(c3)) => {
									(c2.0 - c1.0, c2.1 - c1.1) == d12
										and (c3.0 - c2.0, c3.1 - c2.1) == d23
								}
								_ => Bool.False
							}
						if is_match {
							Break(Found(coords))
						} else {
							Continue(Searching(next_grid))
						}
					}
				}
			},
		) {
			Found(coords) => coords
			Searching(_) => crash "No matching orientation found"
		}

	grid_p1 = matched.get("1") ?? crash "ID 1 not found in grid"
	offset_x = point1.0 - grid_p1.0
	offset_y = point1.1 - grid_p1.1

	|id| {
		(x, y) = matched.get(id) ?? crash "ID not found in grid"
		(x + offset_x, y + offset_y)
	}
}
