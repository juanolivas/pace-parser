defmodule RaceParser.Parsers.FIT do
  @moduledoc """
  Parser for FIT (Flexible and Iteroperable Data Tranfer) files.
  """

  alias ExtFit.Record.FitData
  alias RaceParser.Types.{Activity, TrackPoint}

  @spec parse(String.t()) :: {:ok, Activity.t()} | {:error, term()}
  def parse(file_path) do
    with {:ok, binary} <- File.read(file_path),
    {:ok, records} <- ExtFit.Decode.decode(binary) do
      {:ok, build_activity(records)}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  defp build_activity(records) do
    session = find_session(records)
    points = build_points(records)

    %Activity{
      name: nil,
      sport: parse_sport(get_field_label(session, :sport)),
      started_at: get_field(session, :start_time),
      points: points
    }
  end

  defp build_points(records) do
    records
    |> Enum.filter(&record_message?/1)
    |> Enum.filter(&has_position?/1)
    |> Enum.map(&record_to_point/1)
  end

  defp record_to_point(record) do
    %TrackPoint{
      lat: get_field(record, :position_lat),
      lon: get_field(record, :position_long),
      elevation: get_field(record, :enhanced_altitude) || get_field(record, :altitude),
      timestamp: get_field(record, :timestamp),
      heart_rate: get_field(record, :heart_rate),
      cadence: get_field(record, :cadence),
      power: get_field(record, :power)
    }
  end

  defp find_session(records) do
    Enum.find(records, fn
      %FitData{def_mesg: %{mesg_type: %{name: :session}}} -> true
      _ -> false
    end)
  end

  defp record_message?(%FitData{def_mesg: %{mesg_type: %{name: :record}}}), do: true
  defp record_message?(_), do: false

  defp has_position?(record) do
    get_field(record, :position_lat) != nil and get_field(record, :position_long) != nil
  end

  defp get_field(nil, _name), do: nil
  defp get_field(%FitData{fields: fields}, name) do
    case Enum.find(fields, fn f -> f.field && f.field.name == name end) do
      nil -> nil
      field_data -> field_data.value
    end
  end

  defp get_field_label(nil, _name), do: nil
  defp get_field_label(%FitData{fields: fields}, name) do
    case Enum.find(fields, fn f -> f.field && f.field.name == name end) do
      nil -> nil
      field_data -> field_data.value_label
    end
  end

  defp parse_sport("running"), do: :running
  defp parse_sport("cycling"), do: :cycling
  defp parse_sport("swimming"), do: :swimming
  defp parse_sport(_), do: :other
end
