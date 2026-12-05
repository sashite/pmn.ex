defmodule Sashite.Pmn.FormatTest do
  use ExUnit.Case, async: true

  # ===========================================================================
  # format/1 — pass move
  # ===========================================================================

  describe "format/1 pass move" do
    test "formats pass" do
      assert {:ok, "..."} = Sashite.Pmn.format(%{form: :pass})
    end
  end

  # ===========================================================================
  # format/1 — move quiet (src-dst)
  # ===========================================================================

  describe "format/1 move quiet" do
    test "simple move" do
      assert {:ok, "e2-e4"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "e2",
                 destination: "e4",
                 actor: nil
               })
    end

    test "with actor transformation" do
      assert {:ok, "e7-e8=Q"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "e7",
                 destination: "e8",
                 actor: "Q"
               })
    end

    test "with enhanced actor" do
      assert {:ok, "c7-c8=+R"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "c7",
                 destination: "c8",
                 actor: "+R"
               })
    end

    test "with diminished actor" do
      assert {:ok, "a2-a1=-p"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "a2",
                 destination: "a1",
                 actor: "-p"
               })
    end

    test "with terminal actor" do
      assert {:ok, "e7-e8=Q^"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "e7",
                 destination: "e8",
                 actor: "Q^"
               })
    end

    test "with derived actor" do
      assert {:ok, "e7-e8=Q'"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "e7",
                 destination: "e8",
                 actor: "Q'"
               })
    end

    test "double letter file coordinates" do
      assert {:ok, "aa1-aa2"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "aa1",
                 destination: "aa2",
                 actor: nil
               })
    end

    test "3D coordinates" do
      assert {:ok, "a1A-a2A"} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "a1A",
                 destination: "a2A",
                 actor: nil
               })
    end
  end

  # ===========================================================================
  # format/1 — move capture (src+dst)
  # ===========================================================================

  describe "format/1 move capture" do
    test "simple capture" do
      assert {:ok, "d1+f3"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "d1",
                 destination: "f3",
                 actor: nil,
                 captured: nil
               })
    end

    test "with actor only" do
      assert {:ok, "e7+e8=Q"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "e7",
                 destination: "e8",
                 actor: "Q",
                 captured: nil
               })
    end

    test "with captured only" do
      assert {:ok, "d4+e5/P"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "d4",
                 destination: "e5",
                 actor: nil,
                 captured: "P"
               })
    end

    test "with both transformations" do
      assert {:ok, "b7+a8=Q/R"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "b7",
                 destination: "a8",
                 actor: "Q",
                 captured: "R"
               })
    end

    test "with enhanced captured" do
      assert {:ok, "d4+e5/+P"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "d4",
                 destination: "e5",
                 actor: nil,
                 captured: "+P"
               })
    end

    test "with derived captured" do
      assert {:ok, "d4+e5/p'"} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 source: "d4",
                 destination: "e5",
                 actor: nil,
                 captured: "p'"
               })
    end
  end

  # ===========================================================================
  # format/1 — move special (src~dst)
  # ===========================================================================

  describe "format/1 move special" do
    test "castling-like" do
      assert {:ok, "e1~g1"} =
               Sashite.Pmn.format(%{
                 form: :move_special,
                 source: "e1",
                 destination: "g1",
                 actor: nil,
                 captured: nil
               })
    end

    test "with actor transformation" do
      assert {:ok, "e1~g1=K"} =
               Sashite.Pmn.format(%{
                 form: :move_special,
                 source: "e1",
                 destination: "g1",
                 actor: "K",
                 captured: nil
               })
    end

    test "en passant-like with captured" do
      assert {:ok, "e5~f6/p"} =
               Sashite.Pmn.format(%{
                 form: :move_special,
                 source: "e5",
                 destination: "f6",
                 actor: nil,
                 captured: "p"
               })
    end

    test "with both transformations" do
      assert {:ok, "e5~f6=P/p"} =
               Sashite.Pmn.format(%{
                 form: :move_special,
                 source: "e5",
                 destination: "f6",
                 actor: "P",
                 captured: "p"
               })
    end
  end

  # ===========================================================================
  # format/1 — static capture (+square)
  # ===========================================================================

  describe "format/1 static capture" do
    test "simple" do
      assert {:ok, "+d4"} =
               Sashite.Pmn.format(%{form: :static_capture, square: "d4", captured: nil})
    end

    test "with captured transformation" do
      assert {:ok, "+d4/p"} =
               Sashite.Pmn.format(%{form: :static_capture, square: "d4", captured: "p"})
    end

    test "with enhanced captured" do
      assert {:ok, "+e5/+P"} =
               Sashite.Pmn.format(%{form: :static_capture, square: "e5", captured: "+P"})
    end

    test "3D coordinate" do
      assert {:ok, "+a1A"} =
               Sashite.Pmn.format(%{form: :static_capture, square: "a1A", captured: nil})
    end
  end

  # ===========================================================================
  # format/1 — drop quiet ([piece]*dst)
  # ===========================================================================

  describe "format/1 drop quiet" do
    test "with piece" do
      assert {:ok, "P*e5"} =
               Sashite.Pmn.format(%{form: :drop_quiet, piece: "P", destination: "e5", actor: nil})
    end

    test "contextual (piece omitted)" do
      assert {:ok, "*e5"} =
               Sashite.Pmn.format(%{form: :drop_quiet, piece: nil, destination: "e5", actor: nil})
    end

    test "with actor transformation" do
      assert {:ok, "S*c3=+S"} =
               Sashite.Pmn.format(%{
                 form: :drop_quiet,
                 piece: "S",
                 destination: "c3",
                 actor: "+S"
               })
    end

    test "with enhanced piece" do
      assert {:ok, "+R*d1"} =
               Sashite.Pmn.format(%{
                 form: :drop_quiet,
                 piece: "+R",
                 destination: "d1",
                 actor: nil
               })
    end

    test "with diminished piece" do
      assert {:ok, "-B*c4"} =
               Sashite.Pmn.format(%{
                 form: :drop_quiet,
                 piece: "-B",
                 destination: "c4",
                 actor: nil
               })
    end

    test "with terminal piece" do
      assert {:ok, "K^*e1"} =
               Sashite.Pmn.format(%{
                 form: :drop_quiet,
                 piece: "K^",
                 destination: "e1",
                 actor: nil
               })
    end

    test "with derived piece" do
      assert {:ok, "P'*e5"} =
               Sashite.Pmn.format(%{
                 form: :drop_quiet,
                 piece: "P'",
                 destination: "e5",
                 actor: nil
               })
    end

    test "contextual with actor transformation" do
      assert {:ok, "*d4=Q"} =
               Sashite.Pmn.format(%{form: :drop_quiet, piece: nil, destination: "d4", actor: "Q"})
    end
  end

  # ===========================================================================
  # format/1 — drop capture ([piece].dst)
  # ===========================================================================

  describe "format/1 drop capture" do
    test "with piece" do
      assert {:ok, "L.b4"} =
               Sashite.Pmn.format(%{
                 form: :drop_capture,
                 piece: "L",
                 destination: "b4",
                 actor: nil,
                 captured: nil
               })
    end

    test "contextual (piece omitted)" do
      assert {:ok, ".b4"} =
               Sashite.Pmn.format(%{
                 form: :drop_capture,
                 piece: nil,
                 destination: "b4",
                 actor: nil,
                 captured: nil
               })
    end

    test "with actor transformation" do
      assert {:ok, "L.b4=+L"} =
               Sashite.Pmn.format(%{
                 form: :drop_capture,
                 piece: "L",
                 destination: "b4",
                 actor: "+L",
                 captured: nil
               })
    end

    test "with captured transformation" do
      assert {:ok, "L.b4/p"} =
               Sashite.Pmn.format(%{
                 form: :drop_capture,
                 piece: "L",
                 destination: "b4",
                 actor: nil,
                 captured: "p"
               })
    end

    test "with both transformations" do
      assert {:ok, "L.b4=+L/p"} =
               Sashite.Pmn.format(%{
                 form: :drop_capture,
                 piece: "L",
                 destination: "b4",
                 actor: "+L",
                 captured: "p"
               })
    end
  end

  # ===========================================================================
  # format/1 — in-place mutation (square=piece)
  # ===========================================================================

  describe "format/1 in-place mutation" do
    test "enhanced piece" do
      assert {:ok, "e4=+P"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e4", piece: "+P"})
    end

    test "plain piece" do
      assert {:ok, "e1=K"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e1", piece: "K"})
    end

    test "diminished piece" do
      assert {:ok, "d4=-R"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "d4", piece: "-R"})
    end

    test "terminal piece" do
      assert {:ok, "e1=K^"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e1", piece: "K^"})
    end

    test "derived piece" do
      assert {:ok, "e1=K'"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e1", piece: "K'"})
    end

    test "full EPIN" do
      assert {:ok, "e1=+K^'"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e1", piece: "+K^'"})
    end

    test "3D coordinate" do
      assert {:ok, "a1A=Q"} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "a1A", piece: "Q"})
    end
  end

  # ===========================================================================
  # format/1 — error paths: invalid form
  # ===========================================================================

  describe "format/1 invalid form errors" do
    test "unknown form atom" do
      assert {:error, :invalid_form} = Sashite.Pmn.format(%{form: :unknown})
    end

    test "form is a string" do
      assert {:error, :invalid_form} = Sashite.Pmn.format(%{form: "move_quiet"})
    end

    test "missing form key" do
      assert {:error, :invalid_form} = Sashite.Pmn.format(%{source: "e2"})
    end

    test "empty map" do
      assert {:error, :invalid_form} = Sashite.Pmn.format(%{})
    end
  end

  # ===========================================================================
  # format/1 — error paths: missing fields
  # ===========================================================================

  describe "format/1 missing field errors" do
    test "move quiet missing source" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :move_quiet, destination: "e4", actor: nil})
    end

    test "move quiet missing destination" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :move_quiet, source: "e2", actor: nil})
    end

    test "move capture missing source" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{
                 form: :move_capture,
                 destination: "f3",
                 actor: nil,
                 captured: nil
               })
    end

    test "move special missing destination" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :move_special, source: "e1", actor: nil, captured: nil})
    end

    test "static capture missing square" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :static_capture, captured: nil})
    end

    test "drop quiet missing destination" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :drop_quiet, piece: "P", actor: nil})
    end

    test "drop capture missing destination" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :drop_capture, piece: "L", actor: nil, captured: nil})
    end

    test "in-place mutation missing square" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :in_place_mutation, piece: "+P"})
    end

    test "in-place mutation missing piece" do
      assert {:error, :missing_field} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e4"})
    end
  end

  # ===========================================================================
  # format/1 — error paths: invalid field values
  # ===========================================================================

  describe "format/1 invalid field value errors" do
    test "source is an integer" do
      assert {:error, :invalid_field_value} =
               Sashite.Pmn.format(%{form: :move_quiet, source: 42, destination: "e4", actor: nil})
    end

    test "destination is an atom" do
      assert {:error, :invalid_field_value} =
               Sashite.Pmn.format(%{
                 form: :move_quiet,
                 source: "e2",
                 destination: :e4,
                 actor: nil
               })
    end

    test "square is a list" do
      assert {:error, :invalid_field_value} =
               Sashite.Pmn.format(%{form: :static_capture, square: [?d, ?4], captured: nil})
    end

    test "piece is an integer in mutation" do
      assert {:error, :invalid_field_value} =
               Sashite.Pmn.format(%{form: :in_place_mutation, square: "e4", piece: 42})
    end
  end

  # ===========================================================================
  # format/1 — error paths: not a map
  # ===========================================================================

  describe "format/1 not a map errors" do
    test "string input" do
      assert {:error, :not_a_map} = Sashite.Pmn.format("e2-e4")
    end

    test "nil input" do
      assert {:error, :not_a_map} = Sashite.Pmn.format(nil)
    end

    test "list input" do
      assert {:error, :not_a_map} = Sashite.Pmn.format([:pass])
    end

    test "tuple input" do
      assert {:error, :not_a_map} = Sashite.Pmn.format({:pass})
    end

    test "integer input" do
      assert {:error, :not_a_map} = Sashite.Pmn.format(42)
    end
  end

  # ===========================================================================
  # format!/1 — bang variant
  # ===========================================================================

  describe "format!/1 bang variant" do
    test "returns string on valid input" do
      assert "e2-e4" =
               Sashite.Pmn.format!(%{
                 form: :move_quiet,
                 source: "e2",
                 destination: "e4",
                 actor: nil
               })
    end

    test "returns pass string" do
      assert "..." = Sashite.Pmn.format!(%{form: :pass})
    end

    test "raises ArgumentError on invalid form" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.format!(%{form: :unknown})
      end
    end

    test "raises ArgumentError on missing field" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.format!(%{form: :move_quiet})
      end
    end

    test "raises ArgumentError on non-map" do
      assert_raise ArgumentError, fn ->
        Sashite.Pmn.format!(nil)
      end
    end
  end

  # ===========================================================================
  # format/1 — suffix ordering (spec §7.3)
  # ===========================================================================

  describe "format/1 suffix ordering" do
    test "actor before captured in move capture" do
      {:ok, result} =
        Sashite.Pmn.format(%{
          form: :move_capture,
          source: "b7",
          destination: "a8",
          actor: "Q",
          captured: "R"
        })

      assert result == "b7+a8=Q/R"
    end

    test "actor before captured in move special" do
      {:ok, result} =
        Sashite.Pmn.format(%{
          form: :move_special,
          source: "e5",
          destination: "f6",
          actor: "P",
          captured: "p"
        })

      assert result == "e5~f6=P/p"
    end

    test "actor before captured in drop capture" do
      {:ok, result} =
        Sashite.Pmn.format(%{
          form: :drop_capture,
          piece: "L",
          destination: "b4",
          actor: "+L",
          captured: "p"
        })

      assert result == "L.b4=+L/p"
    end
  end

  describe "format/1 invalid component errors" do
    test "square is not a CELL coordinate" do
      assert Sashite.Pmn.format(%{form: :move_quiet, source: "A1", destination: "e4"}) ==
               {:error, :invalid_cell_token}

      assert Sashite.Pmn.format(%{form: :static_capture, square: "e0"}) ==
               {:error, :invalid_cell_token}

      assert Sashite.Pmn.format(%{form: :drop_quiet, piece: "P", destination: "e4-e5"}) ==
               {:error, :invalid_cell_token}
    end

    test "piece is not an EPIN identifier" do
      assert Sashite.Pmn.format(%{
               form: :move_quiet,
               source: "e7",
               destination: "e8",
               actor: "QQ"
             }) ==
               {:error, :invalid_epin_token}

      assert Sashite.Pmn.format(%{
               form: :move_capture,
               source: "d1",
               destination: "f3",
               captured: "n/"
             }) ==
               {:error, :invalid_epin_token}

      assert Sashite.Pmn.format(%{form: :drop_quiet, piece: "", destination: "e5"}) ==
               {:error, :invalid_epin_token}

      assert Sashite.Pmn.format(%{form: :in_place_mutation, square: "e4", piece: "+"}) ==
               {:error, :invalid_epin_token}
    end

    test "output would otherwise not parse back" do
      move = %{form: :move_quiet, source: "e2", destination: "e4", actor: "Q=K"}

      assert Sashite.Pmn.format(move) == {:error, :invalid_epin_token}
    end
  end

  describe "format/1 no-op transformation errors" do
    test "drop that transforms the named piece into itself" do
      assert Sashite.Pmn.format(%{form: :drop_quiet, piece: "P", destination: "e5", actor: "P"}) ==
               {:error, :no_op_transformation}

      assert Sashite.Pmn.format(%{
               form: :drop_capture,
               piece: "+L",
               destination: "b4",
               actor: "+L",
               captured: "p"
             }) == {:error, :no_op_transformation}
    end

    test "drop that changes the named piece" do
      assert Sashite.Pmn.format(%{form: :drop_quiet, piece: "P", destination: "e5", actor: "+P"}) ==
               {:ok, "P*e5=+P"}
    end

    test "contextual drop with actor transformation" do
      assert Sashite.Pmn.format(%{form: :drop_quiet, piece: nil, destination: "e5", actor: "P"}) ==
               {:ok, "*e5=P"}
    end
  end

  describe "format/1 round trip" do
    test "every parsed move formats back to the same string" do
      for string <- ~w(... e2-e4 e7-e8=Q d1+f3/n b7+a8=Q/r e1~g1 e5~f6=P/p +d4 +d4/p P*e5
                       *e5 P*e5=+P L.b4 .b4 L.b4=+L/p e4=+P a1A-a1B iv256IV~iv256IV=+K^'/+K^') do
        assert {:ok, move} = Sashite.Pmn.parse(string)
        assert Sashite.Pmn.format(move) == {:ok, string}
      end
    end
  end
end
