use itertools::Itertools;

fn main() {
    let (a, b, c) = std::fs::read_to_string("inputs/day1.txt")
        .expect("Failed to read file")
        .split("\r\n\r\n")
        .map(|group| {
            group
                .lines()
                .filter_map(|line| line.parse::<u32>().ok())
                .sum::<u32>()
        })
        .sorted_by(|a, b| b.cmp(a))
        .next_tuple()
        .expect("Expected at least 3 groups");

    let pt1 = a;
    let pt2 = a + b + c;
    println!("Part 1: {}\nPart 2: {}", pt1, pt2);
}
