defmodule SashitePmn do
  @moduledoc """
  Top-level entry point for the sashite_pmn library.

  All functionality is provided by `Sashite.Pmn`. This module exists
  for discoverability and to follow Elixir naming conventions.

  See `Sashite.Pmn` for documentation and examples.
  """

  defdelegate parse(string), to: Sashite.Pmn
  defdelegate parse!(string), to: Sashite.Pmn
  defdelegate format(move), to: Sashite.Pmn
  defdelegate format!(move), to: Sashite.Pmn
  defdelegate valid?(string), to: Sashite.Pmn
  defdelegate canonical?(move), to: Sashite.Pmn
  defdelegate max_string_length(), to: Sashite.Pmn
end
