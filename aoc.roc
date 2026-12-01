app [main!] {
	cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	roc: "0.1.0",
}

import cli.Stdout
import cli.Stdin
import cli.Env
import cli.OsStr
import cli.Path
import cli.Cmd

# ENTRY POINT

main! : List(OsStr) => Try({}, _)
main! = |args| {
	selection = match args {
		[] => select!()
		[year] => {
			day = prompt!("Day", "1")?

			Ok({
				year: OsStr.display(year),
				day,
				refresh: False,
			})
		}
		[year, day] => Ok({
			year: OsStr.display(year),
			day: OsStr.display(day),
			refresh: False,
		})
		[year, day, flag] => Ok({
			year: OsStr.display(year),
			day: OsStr.display(day),
			refresh: OsStr.display(flag) == "--refresh",
		})
		_ => Err(InvalidArguments)
	}?

	year = U64.from_str(selection.year)?
	day = U64.from_str(selection.day)?

	if year < 2015 or day < 1 or day > 25 {
		Err(InvalidDate)
	} else {
		initialise!(year, day, selection.refresh)
	}
}

# INTERACTIVE SELECTOR

select! = || {
	Stdout.line!("")?
	Stdout.line!("Advent of Code")?
	Stdout.line!("==============")?
	Stdout.line!("")?

	year = prompt!("Year", "2026")?
	day = prompt!("Day", "1")?

	Ok({
		year,
		day,
		refresh: False,
	})
}

prompt! = |label, fallback| {
	Stdout.line!("${label} [${fallback}]:")?

	value = Stdin.line!()?

	Ok(
		if value == "" {
			fallback
		} else {
			value
		},
	)
}

# INITIALISE PUZZLE

initialise! = |year, day, refresh| {
	y = year.to_str()
	d = day.to_str()

	padded = if day < 10 {
		"0${d}"
	} else {
		d
	}

	directory = "${y}/day${padded}"
	base_url = "https://adventofcode.com/${y}/day/${d}"

	Path.create_all!(Path.utf8(directory))?

	Stdout.line!("")?
	Stdout.line!("Initialising ${directory}")?
	Stdout.line!("")?

	download_input!(
		"${base_url}/input",
		"${directory}/input.txt",
	)?

	download_puzzle!(
		base_url,
		"${directory}/README.md",
		refresh,
	)?

	write_if_missing!(
		"${directory}/example.txt",
		"",
	)?

	write_if_missing!(
		"${directory}/main.roc",
		solution_template,
	)?

	Stdout.line!("")?
	Stdout.line!("Ready!")?
	Stdout.line!("")?
	Stdout.line!("  cd ${directory}")?
	Stdout.line!("  roc test main.roc")?
	Stdout.line!("  roc main.roc")?

	Ok({})
}

# DOWNLOAD INPUT

download_input! = |url, filename| {
	path = Path.utf8(filename)

	if Path.exists!(path)? {
		Stdout.line!("Skipped ${filename}")
	} else {
		body = fetch!(url)?

		Path.write_utf8!(path, body)?
		Stdout.line!("Downloaded ${filename}")
	}
}

# DOWNLOAD AND CONVERT PUZZLE

download_puzzle! = |url, filename, refresh| {
	path = Path.utf8(filename)
	exists = Path.exists!(path)?

	if exists and refresh == False {
		Stdout.line!("Skipped ${filename}")
	} else {
		html = fetch!(url)?

		articles = extract_articles(html)

		if articles == "" {
			Err(NoPuzzleDescription)
		} else {
			markdown = Cmd.new("pandoc")
				.args([
					"--from=html",
					"--to=gfm",
					"--wrap=none",
				])
				.stdin(Bytes(Str.to_utf8(articles)))
				.capture!()?

			Path.write_utf8!(path, markdown)?
			Stdout.line!("Downloaded ${filename}")
		}
	}
}

# EXTRACT PUZZLE ARTICLES

extract_articles = |html| {
	articles = html
		.split_on("<article class=\"day-desc\">")
		.drop_first(1)
		.map(
			|section| {
				match section.split_on("</article>").first() {
					Ok(article) => article
					Err(_) => ""
				}
			},
		)

	Str.join_with(articles, "\n\n")
}

# HTTP REQUEST

fetch! = |url| {
	session = Env.var_str!("AOC_SESSION")?
	contact = Env.var_str!("AOC_CONTACT")?

	Cmd.new("curl")
		.args([
			"--fail",
			"--silent",
			"--show-error",
			"--max-time",
			"30",
			"--header",
			"@-",
			"--user-agent",
			"roc-aoc (${contact})",
			OsStr.utf8(url),
		])
		.stdin(Bytes(Str.to_utf8("Cookie: session=${session}\n")))
		.capture!()
}

# FILE UTILITIES

write_if_missing! = |filename, content| {
	path = Path.utf8(filename)

	if Path.exists!(path)? {
		Stdout.line!("Skipped ${filename}")
	} else {
		Path.write_utf8!(path, content)?
		Stdout.line!("Created ${filename}")
	}
}

# SOLUTION TEMPLATE

solution_template =
	\\app [main!] {
	\\    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst",
	\\    roc: "0.1.0",
	\\}
	\\
	\\import cli.Stdout
	\\import cli.Path
	\\
	\\main! = |args| {
	\\    filename = match args {
	\\        [_] => "example.txt"
	\\        _ => "input.txt"
	\\    }
	\\
	\\    input = Path.read_utf8!(
	\\        Path.utf8(filename),
	\\    )?
	\\
	\\    parsed = parse(input)
	\\
	\\    result1 = part1(parsed)
	\\    result2 = part2(parsed)
	\\
	\\    Stdout.line!(
	\\        "Part 1: \${result1.to_str()}",
	\\    )?
	\\
	\\    Stdout.line!(
	\\        "Part 2: \${result2.to_str()}",
	\\    )?
	\\
	\\    Ok({})
	\\}
	\\
	\\parse = |input| {
	\\    input
	\\}
	\\
	\\part1 = |_input| {
	\\    0
	\\}
	\\
	\\part2 = |_input| {
	\\    0
	\\}
	\\
	\\expect part1(parse("")) == 0
	\\
	\\expect part2(parse("")) == 0

# TESTS

expect extract_articles(
	"<article class=\"day-desc\">Hello</article>",
) == "Hello"

expect extract_articles(
	"<article class=\"day-desc\">One</article><article class=\"day-desc\">Two</article>",
) == "One\n\nTwo"
