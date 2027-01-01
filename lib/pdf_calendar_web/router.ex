defmodule PdfCalendarWeb.Router do
  use PdfCalendarWeb, :router

  @csp "default-src 'self'; img-src 'self' data:; object-src 'none'; base-uri 'none'; form-action 'self'"
  if Application.get_env(:pdf_calendar, PdfCalendarWeb.Endpoint)[:code_reloader] do
    # Webpack 4 evaluates development bundles and Phoenix hides the live reload iframe inline.
    @csp @csp <> "; script-src 'self' 'unsafe-eval'; style-src 'self' 'unsafe-inline'"
  end

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_flash
    plug :protect_from_forgery
    plug :put_secure_browser_headers, %{"content-security-policy" => @csp}
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", PdfCalendarWeb do
    pipe_through :browser

    get "/", PageController, :index
    post "/", PageController, :download
  end

  # Other scopes may use custom stacks.
  # scope "/api", PdfCalendarWeb do
  #   pipe_through :api
  # end
end
