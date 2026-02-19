defmodule RaceParser.Geo do
  @moduledoc """
  Shared geographic utility functions.
  Works with any map containing :lat and :lon keys.
  """

  @earth_radius 6_371_000.0

  @spec haversine(%{lat: float, lon: float}, %{lat: float, lon: float}) :: float()
  def haversine(%{lat: lat1, lon: lon1}, %{lat: lat2, lon: lon2}) do
    dlat = deg_to_rad(lat2 - lat1)
    dlon = deg_to_rad(lon2 - lon1)
    lat1_rad = deg_to_rad(lat1)
    lat2_rad = deg_to_rad(lat2)

    a =
      :math.sin(dlat / 2) ** 2 +
        :math.cos(lat1_rad) * :math.cos(lat2_rad) * :math.sin(dlon / 2) ** 2

    c = 2 * :math.atan2(:math.sqrt(a), :math.sqrt(1 - a))

    @earth_radius * c
  end

  @spec deg_to_rad(float()) :: float()
  def deg_to_rad(deg), do: deg * :math.pi() / 180
end
