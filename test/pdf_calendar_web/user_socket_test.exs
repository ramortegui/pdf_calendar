defmodule PdfCalendarWeb.UserSocketTest do
  use PdfCalendarWeb.ChannelCase, async: true

  test "the default socket accepts an anonymous connection" do
    assert {:ok, socket} = connect(PdfCalendarWeb.UserSocket, %{})
    assert is_nil(socket.id)
  end
end
