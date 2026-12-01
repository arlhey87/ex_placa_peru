# Normativa de la placa de rodaje de Perú

Reglas y ejemplos en los que se basa la librería. Verificado el 2026-12-01 en los textos de `docs/normativa/` (descargados de El Peruano y gob.pe).
Lo marcado como *deducido* no está escrito en la norma. La placa **no tiene dígito verificador**: el único «verificador» que mencionan los textos es el
dispositivo electrónico RFID de la placa holográfica, que no forma parte del número.

## Cronología
| Fecha | Norma | Qué fija |
|---|---|---|
| 19-04-2008 | **DS 017-2008-MTC**, Reglamento de Placa Única Nacional de Rodaje (arts. 9 y 10, Anexos II y III) | Livianos y pesados `ABC-123` (art. 9.2); menores `AB-1234` (art. 9.1); especiales `E` + 2 letras + 3 dígitos (art. 10) |
| 28-05-2021 | **DS 019-2021-MTC** | Modifica el Reglamento, entre otros el Anexo III (2.º y 3.er carácter de las placas especiales) |
| 05-12-2024 | **DS 021-2024-MTC** | Nuevo formato de la categoría L: 7 caracteres `ABC-0123` (art. 9.1) y especiales de menores `EPA-1234` (art. 10) |
| 30-12-2025 | **DS 021-2025-MTC** | Suspende hasta el 30-11-2026 el art. 9.1, el art. 10 y los Anexos I (1.1), II, IV, V y VI |
| 11-02-2026 | **RD 006-2026-MTC/18** (anexo) | Placa excepcional de vehículos menores mientras dure la suspensión: `12-345P` |
| 06-05-2026 | **RD 0012-2026-MTC/18** | Prorroga las especificaciones excepcionales hasta el 30-11-2026 |
| 23-07-2026 | **RD 0018-2026-MTC/18** | Modifica el Anexo III (2.º y 3.er carácter de la placa especial) |
| 28-11-2026 | **DS 021-2026-MTC** | Suspende solo la placa holográfica delantera con RFID del 01-12-2026 al 30-11-2027 y amplía la placa rotativa de 15 a 30 días; **no prorroga la suspensión del art. 9.1**. *Deducido:* el formato de 7 caracteres rige desde el 01-12-2026 |

## Formatos y ejemplos
Regex sobre la placa normalizada (mayúsculas, sin guion ni espacios). La escritura oficial lleva guion.

| Tipo (`tipo`) | Ejemplos | Regex | Origen |
|---|---|---|---|
| `liviano_pesado` | `ABC-123`, `XYZ-999`, `A1B-234` | `^[A-DF-Z][A-Z0-9]{2}[0-9]{3}$` | DS 017-2008 art. 9.2: 1.ª letra de zona (Anexo II), 2.ª y 3.ª letras, 3 dígitos. Las series alfanuméricas (`A1B-234`) no figuran en el texto de 2008, que habla de «letras», pero circulan y se tratan como oficiales |
| `menor_2008` | `AB-1234` | `^[A-DF-Z][A-Z][0-9]{4}$` | DS 017-2008 art. 9.1: 1.ª letra de zona, 2.ª letra, 4 dígitos |
| `menor_nuevo` (provisional) | `ABC-0123`, `XYZ-0001`, `GBC-0123` | `^[A-DF-Z][A-Z]{2}[0-9]{4}$` | DS 021-2024 art. 9.1. Las 3 primeras son letras (sin la Ñ) y los 4 dígitos pueden empezar con cero |
| `menor_excepcional` (provisional) | `12-345P`, `12-34AB`, `12-345E` | `^[0-9]{4}[0-9A-Z][A-Z]$` | RD 006-2026-MTC/18 num. 2.1: caracteres 1 a 4 numéricos, 5.º dígito o letra, 6.º letra de zona |
| `especial` | `EPA-123`, `EEX-123`, `ERM-123`; de menores `EPA-1234` | `^E[A-Z]{2}[0-9]{3,4}$` | DS 017-2008 art. 10 y DS 021-2024 art. 10; 2.º y 3.º según el Anexo III |
| `tolerado` | `ABCDEF`, `ABC01L`, `1BC123`, `123456`, `1234A5`, `1A2345` | ver el código | No respaldado por el texto leído; lo aceptaban sistemas existentes. `estricto` lo rechaza |

- **Primer carácter (zona registral, Anexo II):** cualquier letra salvo la `E` (reservada a las placas especiales) y la `Ñ`. Se aceptan las letras de reserva
  `G`, `J`, `N`, `O`, `Q`, `R` para no rechazar placas reales cuando se habiliten.
