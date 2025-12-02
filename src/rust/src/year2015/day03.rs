use std::collections::HashSet;

use crate::{
    MustParse,
    ParseableFromSymbol,
};

#[derive(Clone)]
pub enum Direction {
    North,
    West,
    South,
    East,
}

impl ParseableFromSymbol for Direction {
    fn parse(s: char) -> Option<Self> {
        Some(match s {
            '^' => Self::North,
            'v' => Self::South,
            '>' => Self::East,
            '<' => Self::West,
            _ => None?,
        })
    }
}

type Coordinates = (isize, isize);
trait Move {
    fn go(self, direction: &Direction) -> Self;
}
impl Move for Coordinates {
    fn go(self, direction: &Direction) -> Self {
        match direction {
            Direction::North => (self.0, self.1 + 1),
            Direction::South => (self.0, self.1 - 1),
            Direction::East => (self.0 + 1, self.1),
            Direction::West => (self.0 - 1, self.1),
        }
    }
}

type Directions = Vec<Direction>;

impl MustParse for Directions {
    fn parse(s: &str) -> Self {
        s.chars().filter_map(Direction::parse).collect()
    }
}

struct Santa {
    current_location: Coordinates,
    houses_visited: HashSet<Coordinates>,
    progress: usize,
    directions: Directions,
}

impl Santa {
    fn new(directions: &[Direction]) -> Self {
        let starting_position = (0, 0);
        Self {
            current_location: starting_position,
            houses_visited: HashSet::from([starting_position]),
            progress: 0,
            directions: directions.to_vec(),
        }
    }
}

impl Iterator for Santa {
    type Item = HashSet<Coordinates>;

    fn next(&mut self) -> Option<Self::Item> {
        let new_position = self
            .current_location
            .go(self.directions.get(self.progress)?);

        self.houses_visited.insert(new_position);
        self.current_location = new_position;

        self.progress += 1;

        Some(self.houses_visited.clone())
    }
}

pub fn part_1(directions: &[Direction]) -> usize {
    Santa::new(directions).last().unwrap().len()
}

pub fn part_2(directions: &[Direction]) -> usize {
    let (santa, robo_santa) = directions.iter().enumerate().fold(
        (Vec::new(), Vec::new()),
        |(mut santa, mut robo), (idx, direction)| {
            if idx % 2 == 0 {
                santa.push(direction.clone());
            } else {
                robo.push(direction.clone());
            }
            (santa, robo)
        },
    );
    Santa::new(&santa)
        .last()
        .unwrap()
        .union(&Santa::new(&robo_santa).last().unwrap())
        .collect::<HashSet<&Coordinates>>()
        .len()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn example_test_part_1() {
        assert_eq!(part_1(&[Direction::West]), 2);
        assert_eq!(
            part_1(&[
                Direction::North,
                Direction::East,
                Direction::South,
                Direction::West
            ]),
            4
        );
    }
    const PUZZLE_INPUT: &str =
        include_str!("../../../../inputs/2015/03/puzzle");

    #[test]
    fn test_part_1() {
        assert_eq!(part_1(&Directions::parse(PUZZLE_INPUT)), 2565)
    }
    #[test]
    fn test_part_2() {
        assert_eq!(part_2(&Directions::parse(PUZZLE_INPUT)), 2639)
    }
}
