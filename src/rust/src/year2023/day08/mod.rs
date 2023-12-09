use std::collections::HashMap;

use crate::{
    lowest_common_multiple,
    Parseable,
};

mod verify;

type NodeName = String;

#[derive(Debug, PartialEq, Clone)]
pub struct Map {
    instructions: Vec<Direction>,
    network: HashMap<NodeName, (NodeName, NodeName)>,
}

impl Map {
    fn steps_from_to(
        &self,
        depth: usize,
        start: &str,
        to_predicate: fn(&str) -> bool,
    ) -> usize {
        if to_predicate(start) {
            return depth;
        }

        let nodes = self
            .network
            .get(start)
            .expect("this will never fail");

        let new_start = match self
            .instructions
            .get(depth % self.instructions.len())
            .expect("this will never fail")
        {
            Direction::Left => &nodes.0,
            Direction::Right => &nodes.1,
        };

        // TODO: could move to_predicate and just have this implemented per strategy
        self.steps_from_to(depth + 1, new_start, to_predicate)
    }
}

// TODO: consider using fromstr but modified
impl Parseable for Map {
    fn parse(s: &str) -> Option<Self> {
        let (instructions_raw, network_raw) = s.split_once("\n\n")?;

        Some(Self {
            instructions: instructions_raw
                .split("")
                .filter_map(Direction::parse)
                .collect(),
            network: HashMap::from_iter(network_raw.split('\n').filter_map(
                |line| {
                    let (current, leaves_raw) = line.split_once(" = ")?;
                    let len = leaves_raw.len();

                    // We know the indeces are 3 letters long, so we can use the slices
                    Some((
                        current.into(),
                        (
                            leaves_raw[1..4].into(),
                            leaves_raw[len - 4..len - 1].into(),
                        ),
                    ))
                },
            )),
        })
    }
}

#[derive(Debug, PartialEq, Clone)]
enum Direction {
    Left,
    Right,
}

impl Parseable for Direction {
    fn parse(s: &str) -> Option<Self> {
        match s {
            "L" => Some(Self::Left),
            "R" => Some(Self::Right),
            _ => None,
        }
    }
}

pub fn part_1(map: Map) -> usize {
    map.steps_from_to(0, "AAA", |node| node == "ZZZ")
}

pub fn part_2(map: Map) -> usize {
    map.network
        .keys()
        .filter(|key| key.ends_with('A'))
        .map(|start| map.steps_from_to(0, start, |node| node.ends_with('Z')))
        .reduce(lowest_common_multiple)
        .expect("not to fail")
}
