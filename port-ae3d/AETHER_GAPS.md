# Aether gaps

Changes to Aether itself (the language, `std`, the `ae` tool) that this port
would use. Each one is worked around here for now; when there are enough
they go to Aether as one change. Engine (ae3d) gaps are in ENGINE_GAPS.md.

Each entry: what is missing, what it costs here, the workaround and where
it lives, and what the change in Aether might look like.

## 1. std.spec has no float assertion

`spec.assert_eq` takes `int`, `assert_eq_long` takes `long`, and there is
nothing for `float`. The farm's rules are mostly money, rates and hours, so
a good share of the checks compare floats within a tolerance.

- **Workaround:** `farmtest.assert_near(actual, expected, tolerance, msg)` in
  `tests/lib/farmtest/module.ae`, which calls `spec.fail` with both values.
  Where a check joins a float comparison with others (`near(paid, 300.0,
  0.001) && l.sales == 1`), the suites use `spec.assert_true` with
  `farmtest.near`, which loses the values on failure.
- **In Aether:** `spec.assert_near(actual: float, expected: float, tolerance:
  float, msg: string)` (and a `long`/double twin if `float` is single
  precision), printing `expected E (within T), got A`; perhaps also
  `expect_float(v).to_be_near(e, t)` on the fluent facade.

## 2. A std.spec assertion repeats its case's name

Every assertion takes a message, and inside an `it` the obvious message is
the case's own description, so the suites say each name twice:

    spec.it("150 grain go in") callback { spec.assert_eq(took, 150, "150 grain go in") }

- **Workaround:** none; the name is repeated (the conversion script wrote it).
- **In Aether:** let the message be optional inside an `it` (default: the
  case's description), e.g. `spec.check_eq(took, 150)`, or let `fail` prefix
  the current case's name so a short message such as `"taken"` reads well.
