mod verify;

use std::cmp::max;

use crate::Parseable;

type ElfGame = Vec<Game>;
impl Parseable for ElfGame {
    fn parse(s: &str) -> Option<Self> {
        Some(s.lines().filter_map(Game::parse).collect())
    }
}

trait Solution {
    fn part_1(&self) -> usize;
    fn part_2(&self) -> usize;
}

impl Solution for ElfGame {
    fn part_1(&self) -> usize { self.iter().filter_map(Game::valid_id).sum() }

    fn part_2(&self) -> usize {
        self.iter()
            .map(Game::fewest_possible)
            .map(Set::power)
            .sum()
    }
}

struct Game {
    id: usize,
    rounds: Vec<Set>,
}

impl Game {
    fn valid_id(&self) -> Option<usize> {
        if self.rounds.iter().all(Set::possible) {
            return Some(self.id);
        }
        None
    }
    fn fewest_possible(&self) -> Set {
        self.rounds.iter().fold([0; 3], |maximums, set| {
            [
                max(maximums[0], set[0]),
                max(maximums[1], set[1]),
                max(maximums[2], set[2]),
            ]
        })
    }
}

impl Parseable for Game {
    fn parse(s: &str) -> Option<Self> {
        let (game, rounds) = s.split_once(": ")?;
        let (_, raw_id) = game.split_once(' ')?;
        let id = raw_id.parse::<usize>().ok()?;

        Some(Self {
            id,
            rounds: rounds
                .split("; ")
                .filter_map(Set::parse)
                .collect(),
        })
    }
}

enum Color {
    Red = 0,
    Green = 1,
    Blue = 2,
}
impl Parseable for Color {
    fn parse(s: &str) -> Option<Self> {
        Some(match s {
            "green" => Self::Green,
            "red" => Self::Red,
            "blue" => Self::Blue,
            _ => None?,
        })
    }
}

trait Possible {
    fn possible(&self) -> bool;
}
trait Power {
    fn power(self) -> usize;
}
type Set = [usize; 3];
impl Possible for Set {
    fn possible(&self) -> bool {
        self[Color::Red as usize] <= 12
            && self[Color::Green as usize] <= 13
            && self[Color::Blue as usize] <= 14
    }
}
impl Power for Set {
    fn power(self) -> usize { self.iter().product() }
}
impl Parseable for Set {
    fn parse(s: &str) -> Option<Self> {
        let mut new_round: Set = [0; 3];
        s.split(", ")
            .filter_map(|pair| {
                let (num, color) = pair.split_once(' ')?;
                let count = num.parse::<usize>().ok()?;
                let col = Color::parse(color)?;
                Some((col, count))
            })
            .for_each(|(col, count)| new_round[col as usize] = count);
        Some(new_round)
    }
}
