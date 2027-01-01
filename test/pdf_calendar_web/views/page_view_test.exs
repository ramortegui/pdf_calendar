defmodule PdfCalendarWeb.PageViewTest do
  use ExUnit.Case, async: true

  alias PdfCalendarWeb.PageView

  test "the form offers all months and a 21-year window around the default year" do
    assert Keyword.values(PageView.months()) == Enum.to_list(1..12)
    year = PageView.current_year()
    assert PageView.years() == (year - 10)..(year + 10)
  end
end
