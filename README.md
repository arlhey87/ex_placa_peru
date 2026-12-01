# ExPlacaPeru

Normalización, validación y clasificación de placas de rodaje de **Perú**. Equivalente a `ex_ppu_chilena_dv`, pero **sin dígito verificador**: la norma no lo define.
Sin dependencias. Misma lógica y vectores que la lib Node `@arlhey87/placa-peru`.

## Instalación
Requisitos: Elixir 1.17 o superior (probado en 1.17, 1.18 y 1.20), sin dependencias en tiempo de ejecución. Todavía no está en Hex: se instala desde GitHub.

1. Añade la dependencia en `mix.exs`:

   ```elixir
   def deps do
     [
       {:ex_placa_peru, github: "arlhey87/ex_placa_peru", tag: "0.2.0"}
     ]
   end
   ```

2. Descárgala: `mix deps.get`

## Uso
```elixir
ExPlacaPeru.normalizar(" abc-0123 ")           #=> "ABC0123"
ExPlacaPeru.clasificar("ABC-0123")             #=> {:ok, %{placa: "ABC0123", tipo: :menor_nuevo, oficial: true, provisional: true, categoria: :moto}}
ExPlacaPeru.clasificar("xx")                   #=> {:error, :formato_invalido}
ExPlacaPeru.valida?("ABCDEF")                  #=> true  (tolerada)
ExPlacaPeru.valida?("ABCDEF", estricto: true)  #=> false (solo formatos oficiales)
ExPlacaPeru.clasificar("C5-4481")              #=> {:ok, %{... categoria: :moto}}  (la posición del guion desempata)
ExPlacaPeru.compatible?(:auto, :moto)          #=> false (:indeterminada encaja con cualquiera)
ExPlacaPeru.formatear("12345P")                #=> {:ok, "12-345P"}
```

| Función | Devuelve |
|---|---|
| `normalizar/1` | Cadena en mayúsculas sin espacios, puntos ni guiones (`""` si es `nil`) |
| `clasificar/1,2` | `{:ok, %{placa, tipo, oficial, provisional, categoria}}` o `{:error, :formato_invalido}`; opción `estricto: true` |
| `valida?/1,2` | `true` o `false` |
| `compatible?/2` | `true` si la categoría de la placa encaja con la esperada (`:moto` o `:auto`); con `nil` siempre `true` |
| `formatear/1` | `{:ok, placa_con_guion}` (2-4 moto, 3-3 auto, 3-4 de 7 caracteres; sin guion si es ambigua) o `{:error, :formato_invalido}` |

Ejemplo en un controlador de Phoenix:

```elixir
def show(conn, %{"placa" => placa}) do
  case ExPlacaPeru.clasificar(placa) do
    {:ok, info} -> json(conn, Map.put(info, :valida, true))
    {:error, _} -> conn |> put_status(:unprocessable_entity) |> json(%{valida: false})
  end
end
```

## Categoría del vehículo (moto o auto)
`clasificar` devuelve también `categoria`, útil cuando el sistema distingue motos de autos:

| `categoria` | Cuándo |
|---|---|
| `moto` | `menor_2008`, `menor_nuevo`, `menor_excepcional`, la especial de 7 caracteres y los tolerados que solo encajan como moto (`1234A5`) |
| `auto` | `liviano_pesado`, la especial de 6 caracteres y los tolerados que solo encajan como auto (`ABCDEF`) |
| `indeterminada` | La placa de 6 caracteres encaja como las dos (`A12345`, `1A2345`) y la entrada no trae guion |

Si la entrada trae guion o espacio, su posición desempata las de 6 caracteres: `C5-4481` es moto (2+4) y `C54-481` es auto (3+3). `formatear` usa la misma pista.
Para comprobar la categoría esperada hay una función de compatibilidad: la `indeterminada` encaja con cualquiera.

## Arquitectura
Cómo se clasifica una placa (arriba) y cómo encajan los componentes (abajo). Los SVG están en [`docs/diagrams/`](docs/diagrams/) y se adaptan al tema claro u oscuro.

![Flujo de clasificación](docs/diagrams/arquitectura.svg)

![Componentes](docs/diagrams/componentes.svg)

## Formatos reconocidos
| Tipo | Ejemplos | Norma |
|---|---|---|
| `liviano_pesado` | `ABC-123`, `A1B-234` | DS 017-2008-MTC art. 9.2 (la serie alfanumérica no figura en el texto, pero circula) |
| `menor_2008` | `AB-1234` | DS 017-2008-MTC art. 9.1 |
| `menor_nuevo` (provisional) | `ABC-0123`, `XYZ-0001` | DS 021-2024-MTC art. 9.1 (categoría L, 7 caracteres) |
| `menor_excepcional` (provisional) | `12-345P`, `12-34AB` | RD 006-2026-MTC/18 |
| `especial` | `EPA-123`, `EEX-123`, `EPA-1234` | DS 017-2008-MTC art. 10 y DS 021-2024-MTC art. 10 |
| `tolerado` | `ABCDEF`, `ABC01L`, `123456`, `1234A5` | sin respaldo en el texto leído; `estricto` lo rechaza |

`formatear` pone guion según la categoría (2-4 moto, 3-3 auto, 3-4 de 7 caracteres); si es ambigua sale sin guion. El primer carácter de zona es cualquier letra salvo `E` y `Ñ`; los 4 dígitos
del formato nuevo pueden empezar con cero. **Cronología de las normas, regex, zonas y documentos descargados: [`docs/NORMATIVA.md`](docs/NORMATIVA.md).**

**Provisional** significa que la norma no cierra su vigencia: el formato de 7 caracteres se deduce vigente desde el 2026-12-01 y los excepcionales vencieron el 2026-11-30,
pero las placas ya entregadas siguen circulando.

## Pruebas
```bash
mix test
```
Los casos están en `test/support/vectores.json` y son los mismos de `placa-peru`.

## Licencia
[MIT](LICENSE): uso, copia, modificación y distribución libres, también en software comercial, conservando el aviso de copyright. Se ofrece «tal cual», sin garantía.
Los documentos de `docs/normativa/` son textos de normas legales peruanas, de acceso público en El Peruano y gob.pe; se incluyen como referencia y no forman parte de la licencia.
