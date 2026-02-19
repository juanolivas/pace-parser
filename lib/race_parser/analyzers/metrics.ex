defmodule RaceParser.Analyzers.Metrics do
  @moduledoc """
  Calculates activity metrics from GPS points.
  """

  alias RaceParser.Types.Activity
  alias RaceParser.Geo

  # Minimum distance between consecutive points to count as movement (meters).
  # Filters GPS jitter when standing still.
  @min_point_distance 2.0

  # Speed below this (m/s) is considered stopped. ~0.5 km/h.
  @stop_speed 0.15

  @spec analyze(Activity.t()) :: Activity.t()
  def analyze(%Activity{points: points} = activity)  do
    points_with_distance = calculate_distances(points)

    %Activity{
      activity |
      points: points_with_distance,
      total_distance: total_distance(points_with_distance),
      total_time: total_time(points_with_distance),
      moving_time: moving_time(points_with_distance),
      elevation_gain: elevation_gain(points_with_distance),
      elevation_loss: elevation_loss(points_with_distance)
    }
  end

  defp calculate_distances([]), do: []
  defp calculate_distances([first | rest]) do
    first = %{first | distance: 0.0}

    {points, _} = Enum.map_reduce(rest, first, fn point, prev ->
      segment_dist = Geo.haversine(prev, point)

      # Filter GPS jitter: ignore tiny movements that are likely noise
      effective_dist = if segment_dist < @min_point_distance, do: 0.0, else: segment_dist
      dist = prev.distance + effective_dist
      {%{point | distance: dist}, %{point | distance: dist}}
    end)

    [first | points]
  end

  defp total_distance([]), do: 0.0
  defp total_distance(points), do: List.last(points).distance

  defp total_time([]), do: 0
  defp total_time(points) do
    first = List.first(points)
    last = List.last(points)

    case {first.timestamp, last.timestamp} do
      {nil, _} -> 0
      {_, nil} -> 0
      {t1, t2} -> DateTime.diff(t2, t1, :second)
    end
  end

  defp moving_time([]), do: 0
  defp moving_time(points) do
    points
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.reduce(0, fn [p1, p2], acc ->
      case {p1.timestamp, p2.timestamp} do
        {nil, _} -> acc
        {_, nil} -> acc
        {t1, t2} ->
          dt = DateTime.diff(t2, t1, :second)
          dist = p2.distance - p1.distance
          speed = if dt > 0, do: dist / dt, else: 0.0

          if speed > @stop_speed and dt < 30 do
            acc + dt
          else
            acc
          end
      end
    end)
  end

  defp elevation_gain(points) do
    points
    |> smooth_elevation(20)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.reduce(0.0, fn [e1, e2], acc ->
      if e2 > e1, do: acc + (e2 - e1), else: acc
    end)
  end

  defp elevation_loss(points) do
    points
    |> smooth_elevation(20)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.reduce(0.0, fn [e1, e2], acc ->
      if e1 > e2, do: acc + (e1 - e2), else: acc
    end)
  end

  defp smooth_elevation(points, window) do
    elevations = Enum.map(points, & &1.elevation)

    elevations
    |> Enum.with_index()
    |> Enum.map(fn {_ele, i} ->
      start = max(0, i - div(window, 2))
      slice = Enum.slice(elevations, start, window)

      slice
      |> Enum.reject(&is_nil/1)
      |> case do
        [] -> nil
        vals -> Enum.sum(vals) / length(vals)
      end
    end)
  end

end
