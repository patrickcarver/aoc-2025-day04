defmodule Day04 do
  def part1(file_name) do
    file_name
    |> to_grid()
    |> total_accessible()
  end

  def part2(file_name) do
    file_name
    |> to_grid()
    |> total_accessible_after_removal(0)
  end

  def total_accessible_after_removal(grid, count) do
    accessible_rolls = accessible_rolls(grid)
    current_count = Enum.count(accessible_rolls)

    if current_count == 0 do
      count
    else
      new_grid =
        Enum.reduce(accessible_rolls, grid, fn coords, acc ->
          Map.delete(acc, coords)
        end)

      total_accessible_after_removal(new_grid, count + current_count)
    end
  end

  def accessible_rolls(grid) do
    grid
    |> Enum.filter(fn {coords, _char} -> is_accessible(coords, grid) end)
    |> Enum.map(fn {coords, _char} -> coords end)
  end

  def total_accessible(grid) do
    Enum.reduce(grid, 0, fn {coords, _char}, total ->
      if is_accessible(coords, grid) do
        total + 1
      else
        total
      end
    end)
  end

  def is_accessible(coords, grid) do
    coords
    |> neighbor_count(grid)
    |> then(&(&1 < 4))
  end

  def neighbor_count(coords, grid) do
    coords
    |> neighbor_coords()
    |> Enum.map(fn coord -> Map.get(grid, coord) end)
    |> Enum.reject(&is_nil/1)
    |> Enum.count()
  end

  def neighbor_coords({x, y}) do
    [
      {x - 1, y - 1},
      {x, y - 1},
      {x + 1, y - 1},
      {x - 1, y},
      {x + 1, y},
      {x - 1, y + 1},
      {x, y + 1},
      {x + 1, y + 1}
    ]
  end

  def to_grid(file_name) do
    file_name
    |> File.stream!()
    |> Stream.map(&String.trim_trailing/1)
    |> Stream.map(&String.graphemes/1)
    |> Enum.with_index()
    |> then(fn indexed_lines ->
      for {line, y} <- indexed_lines,
          {char, x} <- Enum.with_index(line),
          char != ".",
          into: %{} do
        {{x, y}, char}
      end
    end)
  end
end
