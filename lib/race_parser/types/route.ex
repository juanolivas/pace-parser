defmodule RaceParser.Types.Route do
  @moduledoc """
  A route without timing data.
  Used as target for time predictions
  """

  @type point :: %{
    lat: float(),
    lon: float(),
    elevation: float() | nil
  }

  @type t :: %__MODULE__{
    name: String.t() | nil,
    total_distance: float(),
    elevation_gain: float(),
    elevation_loss: float(),
    points: [point()]
  }

  defstruct [
    :name,
    total_distance: 0.0,
    elevation_gain: 0.0,
    elevation_loss: 0.0,
    points: []
  ]
end
