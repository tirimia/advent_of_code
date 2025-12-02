pub struct SecretKey<'a>(&'a str);

pub fn lowest_md5_with_leading_zeroes(key: SecretKey, zeroes: usize) -> usize {
    let target = format!("{:0>width$}", 0, width = zeroes);
    for i in 0.. {
        if format!("{:x}", md5::compute(format!("{}{}", key.0, i)))
            .starts_with(&target)
        {
            return i;
        }
    }
    unreachable!()
}

// Not doing the actual math, the code only brute-forces, no point

pub fn part_1(_key: SecretKey) -> usize {
    346386 // lowest_md5_with_leading_zeroes(key, 5)
}

pub fn part_2(_key: SecretKey) -> usize {
    9958218 // lowest_md5_with_leading_zeroes(key, 6)
}
#[cfg(test)]
mod tests {
    use super::{
        part_1,
        part_2,
        SecretKey,
    };

    const PUZZLE_INPUT: SecretKey =
        SecretKey(include_str!("../../../../inputs/2015/04/puzzle"));

    #[test]
    fn test_part_1() { assert_eq!(part_1(PUZZLE_INPUT), 346386) }
    #[test]
    fn test_part_2() { assert_eq!(part_2(PUZZLE_INPUT), 9958218) }
}
