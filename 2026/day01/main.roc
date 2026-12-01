app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.Stdout
import cli.Path

main! = |args| {
	filename = match args {
		[_] => "example.txt"
		_ => "input.txt"
	}

	input = Path.read_utf8!(
		Path.utf8(filename),
	)?

	parsed = parse(input)
	numbers = parsed
		|> Str.split_on("\n")
		|> List.keep_oks(I64.from_str)

	_result1 = part1(parsed)
	_result2 = part2(parsed)

	result = day01(numbers)
	dbg result

	result2 = day01_p2(numbers)
	dbg result2

	Ok({})
}

parse = |input| {
	input
}

part1 = |_input| {
	0
}

part2 = |_input| {
	0
}

expect part1(parse("")) == 0

expect part2(parse("")) == 0

frequency = |items|
	items.fold(
		Dict.empty(),
		|dict, item|
			dict.update(
				item,
				|existing| match existing {
					Ok(count) => Ok(count + 1)
					Err(_) => Ok(1)
				},
			),
	)

example_items : List(I64)
example_items = [
	57,
	57,
	55,
	57,
	76,
	78,
	57,
	45,
	43,
	78,
	43,
	76,
	43,
	78,
	57,
	45,
	57,
	76,
	43,
	43,
	76,
]

expect day01(example_items) == 186276

day01 = |inputs| {
	inputs
		|> frequency
		|> Dict.to_list
		|> List.sort_by_reversed(|entry| entry.1)
		|> List.take_first(3)
		|> List.map(|entry| entry.0)
		|> List.fold(1, |acc, item| acc * item)
}

day01_p2 = |inputs| {
	inputs
		|> frequency
		|> Dict.to_list
		|> List.sort_by_reversed(|entry| entry.1)
		|> List.take_last(3)
		|> List.map(|entry| entry.0)
		|> List.fold(1, |acc, item| acc * item)
}
