defmodule RaceParser.Types.Activity do
  @moduledoc """
  A complete activity (race, training run, etc)
  Contains GPS points and aggregated metrics.
  """

  alias RaceParser.Types.TrackPoint

  @type sport :: :running | :cycling | :swimming | :other
  @type t :: %__MODULE__{
    name: String.t() | nil,
    sport: sport(),
    started_at: DateTime.t() | nil,
    total_distance: float(),
    total_time: non_neg_integer(),
    moving_time: non_neg_integer(),
    elevation_gain: float(),
    elevation_loss: float(),
    points: [TrackPoint.t()]
  }

  defstruct [
    :name,
    :started_at,
    sport: :running,
    total_distance: 0.0,
    total_time: 0,
    moving_time: 0,
    elevation_gain: 0.0,
    elevation_loss: 0.0,
    points: []
  ]
end
