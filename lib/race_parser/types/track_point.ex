defmodule RaceParser.Types.TrackPoint do
  @moduledoc """
  GPS point with time and metric data.
  """

  @type t :: %__MODULE__{
    lat: float(),
    lon: float(),
    elevation: float(),
    timestamp: DateTime.t() | nil,
    heart_rate: non_neg_integer() | nil,
    cadence: non_neg_integer() | nil,
    power: non_neg_integer() | nil,
  }

  @enforce_keys [:lat, :lon]
  defstruct [
    :lat,
    :lon,
    :elevation,
    :timestamp,
    :heart_rate,
    :cadence,
    :power,
    distance: 0.0
  ]
end
