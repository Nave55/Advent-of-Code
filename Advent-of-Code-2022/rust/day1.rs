use itertools::Itertools;

fn main() {
    let input = std::fs::read_to_string("inputs/day1.txt")
        .expect("Failed to read file")
        .split("\r\n\r\n")
        .map(|group| {
            group
                .lines()
                .filter_map(|line| line.parse::<u32>().ok())
                .sum::<u32>()
        })
        .sorted_by(|a, b| b.cmp(a))
        .collect::<Vec<_>>();

    let pt1 = input[0];
    let pt2 = input[..3].iter().sum::<u32>();
    println!("Part 1: {}\nPart 2: {}", pt1, pt2);
}
