defmodule SashitePmnTest do
  use ExUnit.Case, async: true

  # ===========================================================================
  # Constants
  # ===========================================================================

  describe "max_string_length/0" do
    test "returns 25" do
      assert Sashite.Pmn.max_string_length() == 25
    end
  end

  # ===========================================================================
  # Round-trip: parse then format (String → Map → String)
  # ===========================================================================

  describe "round-trip parse then format" do
    test "pass move" do
      assert "..." == "..." |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "simple move" do
      assert "e2-e4" == "e2-e4" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "move with actor" do
      assert "e7-e8=Q" == "e7-e8=Q" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "move with full EPIN actor" do
      assert "e7-e8=+Q^'" == "e7-e8=+Q^'" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "simple capture" do
      assert "d1+f3" == "d1+f3" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "capture with both transformations" do
      assert "b7+a8=Q/R" == "b7+a8=Q/R" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "capture with captured only" do
      assert "d4+e5/P" == "d4+e5/P" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "special move" do
      assert "e1~g1" == "e1~g1" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "special with captured" do
      assert "e5~f6/p" == "e5~f6/p" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "special with both transformations" do
      assert "e5~f6=P/p" == "e5~f6=P/p" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "static capture" do
      assert "+d4" == "+d4" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "static capture with captured" do
      assert "+d4/p" == "+d4/p" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop with piece" do
      assert "P*e5" == "P*e5" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "contextual drop" do
      assert "*e5" == "*e5" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop with actor" do
      assert "S*c3=+S" == "S*c3=+S" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop with enhanced piece" do
      assert "+R*d1" == "+R*d1" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop with diminished piece" do
      assert "-B*c4" == "-B*c4" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop with capture" do
      assert "L.b4" == "L.b4" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "contextual drop with capture" do
      assert ".b4" == ".b4" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "drop capture with both transformations" do
      assert "L.b4=+L/p" == "L.b4=+L/p" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "in-place mutation" do
      assert "e4=+P" == "e4=+P" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "mutation with full EPIN" do
      assert "e1=+K^'" == "e1=+K^'" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "double letter file coordinates" do
      assert "aa1-aa2" == "aa1-aa2" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end

    test "3D coordinates" do
      assert "a1A-a2A" == "a1A-a2A" |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
    end
  end

  # ===========================================================================
  # Round-trip: format then parse (Map → String → Map)
  # ===========================================================================

  describe "round-trip format then parse" do
    test "pass" do
      move = %{form: :pass}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move quiet without actor" do
      move = %{form: :move_quiet, source: "e2", destination: "e4", actor: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move quiet with actor" do
      move = %{form: :move_quiet, source: "e7", destination: "e8", actor: "Q"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move capture without transformations" do
      move = %{form: :move_capture, source: "d1", destination: "f3", actor: nil, captured: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move capture with both transformations" do
      move = %{form: :move_capture, source: "b7", destination: "a8", actor: "Q", captured: "R"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move special without transformations" do
      move = %{form: :move_special, source: "e1", destination: "g1", actor: nil, captured: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "move special with both transformations" do
      move = %{form: :move_special, source: "e5", destination: "f6", actor: "P", captured: "p"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "static capture without captured" do
      move = %{form: :static_capture, square: "d4", captured: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "static capture with captured" do
      move = %{form: :static_capture, square: "d4", captured: "p"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "drop quiet with piece" do
      move = %{form: :drop_quiet, piece: "P", destination: "e5", actor: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "contextual drop quiet" do
      move = %{form: :drop_quiet, piece: nil, destination: "e5", actor: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "drop quiet with actor" do
      move = %{form: :drop_quiet, piece: "S", destination: "c3", actor: "+S"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "drop capture with piece" do
      move = %{form: :drop_capture, piece: "L", destination: "b4", actor: nil, captured: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "contextual drop capture" do
      move = %{form: :drop_capture, piece: nil, destination: "b4", actor: nil, captured: nil}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "drop capture with both transformations" do
      move = %{form: :drop_capture, piece: "L", destination: "b4", actor: "+L", captured: "p"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end

    test "in-place mutation" do
      move = %{form: :in_place_mutation, square: "e4", piece: "+P"}
      assert ^move = move |> Sashite.Pmn.format!() |> Sashite.Pmn.parse!()
    end
  end

  # ===========================================================================
  # Consistency: valid? agrees with parse
  # ===========================================================================

  describe "valid?/1 consistency with parse/1" do
    test "valid? returns true for all parseable strings" do
      strings = [
        "...",
        "e2-e4",
        "e7-e8=Q",
        "d1+f3",
        "b7+a8=Q/R",
        "d4+e5/P",
        "e1~g1",
        "e5~f6/p",
        "+d4",
        "+d4/p",
        "P*e5",
        "*e5",
        "S*c3=+S",
        "+R*d1",
        "-B*c4",
        "L.b4",
        ".b4",
        "L.b4=+L/p",
        "e4=+P"
      ]

      for string <- strings do
        assert Sashite.Pmn.valid?(string),
               "expected valid?(#{inspect(string)}) to be true"

        assert {:ok, _} = Sashite.Pmn.parse(string)
      end
    end

    test "valid? returns false for all unparseable strings" do
      strings = [
        "",
        "..",
        "....",
        "e2e4",
        "e",
        "A1-e4",
        "e2-A4",
        "e7-e8=invalid",
        "d4+e5/invalid",
        "+A4",
        "P*A5",
        "A4=+P",
        "e4=invalid",
        "-e4",
        "e2-"
      ]

      for string <- strings do
        refute Sashite.Pmn.valid?(string),
               "expected valid?(#{inspect(string)}) to be false"

        assert {:error, _} = Sashite.Pmn.parse(string)
      end
    end
  end

  # ===========================================================================
  # Entry point: SashitePmn delegates correctly
  # ===========================================================================

  describe "SashitePmn entry point delegation" do
    test "parse/1 delegates" do
      assert SashitePmn.parse("e2-e4") == Sashite.Pmn.parse("e2-e4")
    end

    test "parse!/1 delegates" do
      assert SashitePmn.parse!("e2-e4") == Sashite.Pmn.parse!("e2-e4")
    end

    test "format/1 delegates" do
      move = %{form: :move_quiet, source: "e2", destination: "e4", actor: nil}
      assert SashitePmn.format(move) == Sashite.Pmn.format(move)
    end

    test "format!/1 delegates" do
      move = %{form: :move_quiet, source: "e2", destination: "e4", actor: nil}
      assert SashitePmn.format!(move) == Sashite.Pmn.format!(move)
    end

    test "valid?/1 delegates for valid input" do
      assert SashitePmn.valid?("e2-e4") == Sashite.Pmn.valid?("e2-e4")
    end

    test "valid?/1 delegates for invalid input" do
      assert SashitePmn.valid?("") == Sashite.Pmn.valid?("")
    end

    test "canonical?/1 delegates" do
      move = %{form: :move_capture, source: "d1", destination: "f3", actor: nil, captured: "n"}
      assert SashitePmn.canonical?(move) == Sashite.Pmn.canonical?(move)
    end

    test "max_string_length/0 delegates" do
      assert SashitePmn.max_string_length() == Sashite.Pmn.max_string_length()
    end
  end

  # ===========================================================================
  # canonical?/1
  # ===========================================================================

  describe "canonical?/1 non-capture forms are always canonical" do
    test "pass move" do
      assert Sashite.Pmn.canonical?(%{form: :pass})
    end

    test "move quiet without actor" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_quiet,
               source: "e2",
               destination: "e4",
               actor: nil
             })
    end

    test "move quiet with actor" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_quiet,
               source: "e7",
               destination: "e8",
               actor: "Q"
             })
    end

    test "drop quiet with piece" do
      assert Sashite.Pmn.canonical?(%{
               form: :drop_quiet,
               piece: "P",
               destination: "e5",
               actor: nil
             })
    end

    test "drop quiet without piece" do
      assert Sashite.Pmn.canonical?(%{
               form: :drop_quiet,
               piece: nil,
               destination: "e5",
               actor: nil
             })
    end

    test "in-place mutation" do
      assert Sashite.Pmn.canonical?(%{form: :in_place_mutation, square: "e4", piece: "+P"})
    end
  end

  describe "canonical?/1 capture forms with explicit captured are canonical" do
    test "move capture with captured (piece unchanged)" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "d1",
               destination: "f3",
               actor: nil,
               captured: "n"
             })
    end

    test "move capture with captured (piece changes — demotion)" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "d4",
               destination: "e5",
               actor: nil,
               captured: "S"
             })
    end

    test "move capture with captured (piece changes — side change)" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "d4",
               destination: "e5",
               actor: nil,
               captured: "s"
             })
    end

    test "move capture with both transformations" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "b7",
               destination: "a8",
               actor: "Q",
               captured: "r"
             })
    end

    test "move special with captured" do
      assert Sashite.Pmn.canonical?(%{
               form: :move_special,
               source: "e5",
               destination: "f6",
               actor: nil,
               captured: "p"
             })
    end

    test "static capture with captured" do
      assert Sashite.Pmn.canonical?(%{form: :static_capture, square: "d4", captured: "p"})
    end

    test "drop capture with captured" do
      assert Sashite.Pmn.canonical?(%{
               form: :drop_capture,
               piece: "L",
               destination: "b4",
               actor: nil,
               captured: "p"
             })
    end
  end

  describe "canonical?/1 capture forms with nil captured are non-canonical" do
    test "move capture without captured (short form)" do
      refute Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "d1",
               destination: "f3",
               actor: nil,
               captured: nil
             })
    end

    test "move capture with actor but no captured" do
      refute Sashite.Pmn.canonical?(%{
               form: :move_capture,
               source: "e7",
               destination: "e8",
               actor: "Q",
               captured: nil
             })
    end

    test "move special without captured (short form)" do
      refute Sashite.Pmn.canonical?(%{
               form: :move_special,
               source: "e1",
               destination: "g1",
               actor: nil,
               captured: nil
             })
    end

    test "static capture without captured (short form)" do
      refute Sashite.Pmn.canonical?(%{form: :static_capture, square: "d4", captured: nil})
    end

    test "drop capture without captured (short form)" do
      refute Sashite.Pmn.canonical?(%{
               form: :drop_capture,
               piece: "L",
               destination: "b4",
               actor: nil,
               captured: nil
             })
    end
  end

  describe "canonical?/1 rejects non-map and unknown forms" do
    test "nil input" do
      refute Sashite.Pmn.canonical?(nil)
    end

    test "string input" do
      refute Sashite.Pmn.canonical?("e2-e4")
    end

    test "map without form key" do
      refute Sashite.Pmn.canonical?(%{source: "e2"})
    end
  end

  # ===========================================================================
  # Spec §12 — examples summary
  # ===========================================================================

  describe "spec §12.1 movement examples" do
    test "simple move: e2-e4" do
      assert {:ok, %{form: :move_quiet, source: "e2", destination: "e4"}} =
               Sashite.Pmn.parse("e2-e4")
    end

    test "move with promotion: e7-e8=Q" do
      assert {:ok, %{form: :move_quiet, source: "e7", destination: "e8", actor: "Q"}} =
               Sashite.Pmn.parse("e7-e8=Q")
    end

    test "capture: d1+f3" do
      assert {:ok, %{form: :move_capture, source: "d1", destination: "f3"}} =
               Sashite.Pmn.parse("d1+f3")
    end

    test "capture with both transformations: b7+a8=Q/r" do
      assert {:ok,
              %{form: :move_capture, source: "b7", destination: "a8", actor: "Q", captured: "r"}} =
               Sashite.Pmn.parse("b7+a8=Q/r")
    end

    test "castling: e1~g1" do
      assert {:ok, %{form: :move_special, source: "e1", destination: "g1"}} =
               Sashite.Pmn.parse("e1~g1")
    end

    test "en passant with captured mutation: e5~f6/p" do
      assert {:ok, %{form: :move_special, source: "e5", destination: "f6", captured: "p"}} =
               Sashite.Pmn.parse("e5~f6/p")
    end
  end

  describe "spec §12.2 drop examples" do
    test "drop pawn: P*e5" do
      assert {:ok, %{form: :drop_quiet, piece: "P", destination: "e5"}} =
               Sashite.Pmn.parse("P*e5")
    end

    test "contextual drop: *d4" do
      assert {:ok, %{form: :drop_quiet, piece: nil, destination: "d4"}} =
               Sashite.Pmn.parse("*d4")
    end

    test "drop with actor mutation: S*c3=+S" do
      assert {:ok, %{form: :drop_quiet, piece: "S", destination: "c3", actor: "+S"}} =
               Sashite.Pmn.parse("S*c3=+S")
    end

    test "drop with capture: L.b4" do
      assert {:ok, %{form: :drop_capture, piece: "L", destination: "b4"}} =
               Sashite.Pmn.parse("L.b4")
    end
  end

  describe "spec §12.3 other examples" do
    test "static capture: +d4" do
      assert {:ok, %{form: :static_capture, square: "d4", captured: nil}} =
               Sashite.Pmn.parse("+d4")
    end

    test "static capture with mutation: +d4/p" do
      assert {:ok, %{form: :static_capture, square: "d4", captured: "p"}} =
               Sashite.Pmn.parse("+d4/p")
    end

    test "in-place mutation: e4=+P" do
      assert {:ok, %{form: :in_place_mutation, square: "e4", piece: "+P"}} =
               Sashite.Pmn.parse("e4=+P")
    end

    test "pass move: ..." do
      assert {:ok, %{form: :pass}} = Sashite.Pmn.parse("...")
    end
  end

  describe "spec §12 game sequence (Italian Game)" do
    test "all moves are valid" do
      moves = ~w[e2-e4 e7-e5 g1-f3 b8-c6 f1-c4 f8-c5]

      for pmn <- moves do
        assert {:ok, %{form: :move_quiet}} = Sashite.Pmn.parse(pmn),
               "expected #{inspect(pmn)} to parse as move_quiet"
      end
    end

    test "all moves round-trip" do
      moves = ~w[e2-e4 e7-e5 g1-f3 b8-c6 f1-c4 f8-c5]

      for pmn <- moves do
        assert pmn == pmn |> Sashite.Pmn.parse!() |> Sashite.Pmn.format!()
      end
    end
  end
end
