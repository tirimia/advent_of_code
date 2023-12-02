pub mod year2023;

trait Parseable: Sized {
    fn parse(s: &str) -> Option<Self>;
}
