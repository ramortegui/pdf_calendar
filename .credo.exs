%{
  configs: [
    %{
      name: "default",
      strict: true,
      files: %{
        included: [
          ".credo.exs",
          ".formatter.exs",
          "*.{ex,exs}",
          "config/",
          "lib/",
          "rel/",
          "test/"
        ]
      }
    }
  ]
}
