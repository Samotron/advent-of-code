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

	result1 = part1(input)
	result2 = part2(input)

	Stdout.line!("Part 1: ${Str.inspect(result1)}")?
	Stdout.line!("Part 2: ${Str.inspect(result2)}")?
	Ok({})
}

findPosition = |input| {
	waypoints = "roygbv"
	result = waypoints
		|> Str.to_utf8
		|> List.find_first_index(|c| c == input)

	result
}

getDistance = |current, next| {
	currentIndex = findPosition(current)?
	nextIndex = findPosition(next)?
	distance = match nextIndex.order_relative_to(currentIndex) {
		Same => 6
		Before => 6 + nextIndex - currentIndex
		After => nextIndex - currentIndex
	}
	Ok(distance)
}

part1 = |input| {
	vals = input
		|> Str.trim
		|> Str.to_utf8

	starts = List.prepend(vals, 'r')
	distances = List.map2(starts, vals, getDistance)
	distances.fold(
		Ok(0),
		|acc, item| {
			total = acc?
			distance = item?
			Ok(total + distance)
		},
	)
}

check_part1 = |program, expected| {
	actual = part1(program)
	matches = actual == expected
	if !matches {
		dbg "part1(${Str.inspect(program)}): expected ${Str.inspect(expected)}, got ${Str.inspect(actual)}"
	}
	matches
}

expect check_part1("obbvb", Ok(16))
expect check_part1("roygbv", Ok(11))
expect check_part1("vbgyor", Ok(30))

part2 = |input| {
	waypoints = input
		|> Str.trim
		|> Str.to_utf8

	# Each move can cover six steps. Visiting a color costs at least its
	# backward distance from red. Grouping colors in backward order
	# achieves the bound by paying that backward distance only once.
	shortfall = waypoints.fold(
		Ok(0),
		|acc, waypoint| {
			largest = acc?
			distance = getDistance('r', waypoint)?
			loss = 6 - distance
			Ok(if loss > largest { loss } else { largest })
		},
	)?
	Ok(6 * waypoints.len() - shortfall)
}

check_part2 = |program, expected| {
	actual = part2(program)
	matches = actual == expected
	if !matches {
		dbg "part2(${Str.inspect(program)}): expected ${Str.inspect(expected)}, got ${Str.inspect(actual)}"
	}
	matches
}

expect check_part2("vrvbvg", Ok(33))
expect check_part2("groovyyoyo", Ok(55))
expect check_part2("roygbvroygbvroygbv", Ok(103))
