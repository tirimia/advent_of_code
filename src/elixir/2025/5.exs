defmodule Solver do
  def in_range(id, {lower, upper}) do
    lower <= id and id <= upper
  end

  def range_width({lower, upper}) do
    upper - lower + 1
  end

  def compress(ranges) do
    ranges
    |> Enum.sort()
    |> merge()
  end

  defp merge([{start1, end1}, {start2, end2} | rest]) when start2 <= end1 + 1 do
    merge([{start1, max(end1, end2)} | rest])
  end

  defp merge([r1 | rest]) do
    [r1 | merge(rest)]
  end

  defp merge([]), do: []

  def part1({ranges, ids}) do
    ids
    |> Enum.filter(fn id -> Enum.any?(ranges, &in_range(id, &1)) end)
    |> length()
  end

  def part2({ranges, _ids}) do
    ranges
    |> compress()
    |> Enum.map(&range_width/1)
    |> Enum.sum()
  end

  def parse(txt) do
    [raw_ranges, raw_ids] = String.split(txt, "\n\n", parts: 2)

    ranges =
      raw_ranges
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [lower, upper] = String.split(line, "-")
        {String.to_integer(lower), String.to_integer(upper)}
      end)

    ids =
      raw_ids
      |> String.split("\n", trim: true)
      |> Enum.map(&String.to_integer/1)

    {ranges, ids}
  end
end

run = fn ->
  test_path = "../../../inputs/2025/05/test"
  puzzle_path = "../../../inputs/2025/05/puzzle"

  read_file = fn path ->
    case File.read(path) do
      {:ok, content} ->
        content

      {:error, _} ->
        IO.puts("Could not read file: #{path}")
        System.halt(1)
    end
  end

  test_content = read_file.(test_path)
  puzzle_content = read_file.(puzzle_path)

  test_puzzle = Solver.parse(test_content)
  actual_puzzle = Solver.parse(puzzle_content)

  IO.puts("Test part1: #{Solver.part1(test_puzzle)}")
  IO.puts("Actual part1: #{Solver.part1(actual_puzzle)}")
  IO.puts("Test part2: #{Solver.part2(test_puzzle)}")
  IO.puts("Actual part2: #{Solver.part2(actual_puzzle)}")
end

run.()
