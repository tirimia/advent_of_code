import "../../../inputs/2026/06/test" as test_input : Str
import "../../../inputs/2026/06/puzzle" as puzzle_input : Str

main! = |_| {
	test_grid = to_grid(test_input)?
	puzzle_grid = to_grid(puzzle_input)?
	expect p1(test_grid) == Ok("6")
	expect p1(puzzle_grid) == Ok("943")
	Ok({})
}

NodeToLinks : Dict(Str, List(Str))

to_grid : Str -> Try(NodeToLinks, _)
to_grid = |input| {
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
