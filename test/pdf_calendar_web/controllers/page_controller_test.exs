defmodule PdfCalendarWeb.PageControllerTest do
  use PdfCalendarWeb.ConnCase

  test "GET / renders the calendar form", %{conn: conn} do
    html = conn |> get("/") |> html_response(200)

    assert html =~ "PdfCalendar"
    assert html =~ ~s(name="pcal[month]")
    assert html =~ ~s(name="pcal[year]")
    assert html =~ "Download"
  end

  test "POST / redisplays the form with errors for invalid dates", %{conn: conn} do
    conn = post(conn, "/", pcal: %{month: "13", year: "0"})
    html = html_response(conn, 200)

    assert html =~ ~s(name="pcal[month]")
    assert html =~ "must be less than 13"
    assert html =~ "must be greater than 0"
    assert get_resp_header(conn, "content-disposition") == []
  end

  @tag :tmp_dir
  test "POST / downloads a PDF for the requested month and year", %{conn: conn, tmp_dir: dir} do
    conn = post(conn, "/", pcal: %{month: "2", year: "2024"})

    assert get_resp_header(conn, "content-type") == ["application/pdf"]
    assert get_resp_header(conn, "content-disposition") == [~s(attachment; filename="2_2024.pdf")]
    pdf = response(conn, 200)
    assert "%PDF-" <> _ = pdf

    path = Path.join(dir, "calendar.pdf")
    on_exit(fn -> File.rm(path) end)
    File.write!(path, pdf)
    args = ["-q", "-dBATCH", "-dNOPAUSE", "-sDEVICE=txtwrite", "-sOutputFile=-", path]
    assert {text, 0} = System.cmd("gs", args)
    assert text =~ ~r/\A\s*February\s+2024\b/
  end
end
