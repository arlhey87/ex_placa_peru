defmodule ExPlacaPeru.MixProject do
  use Mix.Project

  def project do
    [
      app: :ex_placa_peru,
      version: "0.2.0",
      elixir: "~> 1.17",
      deps: [
        {:jason, "~> 1.4", only: :test},
        {:ex_doc, "~> 0.26", only: :docs, runtime: false}
      ],
      name: "ExPlacaPeru",
      description: "Normalización, validación y clasificación de placas de rodaje de Perú.",
      package: [
        maintainers: ["Arlhey Herrera Mendoza"],
        licenses: ["MIT"],
        links: %{"GitHub" => "https://github.com/arlhey87/ex_placa_peru"},
        files: ~w(lib mix.exs README.md LICENSE docs/NORMATIVA.md docs/diagrams)
      ]
    ]
  end

  def application, do: []
end
