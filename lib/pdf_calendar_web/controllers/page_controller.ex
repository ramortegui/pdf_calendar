defmodule PdfCalendarWeb.PageController do
  use PdfCalendarWeb, :controller

  alias PdfCalendar.Pcal

  def index(conn, _params) do
    changeset = Pcal.changeset(pdf_calendar_struct())
    render(conn, "index.html", changeset: changeset)
  end

  def download(conn, params) do
    changeset = Pcal.changeset(%Pcal{}, Map.get(params, "pcal", %{}))

    case Ecto.Changeset.apply_action(changeset, :download) do
      {:ok, calendar} ->
        pdf = Pcal.generate_pdf!(calendar)
        send_download(conn, {:binary, pdf}, filename: "#{calendar.month}_#{calendar.year}.pdf")

      {:error, changeset} ->
        render(conn, "index.html", changeset: changeset)
    end
  end

  defp pdf_calendar_struct do
    date = DateTime.utc_now()

    %Pcal{
      month: date.month,
      year: date.year
    }
  end
end
