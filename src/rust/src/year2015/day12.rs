// use std::{
//     collections::HashMap,
//     hash::Hash,
// };

// #[derive(PartialEq, Eq)]
// enum Document {
//     Array(Vec<Document>),
//     Object(HashMap<Document, Document>),
//     Number(isize),
//     String(String),
// }

// // TODO: find out what is causing derive Hash to not work, assuming the derive macro can't do it recursively
// impl Hash for Document {
//     fn hash<H: std::hash::Hasher>(&self, state: &mut H) {
//         core::mem::discriminant(self).hash(state);
//     }
// }

// impl Document {
//     fn parse_string(s: &str) -> (Self, &str) {
//         let (st, remainder) = s.split_once('"').unwrap();
//         (
//             Document::String(st.to_owned()), remainder
//         )
//     }
//     fn parse_number(s: &str) -> (Self, &str) {
//         let ha = s.chars().into_iter().try_fold(0, |acc, wjhat| {
//             let num = wjhat.to_digit(10).
//             acc
//         });
//         let mut chrs = s
//             .chars()
//             .map_while(
//                 |c|
//                 if let Some(n) = c.to_digit(10) {
//             num = num * 10 + n;
//             Some(c)
//         } else { None });
//         (Document::Number(num as isize), chrs.collect::<String>().as_str())
//     }
//     fn parse_array(s: &str) -> (Self, &str) {

//     }
//     fn parse(source: &str) -> Self {
//         match source[0] {
//             '[' =>
//         }
//     }

//     fn sum_all(document: Self) -> isize {
//         match document {
//             Document::Array(vec) => {
//                 vec.into_iter().map(Document::sum_all).sum()
//             }
//             Document::Object(map) => {
//                 map.into_iter()
//                     .map(|(k, v)| Document::sum_all(k) + Document::sum_all(v))
//                     .sum()
//             }
//             Document::Number(num) => num,
//             Document::String(_) => 0,
//         }
//     }
//     // TODO: evaluate making one function out of these two using an entity filter, always true for first, false in the second when red in values
//     fn sum_without_red(&self) -> isize { 0 }
// }

// pub fn part_1(source: &str) -> isize {
//     Document::sum_all(Document::parse(source))
// }
// pub fn part_2(source: &str) -> isize {
//     Document::parse(source).sum_without_red()
// }

// #[cfg(test)]
// mod tests {
//     use std::collections::HashMap;

//     use super::*;

//     #[test]
//     fn test_sum() {
//         assert_eq!(
//             Document::sum_all(Document::Object(HashMap::from([
//                 (Document::Number(1), Document::Number(2)),
//                 (Document::String("b".to_owned()), Document::Number(4))
//             ]))),
//             7
//         );
//     }

//     #[test]
//     fn test_p1_example() {
//         // Enjoyed writing the search and replace from the problem statement so much
//         // '<,'>s/^\ +\(.*\)\ and \(.*\) both have a sum of \(.\).$/(r#"\1"#, \3), (r#"\2"# ,\3),
//         let examples = HashMap::from([
//             (r#"[1,2,3]"#, 6),
//             (r#"{"a":2,"b":4}"#, 6),
//             (r#"[[[3]]]"#, 3),
//             (r#"{"a":{"b":4},"c":-1}"#, 3),
//             (r#"{"a":[-1,1]}"#, 0),
//             (r#"[-1,{"a":1}]"#, 0),
//             (r#"[]"#, 0),
//             (r#"{}"#, 0),
//         ]);
//         for (doc, intended) in examples {
//             assert_eq!(part_1(doc), intended);
//         }
//     }
//     // 111754
//     // 65402
// }
