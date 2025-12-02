#![feature(test)]
#![feature(const_trait_impl)]
#![feature(iter_map_windows)]

pub mod year2015;
pub mod year2023;
pub mod year2024;

trait Parseable: Sized {
    fn parse(s: &str) -> Option<Self>;
}

trait MustParse: Sized {
    fn parse(s: &str) -> Self;
}

trait ParseableFromSymbol: Sized {
    fn parse(s: char) -> Option<Self>;
}

fn lowest_common_multiple(lhs: usize, rhs: usize) -> usize {
    lhs * rhs / greatest_common_divisor(lhs, rhs)
}

fn greatest_common_divisor(lhs: usize, rhs: usize) -> usize {
    let mut max = lhs;
    let mut min = rhs;
    if min > max {
        std::mem::swap(&mut max, &mut min);
    }

    loop {
        let res = max % min;
        if res == 0 {
            return min;
        }

        max = min;
        min = res;
    }
}

// fn count_matches<T, Iter: Iterator<Item = T>, Pred: Fn(&T) -> bool>(
//     iter: Iter,
//     predicate: Pred,
// ) -> usize {
//     iter.filter(predicate).count()
// }

// fn counter<T: Hash + Eq + PartialEq, Iter: Iterator<Item = T>>(
//     iter: Iter,
// ) -> HashMap<T, usize> {
//     iter.fold(HashMap::new(), |mut acc, current| {
//         *acc.entry(current).or_insert(0) += 1;
//         acc
//     })
// }
