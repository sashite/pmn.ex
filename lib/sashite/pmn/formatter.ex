defmodule Sashite.Pmn.Formatter do
  @moduledoc false

  # Formats move maps into PMN strings.
  #
  # Every component is validated before it is written, so that the output
  # is always a valid PMN string, whoever built the map: squares must be
  # CELL coordinates, pieces EPIN identifiers, and a drop that names its
  # piece must not carry an actor transformation to that same piece.
  #
  # Assembly uses iodata lists to avoid intermediate binary allocations.
  # Each form builds a list of fragments and converts once via
  # IO.iodata_to_binary/1.
  #
  # Time complexity: O(1) — bounded number of map lookups and list cons.
  # Space complexity: O(1) — iodata list of at most 7 elements.

  # ── Public API ────────────────────────────────────────────────────────

  @doc false
  @spec format(map()) :: {:ok, String.t()} | {:error, atom()}
  def format(%{form: :pass}), do: {:ok, "..."}

  def format(%{form: :move_quiet} = move) do
    with {:ok, src} <- cell(move, :source),
         {:ok, dst} <- cell(move, :destination),
         {:ok, actor} <- optional_epin(move, :actor) do
      {:ok, IO.iodata_to_binary([src, "-", dst, suffix("=", actor)])}
    end
  end

  def format(%{form: :move_capture} = move) do
    with {:ok, src} <- cell(move, :source),
         {:ok, dst} <- cell(move, :destination),
         {:ok, actor} <- optional_epin(move, :actor),
         {:ok, captured} <- optional_epin(move, :captured) do
      {:ok, IO.iodata_to_binary([src, "+", dst, suffix("=", actor), suffix("/", captured)])}
    end
  end

  def format(%{form: :move_special} = move) do
    with {:ok, src} <- cell(move, :source),
         {:ok, dst} <- cell(move, :destination),
         {:ok, actor} <- optional_epin(move, :actor),
         {:ok, captured} <- optional_epin(move, :captured) do
      {:ok, IO.iodata_to_binary([src, "~", dst, suffix("=", actor), suffix("/", captured)])}
    end
  end

  def format(%{form: :static_capture} = move) do
    with {:ok, square} <- cell(move, :square),
         {:ok, captured} <- optional_epin(move, :captured) do
      {:ok, IO.iodata_to_binary(["+", square, suffix("/", captured)])}
    end
  end

  def format(%{form: :drop_quiet} = move) do
    with {:ok, piece} <- optional_epin(move, :piece),
         {:ok, dst} <- cell(move, :destination),
         {:ok, actor} <- optional_epin(move, :actor),
         :ok <- check_drop_mutation(piece, actor) do
      {:ok, IO.iodata_to_binary([piece || "", "*", dst, suffix("=", actor)])}
    end
  end

  def format(%{form: :drop_capture} = move) do
    with {:ok, piece} <- optional_epin(move, :piece),
         {:ok, dst} <- cell(move, :destination),
         {:ok, actor} <- optional_epin(move, :actor),
         {:ok, captured} <- optional_epin(move, :captured),
         :ok <- check_drop_mutation(piece, actor) do
      {:ok,
       IO.iodata_to_binary([piece || "", ".", dst, suffix("=", actor), suffix("/", captured)])}
    end
  end

  def format(%{form: :in_place_mutation} = move) do
    with {:ok, square} <- cell(move, :square),
         {:ok, piece} <- epin(move, :piece) do
      {:ok, IO.iodata_to_binary([square, "=", piece])}
    end
  end

  def format(%{form: _}), do: {:error, :invalid_form}
  def format(move) when is_map(move), do: {:error, :invalid_form}
  def format(_), do: {:error, :not_a_map}

  @doc false
  @spec format!(map()) :: String.t()
  def format!(move) do
    case format(move) do
      {:ok, string} -> string
      {:error, reason} -> raise ArgumentError, Atom.to_string(reason)
    end
  end

  # ── Components ───────────────────────────────────────────────────────
  #
  # The actor transformation (=piece) comes before the capture
  # transformation (/piece). A nil or absent piece writes no suffix: the
  # caller, who knows the Position, decides whether an identity changes
  # (§7.4); this formatter can only reject the no-op drops that the string
  # alone reveals.

  defp suffix(_operator, nil), do: []
  defp suffix(operator, piece), do: [operator, piece]

  # A required CELL coordinate.
  defp cell(move, key) do
    with {:ok, value} <- fetch_string(move, key) do
      if Sashite.Cell.valid?(value), do: {:ok, value}, else: {:error, :invalid_cell_token}
    end
  end

  # A required EPIN identifier.
  defp epin(move, key) do
    with {:ok, value} <- fetch_string(move, key) do
      if Sashite.Epin.valid?(value), do: {:ok, value}, else: {:error, :invalid_epin_token}
    end
  end

  # An optional EPIN identifier: absent and nil both mean no component.
  defp optional_epin(move, key) do
    case Map.get(move, key) do
      nil -> {:ok, nil}
      _ -> epin(move, key)
    end
  end

  defp fetch_string(move, key) do
    case Map.fetch(move, key) do
      {:ok, value} when is_binary(value) -> {:ok, value}
      {:ok, _} -> {:error, :invalid_field_value}
      :error -> {:error, :missing_field}
    end
  end

  # §7.4: a drop that names its piece and transforms it into that same
  # piece carries a no-op transformation.
  defp check_drop_mutation(piece, piece) when is_binary(piece),
    do: {:error, :no_op_transformation}

  defp check_drop_mutation(_piece, _actor), do: :ok
end
