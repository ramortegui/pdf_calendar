defmodule PdfCalendar.Pcal do
  @moduledoc """
  Validates calendar dates and renders a monthly PDF with pcal and Ghostscript.
  """
  use Ecto.Schema
  import Ecto.Changeset

  schema "pcal" do
    field(:month, :integer)
    field(:year, :integer)
  end

  def changeset(pcal, params \\ %{}) do
    pcal
    |> cast(params, [:month, :year])
    |> validate_required([:month, :year])
    |> validate_number(:month, greater_than: 0, less_than: 13)
    |> validate_number(:year, greater_than: 0, less_than: 3000)
  end

  @doc "Renders a validated calendar and returns the PDF bytes."
  def generate_pdf!(%__MODULE__{month: month, year: year}) do
    id = Base.url_encode64(:crypto.strong_rand_bytes(16), padding: false)
    dir = Path.join(System.tmp_dir!(), "pdf_calendar-#{id}")
    File.mkdir!(dir)

    try do
      File.chmod!(dir, 0o700)
      postscript = Path.join(dir, "calendar.ps")
      run!("pcal", ["-e", "-o", postscript, Integer.to_string(month), Integer.to_string(year)])

      case run!("ps2pdf", [postscript, "-"]) do
        "%PDF-" <> _ = pdf -> pdf
        _ -> raise "ps2pdf returned an invalid PDF"
      end
    after
      File.rm_rf!(dir)
    end
  end

  defp run!(command, args) do
    case System.cmd(command, args) do
      {output, 0} -> output
      {_, status} -> raise "#{command} exited with status #{status}"
    end
  end
end
