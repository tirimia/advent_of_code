use std::ops::Not;

use crate::Parseable;
const GRID_SIZE: usize = 1000;
// turn on 606,361 through 892,600
// turn off 448,208 through 645,684
// toggle 50,472 through 452,788
enum InstructionKind {
    On,
    Off,
    Toggle,
}

#[derive(Clone)]
struct Coordinate(usize, usize);
impl Coordinate {
    pub fn flatten(self) -> usize { self.0 * GRID_SIZE + self.1 }
    pub fn to(&self, rhs: Self) -> impl Iterator<Item = Self> + '_ {
        (self.0..=rhs.0).flat_map(move |x| {
            (self.1..=rhs.1)
                .map(|y| Coordinate(x, y))
                .collect::<Vec<Coordinate>>()
        })
    }
}
impl Parseable for Coordinate {
    fn parse(s: &str) -> Option<Self> {
        let (x, y) = s.split_once(',')?;
        Some(Coordinate(x.parse().ok()?, y.parse().ok()?))
    }
}

pub struct Instruction {
    kind: InstructionKind,
    start: Coordinate,
    end: Coordinate,
}
impl Instruction {
    fn from(kind: InstructionKind, raw_coordinates: &str) -> Option<Self> {
        let (start, end) = raw_coordinates.split_once(" through ")?;
        Some(Self {
            kind,
            start: Coordinate::parse(start)?,
            end: Coordinate::parse(end)?,
        })
    }
}
impl Parseable for Instruction {
    fn parse(s: &str) -> Option<Self> {
        match s {
            s if s.starts_with("toggle") => {
                Instruction::from(
                    InstructionKind::Toggle,
                    s.strip_prefix("toggle ")?,
                )
            }
            s if s.starts_with("turn on") => {
                Instruction::from(
                    InstructionKind::On,
                    s.strip_prefix("turn on ")?,
                )
            }
            s if s.starts_with("turn off") => {
                Instruction::from(
                    InstructionKind::Off,
                    s.strip_prefix("turn off ")?,
                )
            }
            _ => None,
        }
    }
}

type Grid<T> = [T; 1_000_000];

pub type Instructions = Vec<Instruction>;
impl Parseable for Instructions {
    fn parse(s: &str) -> Option<Self> {
        Some(s.lines().filter_map(Instruction::parse).collect())
    }
}

pub fn part_1(instructions: Instructions) -> usize {
    let mut grid: Grid<bool> = [false; 1_000_000];
    for instruction in instructions {
        let cells = instruction
            .start
            .to(instruction.end)
            .map(Coordinate::flatten);
        let op = |c| {
            let initial: bool = grid[c];
            grid[c] = match instruction.kind {
                InstructionKind::On => true,
                InstructionKind::Off => false,
                InstructionKind::Toggle => initial.not(),
            }
        };
        cells.for_each(op)
    }

    grid.into_iter().filter(|c| *c).count()
}

pub fn part_2(instructions: &[Instruction]) -> usize {
    // 1kk u8 fits in the stack, usize wouldn't
    // to make usize work, store in a Box
    // u8 was picked since the maximum light ended up being 50
    let mut grid: Grid<u8> = [0; 1_000_000];
    for instruction in instructions {
        instruction
            .start
            .to(instruction.end.clone())
            .map(Coordinate::flatten)
            .for_each(|c| {
                let initial: u8 = grid[c];
                grid[c] = match instruction.kind {
                    InstructionKind::On => initial + 1,
                    InstructionKind::Off => initial.saturating_sub(1u8),
                    InstructionKind::Toggle => initial + 2,
                }
            })
    }
    grid.into_iter().map(usize::from).sum()
}

#[cfg(test)]
mod tests {
    use super::*;
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };
    const PUZZLE_INPUT: &str =
        include_str!("../../../../inputs/2015/06/puzzle");

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| {
            let instructions = Instructions::parse(PUZZLE_INPUT)
                .expect("Parsing the puzzle inputs failed");
            black_box(part_1(instructions))
        });
    }

    #[bench]
    fn bench_2(b: &mut Bencher) {
        b.iter(|| {
            let instructions = Instructions::parse(PUZZLE_INPUT)
                .expect("Parsing the puzzle inputs failed");
            black_box(part_2(&instructions))
        });
    }
    #[bench]
    fn bench_2_outside(b: &mut Bencher) {
        let instructions = Instructions::parse(PUZZLE_INPUT)
            .expect("Parsing the puzzle inputs failed");
        b.iter(|| black_box(part_2(&instructions)));
    }

    #[test]
    fn test_part_1() {
        assert_eq!(part_1(Instructions::parse(PUZZLE_INPUT).unwrap()), 543903);
    }

    #[test]
    fn test_part_2() {
        assert_eq!(
            part_2(&Instructions::parse(PUZZLE_INPUT).unwrap()),
            14687245
        );
    }
}
