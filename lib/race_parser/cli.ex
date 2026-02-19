defmodule RaceParser.CLI do
  @moduledoc """
  CLI interface for race_parser.

  Usage:
    race_parser analyze <file.fit|file.gpx>
  """

  alias RaceParser.Parsers.{FIT, GPX}
  alias RaceParser.Analyzers.Metrics

  def main(args) do
    case args do
      ["analyze", file] -> analyze(file)
      _ -> usage()
    end
  end

  # --- Commands ---

  defp analyze(file) do
    with {:ok, activity} <- parse_file(file) do
      activity = Metrics.analyze(activity)

      print_header("Activity: #{activity.name || Path.basename(file)}")
      print_row("Sport", "#{activity.sport}")
      print_row("Distance", format_distance(activity.total_distance))
      print_row("Elapsed Time", format_time(activity.total_time))
      print_row("Moving Time", format_time(activity.moving_time))
      print_row("Avg Pace", format_pace(pace_sec_per_km(activity.moving_time, activity.total_distance)))
      print_row("Elevation +", "#{round(activity.elevation_gain)}m")
      print_row("Elevation -", "#{round(activity.elevation_loss)}m")
      print_row("Points", "#{length(activity.points)}")

      if started = activity.started_at do
        print_row("Date", Calendar.strftime(started, "%Y-%m-%d %H:%M"))
      end
    end
  end

  # --- File parsing ---

  defp parse_file(file) do
    case Path.extname(file) |> String.downcase() do
      ".fit" -> FIT.parse(file)
      ".gpx" -> GPX.parse(file)
      ext -> {:error, "Unsupported file format: #{ext}"}
    end
    |> handle_parse_error(file)
  end

  defp handle_parse_error({:ok, _} = result, _file), do: result

  defp handle_parse_error({:error, reason}, file) do
    print_error("Failed to parse #{file}: #{inspect(reason)}")
    System.halt(1)
  end

  # --- Formatting ---

  defp format_time(seconds) when is_number(seconds) do
    hours = div(seconds, 3600)
    minutes = div(rem(seconds, 3600), 60)
    secs = rem(seconds, 60)

    if hours > 0 do
      "#{hours}:#{pad(minutes)}:#{pad(secs)}"
    else
      "#{minutes}:#{pad(secs)}"
    end
  end

  defp format_distance(meters) do
    km = meters / 1000.0
    "#{Float.round(km, 2)} km"
  end

  defp format_pace(sec_per_km) when is_number(sec_per_km) and sec_per_km > 0 do
    min = div(round(sec_per_km), 60)
    sec = rem(round(sec_per_km), 60)
    "#{min}:#{pad(sec)} /km"
  end

  defp format_pace(_), do: "N/A"

  defp pace_sec_per_km(time, distance) when distance > 0, do: time / (distance / 1000.0)
  defp pace_sec_per_km(_, _), do: 0

  defp pad(n), do: n |> Integer.to_string() |> String.pad_leading(2, "0")

  # --- Output ---

  defp print_header(text) do
    IO.puts("")
    IO.puts(IO.ANSI.bright() <> "  #{text}" <> IO.ANSI.reset())
    IO.puts("  " <> String.duplicate("-", String.length(text)))
  end

  defp print_row(label, value) do
    padded_label = String.pad_trailing(label, 16)
    IO.puts("  #{IO.ANSI.faint()}#{padded_label}#{IO.ANSI.reset()} #{value}")
  end

  defp print_error(msg) do
    IO.puts(IO.ANSI.red() <> "  Error: #{msg}" <> IO.ANSI.reset())
  end

  defp usage do
    IO.puts("""

      race_parser - Parse and analyze running activity files

      Usage:
        race_parser analyze <file.fit|file.gpx>

      Commands:
        analyze   Parse a FIT/GPX file and show activity metrics

      Examples:
        race_parser analyze my_run.fit
        race_parser analyze marathon.gpx
    """)
  end
end
