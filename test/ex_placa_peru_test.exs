defmodule ExPlacaPeruTest do
  use ExUnit.Case, async: true

  @v "test/support/vectores.json" |> File.read!() |> Jason.decode!()

  test "normalizar" do
    for [entrada, esperado] <- @v["normalizar"] do
      assert ExPlacaPeru.normalizar(entrada) == esperado
    end
  end

  test "normalizar tolera nil" do
    assert ExPlacaPeru.normalizar(nil) == ""
  end

  for c <- @v["clasificar"] do
    @c c
    test "clasificar #{c["entrada"]}" do
      assert ExPlacaPeru.clasificar(@c["entrada"]) ==
               {:ok,
                %{
                  placa: @c["placa"],
                  tipo: String.to_atom(@c["tipo"]),
                  oficial: @c["oficial"],
                  provisional: @c["provisional"],
                  categoria: String.to_atom(@c["categoria"])
                }}

      assert ExPlacaPeru.formatear(@c["entrada"]) == {:ok, @c["formato"]}
    end
  end

  test "invalidas" do
    for e <- @v["invalidas"] do
      assert ExPlacaPeru.clasificar(e) == {:error, :formato_invalido}, inspect(e)
      refute ExPlacaPeru.valida?(e), inspect(e)
      assert ExPlacaPeru.formatear(e) == {:error, :formato_invalido}, inspect(e)
    end
  end

  test "modo estricto solo admite formatos oficiales" do
    for e <- @v["estrictoInvalidas"], do: refute(ExPlacaPeru.valida?(e, estricto: true), e)
    for e <- @v["estrictoValidas"], do: assert(ExPlacaPeru.valida?(e, estricto: true), e)
  end

  test "sin estricto, los tolerados son validos" do
    for e <- @v["estrictoInvalidas"], do: assert(ExPlacaPeru.valida?(e), e)
  end

  test "compatible?: la indeterminada encaja con cualquiera y sin esperada siempre encaja" do
    for [placa, esperada, ok] <- @v["compatibles"] do
      esperada = esperada && String.to_atom(esperada)
      assert ExPlacaPeru.compatible?(String.to_atom(placa), esperada) == ok, "#{placa} vs #{esperada}"
    end
  end
end
