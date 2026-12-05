# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.3.0] - 2026-12-05

### Fixed

- A drop that names its piece and transforms it into that same piece, such
  as `P*e5=P` or `L.b4=L/p`, carries a no-op transformation, which PMN
  §7.4 requires to be rejected: `parse/1` returns
  `{:error, :no_op_transformation}`.
- `format/1` validates every component of the map (CELL coordinates, EPIN
  identifiers, no-op drops), so it never returns a string that `parse/1`
  would reject. It returns `:invalid_cell_token`, `:invalid_epin_token` or
  `:no_op_transformation` where it used to write the components as given.

### Changed

- Requires `sashite_epin` 2.0.
- Requires Elixir 1.16 or later.
- `CHANGELOG.md` is shipped in the Hex package and linked from the
  documentation, which points to the sources of the release.
- Dialyzer keeps its PLT in `priv/plts`, which Git ignores.

[1.3.0]: https://github.com/sashite/pmn.ex/compare/v1.2.0...v1.3.0
