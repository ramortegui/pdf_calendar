defmodule PdfCalendarWeb.PageControllerTest do
  use PdfCalendarWeb.ConnCase

  test "GET / renders the calendar form", %{conn: conn} do
    html = conn |> get("/") |> html_response(200)

    assert html =~ "PdfCalendar"
    assert html =~ ~s(name="pcal[month]")
    assert html =~ ~s(name="pcal[year]")
    assert html =~ "Download"
  end

  test "POST / redisplays the form with errors for invalid dates" do
    conn = post_calendar(%{month: "13", year: "0"})
    html = html_response(conn, 200)

    assert html =~ ~s(name="pcal[month]")
    assert html =~ "must be less than 13"
    assert html =~ "must be greater than 0"
    assert get_resp_header(conn, "content-disposition") == []
  end

  test "POST / downloads a PDF for the requested month and year" do
    conn = post_calendar(%{month: "2", year: "2024"})

    assert get_resp_header(conn, "content-type") == ["application/pdf"]
    assert get_resp_header(conn, "content-disposition") == [~s(attachment; filename="2_2024.pdf")]
    assert "%PDF-" <> _ = response(conn, 200)

    {_, %{download_path: path}} = conn.adapter
    args = ["-q", "-dBATCH", "-dNOPAUSE", "-sDEVICE=txtwrite", "-sOutputFile=-", path]
    assert {text, 0} = System.cmd("gs", args)
    assert text =~ ~r/\A\s*February\s+2024\b/
  end

  # Plug's test adapter returns the file contents but discards the path. Keep
  # this request's path for inspection and cleanup without scanning /tmp.
  defmodule DownloadAdapter do
    @moduledoc false
    alias Plug.Adapters.Test.Conn

    defdelegate send_resp(state, status, headers, body), to: Conn

    def send_file(state, status, headers, path, offset, length) do
      if path =~ ~r|\A/tmp/[a-zA-Z0-9_-]{64}\.pdf\z| do
        ExUnit.Callbacks.on_exit(fn -> File.rm!(path) end)
      end

      {:ok, body, state} = Conn.send_file(state, status, headers, path, offset, length)
      {:ok, body, Map.put(state, :download_path, path)}
    end
  end

  defp post_calendar(params) do
    conn = build_conn(:post, "/", pcal: params)
    {Plug.Adapters.Test.Conn, state} = conn.adapter
    @endpoint.call(%{conn | adapter: {DownloadAdapter, state}}, @endpoint.init([]))
  end
end
