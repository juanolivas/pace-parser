defmodule RaceParser.Parsers.GPX do
  @moduledoc """
  Parser for GPX (GPS Exchange Format) files.
  """

  import SweetXml

  alias RaceParser.Types.{Activity, TrackPoint}

  @spec parse(String.t()) :: {:ok, Activity.t()} | {:error, term()}
  def parse(file_path) do
    with {:ok, xml} <- File.read(file_path),
         {:ok, activity} <- parse_xml(xml) do
           {:ok, activity}
         end
  end

  @spec parse_xml(String.t()) :: {:ok, Activity.t()} | {:error, term()}
  def parse_xml(xml) do
    try do
      data = xml
      |> xmap(
        name: ~x"//trk/name/text()"s |> transform_by(&nullable_string/1),
        type: ~x"//trk/type/text()"s |> transform_by(&parse_sport/1),
        points: [
          ~x"//trkpt"l,
          lat: ~x"./@lat"f,
          lon: ~x"./@lon"f,
          elevation: ~x"./ele/text()"s |> transform_by(&safe_float/1),
          time: ~x"./time/text()"s |> transform_by(&parse_datetime/1),
          heart_rate: ~x"./extensions//*[local-name()='hr']/text()"s |> transform_by(&safe_int/1),
          cadence: ~x"./extensions//*[local-name()='cad']/text()"s |> transform_by(&safe_int/1)
        ]
      )

      points = Enum.map(data.points, fn p ->
        %TrackPoint{
          lat: p.lat,
          lon: p.lon,
          elevation: p.elevation,
          timestamp: p.time,
          heart_rate: p.heart_rate,
          cadence: p.cadence
        }
      end)

      activity = %Activity{
        name: data.name,
        sport: data.type,
        started_at: List.first(points) && List.first(points).timestamp,
        points: points
      }

      {:ok, activity}
    rescue
      e -> {:error, e}
    end
  end

  defp parse_datetime(""), do: nil
  defp parse_datetime(str) do
    case DateTime.from_iso8601(str) do
      {:ok, dt, _offset} -> dt
      _ -> nil
    end
  end

  defp parse_sport("running"), do: :running
  defp parse_sport("cycling"), do: :cycling
  defp parse_sport("swimming"), do: :swimming
  defp parse_sport(_), do: :other

  defp nullable_string(""), do: nil
  defp nullable_string(str), do: str

  defp safe_float(""), do: nil
  defp safe_float(str) do
    case Float.parse(str) do
      {n, _} -> n
      :error -> nil
    end
  end

  defp safe_int(""), do: nil
  defp safe_int(str) do
    case Integer.parse(str) do
      {n, _} -> n
      :error -> nil
    end
  end
end
