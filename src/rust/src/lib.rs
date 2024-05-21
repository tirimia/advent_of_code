#![feature(test)]
pub mod year2015;
pub mod year2023;

trait Parseable: Sized {
    fn parse(s: &str) -> Option<Self>;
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
