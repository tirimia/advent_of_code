use std::collections::HashMap;

use crate::lowest_common_multiple;

mod verify;

#[derive(Debug, PartialEq, Clone)]
struct Edges<'a> {
    left: &'a str,
    right: &'a str,
}

#[derive(Debug, PartialEq, Clone)]
pub struct Map<'a> {
    instructions: Vec<Direction>,
    network: HashMap<&'a str, Edges<'a>>,
}

impl<'a> Map<'a> {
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
            Direction::Left => &nodes.left,
            Direction::Right => &nodes.right,
        };

        // TODO: could move to_predicate and just have this implemented per strategy
        self.steps_from_to(depth + 1, new_start, to_predicate)
    }
    pub fn parse(s: &'a str) -> Option<Self> {
        let (instructions_raw, network_raw) = s.split_once("\n\n")?;
        let mut network = HashMap::new();
        network_raw.split('\n').for_each(|line| {
            let (current, leaves_raw) =
                line.split_once(" = ").expect("not to fail");
            let len = leaves_raw.len();

            // We know the indeces are 3 letters long, so we can use the slices
            network.insert(
                current,
                Edges {
                    left: leaves_raw[1..4].into(),
                    right: leaves_raw[len - 4..len - 1].into(),
                },
            );
        });
        Some(Self {
            instructions: instructions_raw
                .chars()
                .map(Direction::new)
                .collect(),
            network,
        })
    }
}

// TODO: consider using fromstr but modified

#[derive(Debug, PartialEq, Clone)]
enum Direction {
    Left,
    Right,
}

impl Direction {
    fn new(c: char) -> Self {
        match c {
            'L' => Self::Left,
            _ => Self::Right,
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
