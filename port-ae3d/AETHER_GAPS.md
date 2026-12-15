# Aether gaps

Changes to Aether itself (the language, `std`, the `ae` tool) that this port
would use. Each one is worked around here for now; when there are enough
they go to Aether as one change. Engine (ae3d) gaps are in ENGINE_GAPS.md.

Each entry: what is missing, what it costs here, the workaround and where
it lives, and what the change in Aether might look like.

## 1. std.spec has no float assertion (done in v0.989.0)

`spec.assert_eq` took `int`, `assert_eq_long` `long`, and there was nothing
for `float`; the farm's rules are mostly money, rates and hours. The port
carried `farmtest.assert_near` in `tests/lib/farmtest`, and checks that joined
a float with others (`near(paid, 300.0, 0.001) && l.sales == 1`) lost the
values on failure.

- **In Aether v0.989.0:** `spec.assert_near(actual, expected, tolerance)`,
  failing with `expected E (within T), got A`. The suites use it; each joined
  check is now an `assert_near` plus a separate assertion, in the original
  order. `tests/lib/farmtest` is gone.

## 2. A std.spec assertion repeated its case's name (done in v0.989.0)

Every assertion took a message, and inside an `it` the obvious message is the
case's own description, so the suites said each name twice.

- **In Aether v0.989.0:** the message is optional; left out, a failure names
  the running case. The suites leave it out where it only repeated the name,
  and keep it where it says something more (`"steer with D down"`).
