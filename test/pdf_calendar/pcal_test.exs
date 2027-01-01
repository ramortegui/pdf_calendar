defmodule PdfCalendar.PcalTest do
  use ExUnit.Case, async: true

  alias PdfCalendar.Pcal

  test "casts form values and accepts both ends of the month and year ranges" do
    for {month, year} <- [{1, 1}, {12, 2999}] do
      params = %{"month" => to_string(month), "year" => to_string(year)}
      changeset = Pcal.changeset(%Pcal{}, params)

      assert changeset.valid?
      assert changeset.changes == %{month: month, year: year}
    end
  end

  test "rejects months outside 1 through 12" do
    for month <- ["0", "13"] do
      changeset = Pcal.changeset(%Pcal{}, %{month: month, year: "2024"})
      refute changeset.valid?
      assert Keyword.keys(changeset.errors) == [:month]
    end
  end

  test "rejects years outside 1 through 2999" do
    for year <- ["0", "3000"] do
      changeset = Pcal.changeset(%Pcal{}, %{month: "2", year: year})
      refute changeset.valid?
      assert Keyword.keys(changeset.errors) == [:year]
    end
  end

  test "requires both fields and rejects non-integer input" do
    for params <- [%{}, %{month: "", year: ""}, %{month: "May", year: "2024.5"}] do
      changeset = Pcal.changeset(%Pcal{}, params)
      refute changeset.valid?
      assert changeset.errors[:month]
      assert changeset.errors[:year]
    end
  end
end
