defmodule RaceParser.GeoTest do
  use ExUnit.Case

  alias RaceParser.Geo

  describe "haversine/2" do
    test "returns 0 for same point" do
      point = %{lat: 31.7619, lon: -106.4850}
      assert Geo.haversine(point, point) == 0.0
    end

    test "calculates known distance between two cities" do
      # El Paso to Las Cruces ~68km
      el_paso = %{lat: 31.7619, lon: -106.4850}
      las_cruces = %{lat: 32.3199, lon: -106.7637}

      distance = Geo.haversine(el_paso, las_cruces)

      assert_in_delta distance, 68_000, 2_000
    end

    test "works with TrackPoint structs" do
      alias RaceParser.Types.TrackPoint

      p1 = %TrackPoint{lat: 31.7619, lon: -106.4850}
      p2 = %TrackPoint{lat: 31.7629, lon: -106.4850}

      assert Geo.haversine(p1, p2) > 0
    end

    test "works with plain maps (Route points)" do
      p1 = %{lat: 31.7619, lon: -106.4850, elevation: 1140.0}
      p2 = %{lat: 31.7629, lon: -106.4850, elevation: 1150.0}

      assert Geo.haversine(p1, p2) > 0
    end

    test "is symmetric" do
      p1 = %{lat: 31.7619, lon: -106.4850}
      p2 = %{lat: 32.3199, lon: -106.7637}

      assert Geo.haversine(p1, p2) == Geo.haversine(p2, p1)
    end
  end

  describe "deg_to_rad/1" do
    test "converts 180 degrees to pi" do
      assert_in_delta Geo.deg_to_rad(180), :math.pi(), 0.0001
    end

    test "converts 0 degrees to 0" do
      assert Geo.deg_to_rad(0) == 0.0
    end
  end
end
