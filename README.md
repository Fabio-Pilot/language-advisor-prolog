<div align="center">

# Language Advisor

**Sistema experto en Prolog que recomienda qué lenguaje de programación aprender y explica su razonamiento.**

![SWI-Prolog](https://img.shields.io/badge/SWI--Prolog-5.10-0284c7)
![React](https://img.shields.io/badge/React-19-38bdf8)
![Tests](https://img.shields.io/badge/tests-36%20passing-34d399)

**[Probar en línea](https://fabio-pilot.github.io/language-advisor-prolog/)**

</div>

---

## Descripción

**Language Advisor** hace cinco preguntas sobre los objetivos y la experiencia del usuario y, a partir de una base de conocimiento de **15 lenguajes**, deduce cuál le conviene aprender.

Toda la lógica está escrita en **Prolog**: los lenguajes son hechos, la recomendación es una regla, y el motor de inferencia es el propio intérprete (unificación y backtracking). Por eso el sistema no solo da una respuesta, sino que también puede **mostrar cómo llegó a ella**.

## Características

- **Recomendación por reglas**: un lenguaje se recomienda si cumple todos los criterios.
- **Ranking de compatibilidad**: cada lenguaje recibe un porcentaje, así siempre hay una sugerencia aunque ninguno encaje perfecto.
- **Explicaciones**: *¿por qué este lenguaje?* y *¿por qué no aquel otro?*, generadas con las mismas reglas que toman la decisión.
- **Árbol de búsqueda**: muestra el recorrido real de Prolog al resolver `?- recommend(X).`
- **Dos interfaces, una sola lógica**: consola de SWI-Prolog y página web en React.
- **Versión en línea sin servidor**: en la página publicada, SWI-Prolog se ejecuta dentro del navegador (WebAssembly) con los mismos archivos `.pl`.
- **36 tests automáticos** con `plunit`.

## Instalación y uso

### Requisitos

- [SWI-Prolog](https://www.swi-prolog.org/) (desarrollado con la versión 5.10.4).
- Node.js **solo** si se quiere modificar la página web; la versión compilada ya está incluida en `web/dist`.

```bash
git clone https://github.com/Fabio-Pilot/language-advisor-prolog.git
cd language-advisor-prolog
```

### Versión web

```bash
swipl server.pl
```

Abrir **http://localhost:8080** en el navegador.

### Versión de consola

```bash
swipl main.pl
```

```prolog
?- start.
```

Después de una consulta también se pueden hacer preguntas directas a Prolog:

```prolog
?- recommend(X).             % lenguajes que cumplen todo (; para ver más)
?- explanation(csharp, R).   % por qué C#
?- drawbacks(cpp, D).        % por qué no C++
?- show_search_tree.         % árbol de búsqueda
```

### Tests

```bash
swipl -g "consult(tests), run_tests" -t halt
```

> En Windows, si `swipl` no está en el PATH, usar la ruta completa:
> `& "C:\Program Files\pl\bin\swipl.exe" main.pl`

## Cómo razona

1. Las respuestas del usuario se guardan como **hechos** en tiempo de ejecución, por ejemplo `answer(goal, games)`.
2. Para cada criterio, una **regla** `matches(Lenguaje, Criterio)` comprueba si el lenguaje cumple esa respuesta.
3. Un lenguaje se **recomienda** si cumple todos los criterios:

```prolog
recommend(Language) :-
    language(Language),                  % genera un candidato
    criteria(Criteria),
    satisfies_all(Language, Criteria).   % lo prueba

satisfies_all(_, []).
satisfies_all(Language, [Criterion | Rest]) :-
    matches(Language, Criterion),
    satisfies_all(Language, Rest).
```

Prolog prueba los candidatos uno por uno: si un criterio falla, **retrocede** (backtracking) y pasa al siguiente lenguaje. El ranking, las explicaciones y el árbol de búsqueda reutilizan las mismas reglas `matches/2`, así que siempre describen el razonamiento real.

## Conceptos de programación declarativa

| Concepto | Dónde se usa |
|---|---|
| Hechos y mundo cerrado | Base de conocimiento de los lenguajes |
| Reglas, conjunción y disyunción | `matches/2`, `recommend/1` |
| Unificación | Emparejar las respuestas con los hechos |
| Backtracking (búsqueda en profundidad) | `?- recommend(X).` y el árbol de búsqueda |
| Recursión sobre listas | `satisfies_all/2`, ordenamiento del ranking |
| `findall/3` | Recolectar recomendaciones, razones y ramas |
| Negación como fallo (`\+`) | "¿Por qué no?" |
| Base de datos dinámica | `assert` / `retractall` de las respuestas |

## Estructura del proyecto

```
language-advisor-prolog/
├── knowledge_base.pl    Hechos sobre los 15 lenguajes
├── rules.pl             Reglas de recomendación
├── scoring.pl           Puntaje de compatibilidad y ranking
├── explanation.pl       "¿Por qué?" y "¿por qué no?"
├── search_tree.pl       Árbol de búsqueda de ?- recommend(X)
├── questions.pl         Las preguntas
├── interface.pl         Entrada por consola
├── main.pl              Versión de consola
├── api.pl               Respuestas JSON de la web (servidor y navegador)
├── server.pl            Versión web (servidor HTTP)
├── tests.pl             Tests automáticos
└── web/                 Página web en React
```

## Autor

**Fabio** ([@Fabio-Pilot](https://github.com/Fabio-Pilot)) — Proyecto final de la asignatura **Programación Declarativa**.