- **Letras:** el alfabeto es A–Z sin la `Ñ`. El texto de la norma dice «27 letras con excepción de la Ñ» (son 26).
- **Zonas (Anexo II): el significado de la primera letra depende de cuándo se emitió la placa.** La librería **no** infiere la zona; si la necesitas, ten en cuenta que
  el DS 021-2025-MTC suspendió el Anexo II nuevo hasta el 30-11-2026, así que hasta entonces rigió el de 2008, y que las letras se reutilizan con otro significado:
  - **Anexo II de 2008** (livianos y pesados; las placas ya emitidas lo conservan): `A` Tumbes y Piura; `B` Lambayeque, Cajamarca y Amazonas; `C` San Martín, Loreto y Ucayali
    (se distinguen por la 2.ª letra: A–H, I–Q, R–Z); `D` La Libertad; `F` Áncash; `G` Junín, Huánuco y Pasco; `H`, `I`, `J`, `K` Lima; `L` Cusco, Apurímac y Madre de Dios;
    `M` Ica, Ayacucho y Huancavelica; `N` Arequipa; `O` Moquegua, Tacna y Puno; reserva `P` a `Z`. Para vehículos menores `Loreto` usa `P` y `Ucayali` `Q`. Extraído de un
    texto con errores de codificación: confirma contra El Peruano antes de usarlo.
  - **Anexo II del DS 021-2024-MTC** (rige al terminar la suspensión; se deduce desde el 01-12-2026): `A`, `B`, `C`, `D`, `F` Lima y Callao; `P` Piura; `M`, `K` Chiclayo; `S` Moyobamba;
    `L` Iquitos; `T` Trujillo; `U` Pucallpa; `H` Huaraz; `W` Huancayo; `X` Cusco; `Y` Ica; `V` Arequipa; `Z` Tacna; `I` Ayacucho; reserva `G`, `J`, `N`, `O`, `Q`, `R`.
  En ambos la `E` queda fuera: la norma la reserva a las placas especiales.
- **Especiales, 2.º y 3.º carácter (Anexo III vigente):** exhibición `E` + {X, H, B, I, C, N, A, D, E, F}; rotativa `R` + {I, M, P, T, A, B, C, D, E, F, G}; policial `P` + {L, M, N};
  emergencia `U`; gracia (consular, diplomática, misión internacional, técnico-administrativo) `C`, `D`, `M`, `T`, `A`; temporal `Z`. La librería acepta cualquier par de letras porque
  los códigos de reserva cambian por resolución directorial.
- **Ambigüedad sin guion:** una placa de 6 caracteres puede leerse de dos formas. `AB1234` es `AB-1234` (menor 2008) o `AB1-234` (serie alfanumérica de livianos); `A12345` es
  `A12-345` o `A1-2345`. La librería los clasifica como `menor_2008` y `liviano_pesado` respectivamente y, al quitar el guion al normalizar, no distingue la intención. Si la entrada trae
  guion o espacio, su posición desempata la `categoria` (`C5-4481` es moto, `C54-481` es auto) y `formatear` la respeta; el `tipo` no cambia.
- **Categoría del vehículo:** las placas de vehículos menores (categoría L: motos y mototaxis) son `moto`; las de livianos y pesados son `auto`; la especial de 7 caracteres es `moto` y la de 6 es `auto`.
  Los formatos de 6 caracteres que encajan como moto y como auto a la vez (`A12345`, `1A2345`) quedan `indeterminada`.
- **Convivencia:** los formatos de 6 y de 7 caracteres circulan a la vez; no se restringe por fecha de matrícula.
- **Provisional** quiere decir que su vigencia no está cerrada por la norma: el de 7 caracteres se deduce vigente desde el 01-12-2026 y los excepcionales vencieron el 30-11-2026
  (no se halló prórroga posterior), pero las placas ya entregadas siguen circulando.

## Documentos descargados (`docs/normativa/`)
| Archivo | Fuente |
|---|---|
| `DS-017-2008-MTC.txt` (texto original de 2008, no consolidado; codificación imperfecta) | https://busquedas.elperuano.pe/dispositivo/NL/190945-5 |
| `DS-019-2021-MTC.pdf` / `.txt` | El Peruano, 28-05-2021 |
| `DS-021-2024-MTC.pdf` / `.txt` | https://img.lpderecho.pe/wp-content/uploads/2024/12/Decreto-Supremo-021-2024-MTC-LPDerecho.pdf (copia de El Peruano, 05-12-2024) |
| `DS-021-2025-MTC.txt` | https://busquedas.elperuano.pe/dispositivo/NL/2472617-7 |
| `RD-006-2026-MTC-18-anexo.pdf` / `.txt` | https://www.gob.pe/institucion/mtc/normas-legales/7728442-006-2026-mtc-18 |
| `RD-0012-2026-MTC-18.html` | https://busquedas.elperuano.pe/dispositivo/NL/2512965-1 |
| `RD-0018-2026-MTC-18.html` | https://busquedas.elperuano.pe/dispositivo/NL/2538087-1 |
| `DS-021-2026-MTC.pdf` / `.txt` | https://www.gob.pe/institucion/mtc/normas-legales/8878249-021-2026-mtc |

Los `.txt` se extrajeron de los PDF o del HTML y pueden traer errores. La fuente de verdad es El Peruano.
