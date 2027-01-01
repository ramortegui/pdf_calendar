defmodule PdfCalendarWeb.SecurityHeadersTest do
  use PdfCalendarWeb.ConnCase

  test "the calendar page restricts resources and form submissions to this origin", %{conn: conn} do
    conn = get(conn, "/")
    assert [policy] = get_resp_header(conn, "content-security-policy")
    assert policy =~ "default-src 'self'"
    assert policy =~ "form-action 'self'"
    refute policy =~ "unsafe-eval"
    refute policy =~ "unsafe-inline"
  end
end
