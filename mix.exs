defmodule GoogleBooks.Mixfile do
  use Mix.Project

  def project do
    [app: :google_books,
     version: "0.1.0",
     elixir: "~> 1.17",
     description: "A simple wrapper for Google Books API",
     package: package(),
     docs: [extras: ["README.md"]],
     deps: deps()]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:meck, "~> 1.2", only: :test},

      {:httpoison, "~> 3.0"},
      {:poison, "~> 5.0 or ~> 6.0"},
    ]
  end

  def package do
    [ name: :google_books,
      files: ["lib", "mix.exs", "README.md", "CHANGELOG.md"],
      maintainers: ["Nithin Bekal"],
      licenses: ["MIT"],
      links: %{"Github" => "https://github.com/nithinbekal/google_books.ex"},
    ]
  end
end
