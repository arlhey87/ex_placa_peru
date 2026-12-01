defmodule ExPlacaPeru do
  @moduledoc """
  Placas de rodaje de Perú. Normativa: DS 017-2008-MTC (arts. 9 y 10), DS 021-2024-MTC (formato 3+4 de la
  categoría L), DS 021-2025-MTC y DS 021-2026-MTC (suspensión), RD 006-2026-MTC/18 y RD 0012-2026-MTC/18
  (excepcionales). No existe dígito verificador. Textos en `docs/normativa` y resumen en `docs/NORMATIVA.md`.

  El 1.er carácter de zona es cualquier letra salvo la E (reservada a las placas especiales) y la Ñ.
  Misma lógica y mismos vectores que la lib Node `@arlhey87/placa-peru`.
  """

  # Orden = prioridad: {tipo, regex, grupos, provisional}
  @oficiales [
    {:especial, ~r/^E[A-Z]{2}[0-9]{3,4}$/, nil, false},
    {:menor_2008, ~r/^[A-DF-Z][A-Z][0-9]{4}$/, 2, false},
    # AB1234 encaja como menor_2008 y como serie alfanumérica de liviano (AB1-234): sin guion no se distinguen y gana menor_2008.
    # El art. 9.2 de 2008 habla de letras en el 2.º y 3.er carácter; las series alfanuméricas (A1B-234) circulan y se tratan como oficiales.
    {:liviano_pesado, ~r/^[A-DF-Z][A-Z0-9]{2}[0-9]{3}$/, 3, false},
    # 3+4 de la categoría L: suspendido hasta el 30-11-2026; se deduce vigente desde el 01-12-2026.
    {:menor_nuevo, ~r/^[A-DF-Z][A-Z]{2}[0-9]{4}$/, 3, true},
    # Excepcionales de menores (RD 006-2026-MTC/18): NN-NNXL; el 6.º es una letra de zona y se acepta cualquiera. Prorrogadas hasta el 30-11-2026.
    {:menor_excepcional, ~r/^[0-9]{4}[0-9A-Z][A-Z]$/, 2, true}
  ]

  # Formas de uso extendido que ninguna norma leída respalda; se aceptan por compatibilidad. Solo fuera del modo estricto.
  @tolerados [
    ~r/^[A-Z0-9]{3}[0-9]{3}$/,
    ~r/^[A-Z]{3}[A-Z0-9]{3}$/,
    ~r/^[0-9]{4}[A-Z][0-9]$/,
    ~r/^[A-Z][0-9]{5}$/,
    ~r/^[0-9][A-Z][0-9]{4}$/
  ]

  @doc "Quita espacios, puntos y guiones y pasa a mayúsculas. `nil` da `\"\"`."
  def normalizar(nil), do: ""

  def normalizar(entrada) when is_binary(entrada),
    do: entrada |> String.replace(~r/[\s.\-]/u, "") |> String.upcase()

  @doc "Clasifica una placa: `{:ok, %{placa, tipo, oficial, provisional}}` o `{:error, :formato_invalido}`."
  def clasificar(entrada), do: clasificar(entrada, [])

  def clasificar(entrada, opciones) do
    placa = normalizar(entrada)

    with true <- placa != "",
         {tipo, _, _, prov} <- buscar_oficial(placa) do
      {:ok, %{placa: placa, tipo: tipo, oficial: true, provisional: prov}}
    else
      false -> {:error, :formato_invalido}
      nil -> tolerada(placa, opciones)
    end
  end

  defp buscar_oficial(placa),
    do: Enum.find(@oficiales, fn {_, re, _, _} -> Regex.match?(re, placa) end)

  defp tolerada(placa, opciones) do
    if not Keyword.get(opciones, :estricto, false) and Enum.any?(@tolerados, &Regex.match?(&1, placa)) do
      {:ok, %{placa: placa, tipo: :tolerado, oficial: false, provisional: false}}
    else
      {:error, :formato_invalido}
    end
  end

  def valida?(entrada), do: valida?(entrada, [])
  def valida?(entrada, opciones), do: match?({:ok, _}, clasificar(entrada, opciones))

  @doc "Con guion solo las oficiales; las toleradas son ambiguas (3+3 o 2+4) y se devuelven sin guion."
  def formatear(entrada) do
    with {:ok, %{placa: placa, tipo: tipo, oficial: oficial}} <- clasificar(entrada) do
      if oficial do
        {_, _, grupo, _} = Enum.find(@oficiales, fn {t, _, _, _} -> t == tipo end)
        n = grupo || 3
        {:ok, String.slice(placa, 0, n) <> "-" <> String.slice(placa, n..-1//1)}
      else
        {:ok, placa}
      end
    end
  end
end
