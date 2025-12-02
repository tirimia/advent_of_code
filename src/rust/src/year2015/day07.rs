// use std::ops::{
//     BitAnd,
//     BitOr,
// };

// #[derive(Debug, PartialEq)]
// pub struct Wire<'a> {
//     name: &'a str,
//     value: u16,
// }
// impl<'a> From<&'a str> for Wire<'a> {
//     fn from(source: &'a str) -> Self { Wire::new(source) }
// }

// impl<'a> Wire<'a> {
//     fn new(name: &'a str) -> Self { Self { name, value: 0 } }
//     fn process(&mut self, process: Process) -> u16 {
//         match process {
//             Process::Input(val) => val,
//             Process::Not(wire) => wire.value,
//             Process::And(lhs, rhs) => lhs.value.bitand(rhs.value),
//             Process::Or(lhs, rhs) => lhs.value.bitor(rhs.value),
//             Process::Lshift(wire, value) => {
//                 wire.value
//                     .checked_shl(value.into())
//                     .expect("LSHIFT failed")
//             }

//             Process::Rshift(wire, value) => {
//                 wire.value
//                     .checked_shr(value.into())
//                     .expect("RSHIFT failed")
//             }
//         }
//     }
// }
// #[derive(Debug, PartialEq)]
// pub enum Process<'a> {
//     // TODO: Input can also be a wire :cry:
//     Input(u16),
//     Not(Wire<'a>),
//     And(Wire<'a>, Wire<'a>),
//     Or(Wire<'a>, Wire<'a>),
//     Lshift(Wire<'a>, u16),
//     Rshift(Wire<'a>, u16),
// }
// impl<'a> Process<'a> {
//     // x AND y
//     // x OR y
//     // x LSHIFT 2
//     // y RSHIFT 2
//     // NOT a
//     // 12312
//     fn parse(s: &'a str) -> Option<Self> {
//         if let Some((lhs, rhs)) = s.split_once(" AND ") {
//             return Some(Self::And(lhs.into(), rhs.into()));
//         }
//         if let Some((lhs, rhs)) = s.split_once(" OR ") {
//             return Some(Self::Or(lhs.into(), rhs.into()));
//         }
//         if let Some((lhs, rhs)) = s.split_once(" RSHIFT ") {
//             return Some(Self::Rshift(lhs.into(), rhs.parse().ok()?));
//         }
//         if let Some((lhs, rhs)) = s.split_once(" LSHIFT ") {
//             return Some(Self::Lshift(lhs.into(), rhs.parse().ok()?));
//         }
//         if let Some((_lhs, rhs)) = s.split_once(' ') {
//             return Some(Self::Not(rhs.into()));
//         }
//         Some(Self::Input(s.parse().ok()?))
//     }
// }
// #[derive(Debug, PartialEq)]
// pub struct Instruction<'a> {
//     process: Process<'a>,
//     destination: Wire<'a>,
// }
// impl<'a> Instruction<'a> {
//     fn parse(s: &'a str) -> Option<Self> {
//         let (lhs, destination) = s.split_once(" -> ")?;
//         let process = Process::parse(lhs)
//             .unwrap_or_else(|| panic!("{lhs} count not be parsed"));
//         Some(Self {
//             process,
//             destination: Wire::new(destination),
//         })
//     }
// }

// pub struct Instructions<'a>(Vec<Instruction<'a>>);
// impl<'a> Instructions<'a> {
//     fn parse(s: &'a str) -> Option<Vec<Instruction<'a>>> {
//         let mut lines: Vec<&str> = s.lines().collect();
//         lines.sort();

//         lines
//             .into_iter()
//             .map(Instruction::parse)
//             .inspect(|i| {
//                 dbg!(i);
//             })
//             .collect::<Option<Vec<Instruction<'a>>>>()
//     }
// }
// // pub fn part_1(instructions: Vec<Instruction>) -> usize {
// //     let mut totals: HashMap<&str, usize> = HashMap::new();
// //     instructions.into_iter().for_each(|instruction| {
// //         let mut target = totals.entry(instruction.destination).or_insert(0) +
// //         instruction
// //             .destination
// //             .process(instruction.process)
// //     });
// //     *totals.get("a").unwrap_or(&0usize)
// // }
// #[cfg(test)]
// mod tests {
//     use super::*;

//     #[test]
//     fn test_part_1() {
//         let puzzle_input = Instructions::parse(include_str!(
//             "../../../../inputs/2015/07/puzzle"
//         ))
//         .unwrap();
//         assert_eq!(puzzle_input, Vec::new());
//         // assert_eq!(part_1(puzzle_input), 16076);
//     }
// }
