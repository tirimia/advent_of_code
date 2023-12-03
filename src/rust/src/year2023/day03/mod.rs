use std::collections::{
    HashMap,
    HashSet,
};

use crate::Parseable;

mod verify;

type PartNumber = usize;
type PartNumberSum = usize;
type GearRatioSum = usize;
type Coordinates = (usize, usize);

#[derive(PartialEq, Debug)]
enum Symbol {
    Gear,
    NotGear,
}

#[derive(Default, Debug)]
pub struct EngineSchematic {
    parts: Vec<EnginePart>,
    symbols: HashMap<Coordinates, Symbol>,
}

impl Parseable for EngineSchematic {
    fn parse(s: &str) -> Option<Self> {
        let mut schematic = EngineSchematic::default();
        s.lines()
            .enumerate()
            .for_each(|(line_num, line)| {
                let mut line_idx = 0;
                Self::parse_line(line).iter().for_each(|found| {
                    match found.as_ref() {
                        num if num.parse::<usize>().is_ok() => {
                            let part = EnginePart {
                                number: num
                                    .parse::<usize>()
                                    .expect("Will never crash"),
                                positions: num
                                    .char_indices()
                                    .map(|(idx, _)| (idx + line_idx, line_num))
                                    .collect(),
                            };

                            schematic.parts.push(part);
                            line_idx += num.len();
                        }
                        "" => {
                            line_idx += 1;
                        }
                        _ => {
                            schematic.symbols.insert(
                                (line_idx, line_num),
                                // TODO: move this to a function
                                if found == "*" {
                                    Symbol::Gear
                                } else {
                                    Symbol::NotGear
                                },
                            );
                            line_idx += 1;
                        }
                    }
                });
            });
        Some(schematic)
    }
}

impl EngineSchematic {
    fn symbol_at_position(&self, position: &Coordinates) -> Option<&Symbol> {
        self.symbols.get(position)
    }

    pub fn parse_line(s: &str) -> Vec<String> {
        let mut ret: Vec<String> = Vec::new();
        let mut num_string = String::with_capacity(3);
        for c in s.chars() {
            if c.is_ascii_digit() {
                num_string.push(c);
                continue;
            }
            if !num_string.is_empty() {
                ret.push(num_string.clone());
                num_string.clear();
            }
            ret.push(if c == '.' {
                String::new()
            } else {
                c.to_string()
            })
        }
        if !num_string.is_empty() {
            ret.push(num_string.clone())
        }
        ret
    }
}

#[derive(Debug)]
struct EnginePart {
    number: PartNumber,
    // TODO: we only technically need the line number, the rest we can compute
    positions: HashSet<Coordinates>,
}

trait Cartesian {
    fn neighbors(&self) -> HashSet<Coordinates>;
}

impl Cartesian for Coordinates {
    fn neighbors(&self) -> HashSet<Coordinates> {
        (-1..=1)
            .flat_map(|dx| {
                (-1..=1).filter_map(move |dy| {
                    if (dx, dy) == (0, 0) {
                        None
                    } else {
                        Some((
                            (self.0 as isize + dx).unsigned_abs(),
                            (self.1 as isize + dy).unsigned_abs(),
                        ))
                    }
                })
            })
            .collect()
    }
}

pub fn part_1(schematic: EngineSchematic) -> PartNumberSum {
    schematic
        .parts
        .iter()
        .filter(|part| {
            part.positions.iter().any(|position| {
                position.neighbors().iter().any(|neighbor| {
                    schematic.symbol_at_position(neighbor).is_some()
                })
            })
        })
        .map(|part| part.number)
        .sum()
}

pub fn part_2(schematic: EngineSchematic) -> GearRatioSum {
    let mut res = 0usize;
    // coord of gear and the value that saw it
    let mut gears_seen: HashMap<Coordinates, usize> = HashMap::new();
    schematic.parts.iter().for_each(|part| {
        for pos in part.positions.iter() {
            if let Some(gear) = pos.neighbors().iter().find(|neighbor| {
                schematic.symbol_at_position(neighbor) == Some(&Symbol::Gear)
            }) {
                if let Some(val) = gears_seen.get(gear) {
                    res += dbg!(val * part.number);
                } else {
                    gears_seen.insert(*gear, dbg!(part.number));
                }
                break;
            }
        }
    });
    res
}
