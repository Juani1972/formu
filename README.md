# formu

Catálogo público de **Eulero** (antes FormulaLab): fórmulas, plantillas, guías y mensajes de error. La app lo descarga
de la rama `main`, así que un cambio aquí llega a los usuarios sin recompilar.

## Cambiar algo

1. Edita el JSON que quieras.
2. Recalcula el manifiesto: `.\herramientas\manifest.ps1` (Windows) o `python3 herramientas/manifest.py`.
3. `git add -A`, `git commit` y `git push`.

Sin el paso 2 la app rechaza el cambio y sigue con la versión que tenía.

| Archivo | Contenido |
|---|---|
| `manifest.json` | Versión, SHA-256 y tamaño de cada archivo (lo escribe el script) |
| `formulas/*.json` | Una materia por archivo. Para añadir otra, crea un archivo nuevo |
| `templates.json` | Plantillas: `kind` es `integral`, `system`, `plot` o `calc`; `{a}` es el hueco del campo `a` |
| `guides/guides.json` | Guías paso a paso: `scope` es `integral`, `system`, `plot`, `calc` o `general` |
| `guides/symbols.json` | Ayuda de cada símbolo |
| `errors_xx.json` | Errores en lenguaje claro; crea `errors_fr.json`, etc. para otros idiomas |
| `about_xx.json` | Para qué sirve cada fórmula, en una frase. Un archivo por idioma; si falta el del móvil, la app no enseña esa frase |

- **`mode`** (plantillas `calc`): `calculate`, `solve`, `derive`, `simplify` o `expand`.
- **Textos:** `{"es": "…", "en": "…"}`. Se pueden añadir los demás idiomas de la app (`fr`, `de`…).
- **`id` de los campos de una fórmula:** una letra, o una letra y un número (`m`, `v0`), igual que en `expression`.
- **Nivel:** `level` dice cuándo se suele estudiar la fórmula: 1 (básico), 2 (13–15 años), 3 (16–17) o 4 (18 o más).
- **Opcionales:** `symbol` en cada campo (la letra que sale en la fórmula, `λ`) y `keywords` en la fórmula (otras palabras para el buscador).
- **`range`** (campo): valores posibles, como intervalo. `[0,1]` de 0 a 1; `(0,)` mayor que 0; `[0,)` 0 o más; `(0,180)` entre 0 y 180 sin llegar. Sin `range` vale cualquiera.
- **`integer`: `true`** (campo): solo números enteros.
- **`solve`: `false`** (campo): no se ofrece despejarlo (por ejemplo, el tiempo de una oscilación, que tiene infinitas soluciones).
- **`conditions`** (fórmula): lo que tienen que cumplir varios datos a la vez. `{"text": "k ≤ n", "expression": "n-k"}` exige que `n-k` sea 0 o más; con `"strict": true`, mayor que 0.
- **`special`** (fórmula): la que se usa cuando algo vale 0. `{"zero": "i", "latex": "M=\\frac{C}{12n}", "expression": "c/(12*n)"}` es la cuota de un préstamo al 0 %.
- **`latex`:** en JSON la barra se escribe doble: `\\frac{a}{b}`.
- **`minAppVersion`** (en el manifiesto): súbelo solo si el catálogo necesita una versión más nueva de la app.
