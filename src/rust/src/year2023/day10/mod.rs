// use std::collections::HashMap;

// mod tile;
// mod verify;
// use tile::Tile;

// use crate::Parseable;

// type Coordinate = (usize, usize);
// struct Map {
//     start_position: Coordinate,
//     pipes: HashMap<Coordinate, Tile>,
// }

// impl Parseable for Map {
//     fn parse(s: &str) -> Option<Self> {
//         let mut start_position = (0, 0);
//         let pipes = HashMap::from_iter(s.lines().enumerate().flat_map(
//             |(row_idx, row)| {
//                 row.chars()
//                     .enumerate()
//                     .filter_map(move |(column, c)| {
//                         let tile = Tile::from_char(c)?;
//                         let coordinates = (column, row_idx);
//                         if tile == Tile::Ground {
//                             start_position = coordinates;
//                         }
//                         Some((coordinates, tile))
//                     })
//             },
//         ));
//         Some(Self {
//             start_position,
//             pipes,
//         })
//     }
// }

// fn part_1(map: Map) -> usize {
//     // TODO: std::iter::repeat(()) for loops of nothing
//     let mut res = 0;
//     let mut point = map.start_position;
//     // while let Some(next) = map.pipes.get(point) {}
//     res
// }
