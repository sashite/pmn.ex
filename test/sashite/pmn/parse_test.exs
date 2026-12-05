defmodule Sashite.Pmn.ParseTest do
  use ExUnit.Case, async: true

  # ===========================================================================
  # parse/1 — pass move
  # ===========================================================================

  describe "parse/1 pass move" do
    test "exact three dots" do
      assert {:ok, %{form: :pass}} = Sashite.Pmn.parse("...")
    end
  end

  # ===========================================================================
  # parse/1 — move quiet (src-dst)
  # ===========================================================================

  describe "parse/1 move quiet" do
    test "simple move" do
      assert {:ok, %{form: :move_quiet, source: "e2", destination: "e4", actor: nil}} =
               Sashite.Pmn.parse("e2-e4")
    end

    test "with actor transformation" do
      assert {:ok, %{form: :move_quiet, source: "e7", destination: "e8", actor: "Q"}} =
               Sashite.Pmn.parse("e7-e8=Q")
    end

    test "with enhanced actor" do
      assert {:ok, %{form: :move_quiet, source: "c7", destination: "c8", actor: "+R"}} =
               Sashite.Pmn.parse("c7-c8=+R")
    end

    test "with diminished actor" do
      assert {:ok, %{form: :move_quiet, source: "a2", destination: "a1", actor: "-p"}} =
               Sashite.Pmn.parse("a2-a1=-p")
    end

    test "with terminal actor" do
      assert {:ok, %{form: :move_quiet, source: "e7", destination: "e8", actor: "Q^"}} =
               Sashite.Pmn.parse("e7-e8=Q^")
    end

    test "with derived actor" do
      assert {:ok, %{form: :move_quiet, source: "e7", destination: "e8", actor: "Q'"}} =
               Sashite.Pmn.parse("e7-e8=Q'")
    end

    test "double letter file coordinates" do
      assert {:ok, %{form: :move_quiet, source: "aa1", destination: "aa2", actor: nil}} =
               Sashite.Pmn.parse("aa1-aa2")
    end

    test "3D coordinates" do
      assert {:ok, %{form: :move_quiet, source: "a1A", destination: "a2A", actor: nil}} =
               Sashite.Pmn.parse("a1A-a2A")
    end
  end

  # ===========================================================================
  # parse/1 — move capture (src+dst)
  # ===========================================================================

  describe "parse/1 move capture" do
    test "simple capture" do
      assert {:ok,
              %{form: :move_capture, source: "d1", destination: "f3", actor: nil, captured: nil}} =
               Sashite.Pmn.parse("d1+f3")
    end

    test "with actor transformation only" do
      assert {:ok,
              %{form: :move_capture, source: "e7", destination: "e8", actor: "Q", captured: nil}} =
               Sashite.Pmn.parse("e7+e8=Q")
    end

    test "with captured transformation only" do
      assert {:ok,
              %{form: :move_capture, source: "d4", destination: "e5", actor: nil, captured: "P"}} =
               Sashite.Pmn.parse("d4+e5/P")
    end

    test "with both transformations" do
      assert {:ok,
              %{form: :move_capture, source: "b7", destination: "a8", actor: "Q", captured: "R"}} =
               Sashite.Pmn.parse("b7+a8=Q/R")
    end

    test "with enhanced captured" do
      assert {:ok,
              %{form: :move_capture, source: "d4", destination: "e5", actor: nil, captured: "+P"}} =
               Sashite.Pmn.parse("d4+e5/+P")
    end

    test "with derived captured" do
      assert {:ok,
              %{form: :move_capture, source: "d4", destination: "e5", actor: nil, captured: "p'"}} =
               Sashite.Pmn.parse("d4+e5/p'")
    end
  end

  # ===========================================================================
  # parse/1 — move special (src~dst)
  # ===========================================================================

  describe "parse/1 move special" do
    test "castling-like" do
      assert {:ok,
              %{form: :move_special, source: "e1", destination: "g1", actor: nil, captured: nil}} =
               Sashite.Pmn.parse("e1~g1")
    end

    test "with actor transformation" do
      assert {:ok,
              %{form: :move_special, source: "e1", destination: "g1", actor: "K", captured: nil}} =
               Sashite.Pmn.parse("e1~g1=K")
    end

    test "en passant-like with captured transformation" do
      assert {:ok,
              %{form: :move_special, source: "e5", destination: "f6", actor: nil, captured: "p"}} =
               Sashite.Pmn.parse("e5~f6/p")
    end

    test "with both transformations" do
      assert {:ok,
              %{form: :move_special, source: "e5", destination: "f6", actor: "P", captured: "p"}} =
               Sashite.Pmn.parse("e5~f6=P/p")
    end
  end

  # ===========================================================================
  # parse/1 — static capture (+square)
  # ===========================================================================

  describe "parse/1 static capture" do
    test "simple static capture" do
      assert {:ok, %{form: :static_capture, square: "d4", captured: nil}} =
               Sashite.Pmn.parse("+d4")
    end

    test "with captured transformation" do
      assert {:ok, %{form: :static_capture, square: "d4", captured: "p"}} =
               Sashite.Pmn.parse("+d4/p")
    end

    test "with enhanced captured" do
      assert {:ok, %{form: :static_capture, square: "e5", captured: "+P"}} =
               Sashite.Pmn.parse("+e5/+P")
    end

    test "3D coordinate" do
      assert {:ok, %{form: :static_capture, square: "a1A", captured: nil}} =
               Sashite.Pmn.parse("+a1A")
    end
  end

  # ===========================================================================
  # parse/1 — drop quiet ([piece]*dst)
  # ===========================================================================

  describe "parse/1 drop quiet" do
    test "drop with explicit piece" do
      assert {:ok, %{form: :drop_quiet, piece: "P", destination: "e5", actor: nil}} =
               Sashite.Pmn.parse("P*e5")
    end

    test "contextual drop (piece omitted)" do
      assert {:ok, %{form: :drop_quiet, piece: nil, destination: "e5", actor: nil}} =
               Sashite.Pmn.parse("*e5")
    end

    test "drop with actor transformation" do
      assert {:ok, %{form: :drop_quiet, piece: "S", destination: "c3", actor: "+S"}} =
               Sashite.Pmn.parse("S*c3=+S")
    end

    test "drop lowercase piece" do
      assert {:ok, %{form: :drop_quiet, piece: "p", destination: "e5", actor: nil}} =
               Sashite.Pmn.parse("p*e5")
    end

    test "drop with enhanced piece" do
      assert {:ok, %{form: :drop_quiet, piece: "+R", destination: "d1", actor: nil}} =
               Sashite.Pmn.parse("+R*d1")
    end

    test "drop with diminished piece" do
      assert {:ok, %{form: :drop_quiet, piece: "-B", destination: "c4", actor: nil}} =
               Sashite.Pmn.parse("-B*c4")
    end

    test "drop with terminal piece" do
      assert {:ok, %{form: :drop_quiet, piece: "K^", destination: "e1", actor: nil}} =
               Sashite.Pmn.parse("K^*e1")
    end

    test "drop with derived piece" do
      assert {:ok, %{form: :drop_quiet, piece: "P'", destination: "e5", actor: nil}} =
               Sashite.Pmn.parse("P'*e5")
    end

    test "contextual drop with actor transformation" do
      assert {:ok, %{form: :drop_quiet, piece: nil, destination: "d4", actor: "Q"}} =
               Sashite.Pmn.parse("*d4=Q")
    end
  end

  # ===========================================================================
  # parse/1 — drop capture ([piece].dst)
  # ===========================================================================

  describe "parse/1 drop capture" do
    test "drop with capture" do
      assert {:ok,
              %{form: :drop_capture, piece: "L", destination: "b4", actor: nil, captured: nil}} =
               Sashite.Pmn.parse("L.b4")
    end

    test "contextual drop with capture" do
      assert {:ok,
              %{form: :drop_capture, piece: nil, destination: "b4", actor: nil, captured: nil}} =
               Sashite.Pmn.parse(".b4")
    end

    test "with actor transformation" do
      assert {:ok,
              %{form: :drop_capture, piece: "L", destination: "b4", actor: "+L", captured: nil}} =
               Sashite.Pmn.parse("L.b4=+L")
    end

    test "with captured transformation" do
      assert {:ok,
              %{form: :drop_capture, piece: "L", destination: "b4", actor: nil, captured: "p"}} =
               Sashite.Pmn.parse("L.b4/p")
    end

    test "with both transformations" do
      assert {:ok,
              %{form: :drop_capture, piece: "L", destination: "b4", actor: "+L", captured: "p"}} =
               Sashite.Pmn.parse("L.b4=+L/p")
    end
  end

  # ===========================================================================
  # parse/1 — in-place mutation (square=piece)
  # ===========================================================================

  describe "parse/1 in-place mutation" do
    test "simple mutation" do
      assert {:ok, %{form: :in_place_mutation, square: "e4", piece: "+P"}} =
               Sashite.Pmn.parse("e4=+P")
    end

    test "mutation to plain piece" do
      assert {:ok, %{form: :in_place_mutation, square: "e1", piece: "K"}} =
               Sashite.Pmn.parse("e1=K")
    end

    test "mutation to diminished piece" do
      assert {:ok, %{form: :in_place_mutation, square: "d4", piece: "-R"}} =
               Sashite.Pmn.parse("d4=-R")
    end

    test "mutation to terminal piece" do
      assert {:ok, %{form: :in_place_mutation, square: "e1", piece: "K^"}} =
               Sashite.Pmn.parse("e1=K^")
    end

    test "mutation to derived piece" do
      assert {:ok, %{form: :in_place_mutation, square: "e1", piece: "K'"}} =
               Sashite.Pmn.parse("e1=K'")
    end

    test "mutation with full EPIN" do
      assert {:ok, %{form: :in_place_mutation, square: "e1", piece: "+K^'"}} =
               Sashite.Pmn.parse("e1=+K^'")
    end

    test "3D coordinate mutation" do
      assert {:ok, %{form: :in_place_mutation, square: "a1A", piece: "Q"}} =
               Sashite.Pmn.parse("a1A=Q")
    end
  end

  # ===========================================================================
  # parse/1 — error paths: input validation
  # ===========================================================================

  describe "parse/1 input validation errors" do
    test "empty string" do
      assert {:error, :empty_input} = Sashite.Pmn.parse("")
    end

    test "exceeds max string length" do
      long = String.duplicate("a", 26)
      assert {:error, :input_too_long} = Sashite.Pmn.parse(long)
    end

    test "non-string input: nil" do
      assert {:error, :not_a_string} = Sashite.Pmn.parse(nil)
    end

    test "non-string input: integer" do
      assert {:error, :not_a_string} = Sashite.Pmn.parse(42)
    end

    test "non-string input: atom" do
      assert {:error, :not_a_string} = Sashite.Pmn.parse(:e2)
    end

    test "non-string input: list" do
      assert {:error, :not_a_string} = Sashite.Pmn.parse([?e, ?2])
    end
  end

  # ===========================================================================
  # parse/1 — error paths: unrecognized form
  # ===========================================================================

  describe "parse/1 unrecognized form errors" do
    test "single character" do
      assert {:error, :unrecognized_form} = Sashite.Pmn.parse("e")
    end

    test "no operator" do
      assert {:error, :unrecognized_form} = Sashite.Pmn.parse("e2e4")
    end

    test "two dots" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("..")
    end

    test "four dots" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("....")
    end
  end

  # ===========================================================================
  # parse/1 — error paths: invalid CELL tokens
  # ===========================================================================

  describe "parse/1 invalid CELL token errors" do
    test "uppercase source in move" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("A1-e4")
    end

    test "uppercase destination in move" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("e2-A4")
    end

    test "invalid source in capture" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("A1+e4")
    end

    test "invalid destination in special" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("e1~G1")
    end

    test "invalid square in static capture" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("+A4")
    end

    test "invalid destination in drop" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("P*A5")
    end

    test "invalid square in mutation" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("A4=+P")
    end

    test "empty source in move" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("-e4")
    end

    test "empty destination in move" do
      assert {:error, :invalid_cell_token} = Sashite.Pmn.parse("e2-")
    end
  end

  # ===========================================================================
  # parse/1 — error paths: invalid EPIN tokens
  # ===========================================================================

  describe "parse/1 invalid EPIN token errors" do
    test "invalid actor in move" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("e7-e8=invalid")
    end

    test "invalid captured in capture" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("d4+e5/invalid")
    end

    test "invalid piece in mutation" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("e4=invalid")
    end

    test "invalid piece in drop" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("invalid*e5")
    end

    test "invalid captured in static capture" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("+d4/invalid")
    end

    test "empty actor in move" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("e7-e8=")
    end

    test "empty captured in capture" do
      assert {:error, :invalid_epin_token} = Sashite.Pmn.parse("d4+e5/")
    end
  end

  # ===========================================================================
  # parse!/1 — bang variant
  # ===========================================================================

  describe "parse/1 no-op transformation errors" do
    test "drop that transforms the named piece into itself" do
      assert Sashite.Pmn.parse("P*e5=P") == {:error, :no_op_transformation}
      assert Sashite.Pmn.parse("+P^'*e5=+P^'") == {:error, :no_op_transformation}
      assert Sashite.Pmn.parse("L.b4=L") == {:error, :no_op_transformation}
      assert Sashite.Pmn.parse("L.b4=L/p") == {:error, :no_op_transformation}
    end

    test "transformations that cannot be checked without a Position" do
      assert {:ok, _} = Sashite.Pmn.parse("*e5=P")
      assert {:ok, _} = Sashite.Pmn.parse("e7-e8=P")
      assert {:ok, _} = Sashite.Pmn.parse("e4=P")
    end

    test "valid?/1 agrees" do
      refute Sashite.Pmn.valid?("P*e5=P")
      assert Sashite.Pmn.valid?("P*e5=+P")
    end
  end

  describe "parse!/1 bang variant" do
    test "returns map on valid input" do
      assert %{form: :move_quiet} = Sashite.Pmn.parse!("e2-e4")
    end

    test "returns pass move" do
      assert %{form: :pass} = Sashite.Pmn.parse!("...")
    end

    test "raises ArgumentError on empty input" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.parse!("")
      end
    end

    test "raises ArgumentError on invalid CELL" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.parse!("A1-e4")
      end
    end

    test "raises ArgumentError on non-string" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.parse!(nil)
      end
    end
  end
end
