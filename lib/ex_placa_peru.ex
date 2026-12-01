defmodule ExPlacaPeru do
  @moduledoc """
  Placas de rodaje de Perú. Normativa: DS 017-2008-MTC (arts. 9 y 10), DS 021-2024-MTC (formato 3+4 de la
  categoría L), DS 021-2025-MTC y DS 021-2026-MTC (suspensión), RD 006-2026-MTC/18 y RD 0012-2026-MTC/18
  (excepcionales). No existe dígito verificador. Textos en `docs/normativa` y resumen en `docs/NORMATIVA.md`.

  El 1.er carácter de zona es cualquier letra salvo la E (reservada a las placas especiales) y la Ñ.
  Misma lógica y mismos vectores que la lib Node `@arlhey87/placa-peru`.
  """

  # Orden = prioridad: {tipo, regex, provisional}. Las regex van en funciones, no en atributos de módulo
  # (con OTP 28 una regex compilada no se puede guardar en un atributo).
  defp oficiales do
    [
      {:especial, ~r/^E[A-Z]{2}[0-9]{3,4}$/, false},
      {:menor_2008, ~r/^[A-DF-Z][A-Z][0-9]{4}$/, false},
      # AB1234 encaja como menor_2008 y como serie alfanumérica de liviano (AB1-234): sin guion no se distinguen y gana menor_2008.
      # El art. 9.2 de 2008 habla de letras en el 2.º y 3.er carácter; las series alfanuméricas (A1B-234) circulan y se tratan como oficiales.
      {:liviano_pesado, ~r/^[A-DF-Z][A-Z0-9]{2}[0-9]{3}$/, false},
      # 3+4 de la categoría L: suspendido hasta el 30-11-2026; se deduce vigente desde el 01-12-2026.
      {:menor_nuevo, ~r/^[A-DF-Z][A-Z]{2}[0-9]{4}$/, true},
      # Excepcionales de menores (RD 006-2026-MTC/18): NN-NNXL; el 6.º es una letra de zona y se acepta cualquiera. Prorrogadas hasta el 30-11-2026.
      {:menor_excepcional, ~r/^[0-9]{4}[0-9A-Z][A-Z]$/, true}
    ]
  end

  # Formas de uso extendido que ninguna norma leída respalda; se aceptan por compatibilidad. Solo fuera del modo estricto.
  defp tolerados do
    [
      ~r/^[A-Z0-9]{3}[0-9]{3}$/,
      ~r/^[A-Z]{3}[A-Z0-9]{3}$/,
      ~r/^[0-9]{4}[A-Z][0-9]$/,
      ~r/^[A-Z][0-9]{5}$/,
      ~r/^[0-9][A-Z][0-9]{4}$/
    ]
  end

  # Familias de 6 caracteres para decidir la categoría de un tolerado: si encaja en las dos es indeterminada.
  defp familia_moto do
    [
      ~r/^[0-9]{4}[A-Z]{2}$/,
      ~r/^[A-Z]{2}[0-9]{4}$/,
      ~r/^[0-9]{5}[A-Z]$/,
      ~r/^[0-9]{4}[A-Z][0-9]$/,
      ~r/^[A-Z][0-9]{5}$/,
      ~r/^[0-9][A-Z][0-9]{4}$/
    ]
  end

  defp familia_auto, do: [~r/^[A-Z0-9]{3}[0-9]{3}$/, ~r/^[A-Z]{3}[A-Z0-9]{3}$/]

  @doc "Quita espacios, puntos y guiones y pasa a mayúsculas. `nil` da `\"\"`."
  def normalizar(nil), do: ""

  def normalizar(entrada) when is_binary(entrada),
    do: entrada |> String.replace(~r/[\s.\-]/u, "") |> String.upcase()

  @doc """
  Clasifica una placa: `{:ok, %{placa, tipo, oficial, provisional, categoria}}` o `{:error, :formato_invalido}`.

  `categoria` es `:moto`, `:auto` o `:indeterminada`. En las de 6 caracteres ambiguas la posición del guion de la entrada
  sirve de pista: `C5-4481` es moto (2+4) y `C54-481` es auto (3+3). Opción `estricto: true`: solo formatos oficiales.
  """
  def clasificar(entrada), do: clasificar(entrada, [])

  def clasificar(entrada, opciones) do
    placa = normalizar(entrada)

    with true <- placa != "",
         {:ok, tipo, oficial, provisional} <- tipo_de(placa, opciones) do
      categoria =
        case categoria_de(placa, tipo) do
          :indeterminada -> pista(entrada, placa) || :indeterminada
          otra -> otra
        end

      {:ok, %{placa: placa, tipo: tipo, oficial: oficial, provisional: provisional, categoria: categoria}}
    else
      _ -> {:error, :formato_invalido}
    end
  end

  def valida?(entrada), do: valida?(entrada, [])
  def valida?(entrada, opciones), do: match?({:ok, _}, clasificar(entrada, opciones))

  @doc """
  ¿La categoría de la placa es compatible con la esperada (`:moto` o `:auto`)?
  La indeterminada encaja con cualquiera y, sin categoría esperada (`nil`), siempre encaja.
  """
  def compatible?(_categoria, nil), do: true
  def compatible?(:indeterminada, _esperada), do: true
  def compatible?(categoria, esperada), do: categoria == esperada

  @doc """
  Con guion: 3-4 en las de 7 caracteres; 3-3 en las especiales de 6; en las de 6, 2-4 si la categoría es moto y 3-3 si es auto.
  Una placa tolerada de categoría indeterminada es ambigua y se devuelve sin guion; una oficial indeterminada sale 3-3.
  """
  def formatear(entrada) do
    with {:ok, %{placa: placa, tipo: tipo, categoria: categoria, oficial: oficial}} <- clasificar(entrada) do
      n =
        cond do
          byte_size(placa) == 7 or tipo == :especial -> 3
          categoria == :moto -> 2
          categoria == :auto or oficial -> 3
          true -> nil
        end

      if n do
        {:ok, String.slice(placa, 0, n) <> "-" <> String.slice(placa, n..-1//1)}
      else
        {:ok, placa}
      end
    end
  end

  defp tipo_de(placa, opciones) do
    case Enum.find(oficiales(), fn {_, re, _} -> Regex.match?(re, placa) end) do
      {tipo, _, provisional} ->
        {:ok, tipo, true, provisional}

      nil ->
        if not Keyword.get(opciones, :estricto, false) and Enum.any?(tolerados(), &Regex.match?(&1, placa)),
          do: {:ok, :tolerado, false, false},
          else: :error
    end
  end

  defp categoria_de(placa, :especial), do: if(byte_size(placa) == 7, do: :moto, else: :auto)
  defp categoria_de(_placa, tipo) when tipo in [:menor_2008, :menor_nuevo, :menor_excepcional], do: :moto

  defp categoria_de(placa, :liviano_pesado),
    do: if(Regex.match?(~r/^[0-9]{2}$/, binary_part(placa, 1, 2)), do: :indeterminada, else: :auto)

  defp categoria_de(placa, :tolerado) do
    moto = Enum.any?(familia_moto(), &Regex.match?(&1, placa))
    auto = Enum.any?(familia_auto(), &Regex.match?(&1, placa))

    cond do
      moto and auto -> :indeterminada
      moto -> :moto
      true -> :auto
    end
  end

  # Posición del guion o del espacio de la entrada como pista para las placas de 6 caracteres ambiguas.
  defp pista(entrada, placa) when is_binary(entrada) and byte_size(placa) == 6 do
    case Regex.run(~r/^\s*([A-Za-z0-9]+)[-\s]+([A-Za-z0-9]+)\s*$/, entrada) do
      [_, a, b] when byte_size(a) + byte_size(b) == 6 ->
        case byte_size(a) do
          2 -> :moto
          3 -> :auto
          _ -> nil
        end

      _ ->
        nil
    end
  end

  defp pista(_entrada, _placa), do: nil
end
