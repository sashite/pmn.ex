defmodule Sashite.Pmn.ValidTest do
  use ExUnit.Case, async: true

  # ===========================================================================
  # valid?/1 — acceptance: pass move
  # ===========================================================================

  describe "valid?/1 accepts pass move" do
    test "three dots" do
      assert Sashite.Pmn.valid?("...")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: move quiet
  # ===========================================================================

  describe "valid?/1 accepts move quiet" do
    test "simple move" do
      assert Sashite.Pmn.valid?("e2-e4")
    end

    test "with actor transformation" do
      assert Sashite.Pmn.valid?("e7-e8=Q")
    end

    test "with enhanced actor" do
      assert Sashite.Pmn.valid?("c7-c8=+R")
    end

    test "with terminal derived actor" do
      assert Sashite.Pmn.valid?("e7-e8=Q^'")
    end

    test "double letter file coordinates" do
      assert Sashite.Pmn.valid?("aa1-aa2")
    end

    test "3D coordinates" do
      assert Sashite.Pmn.valid?("a1A-a2A")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: move capture
  # ===========================================================================

  describe "valid?/1 accepts move capture" do
    test "simple capture" do
      assert Sashite.Pmn.valid?("d1+f3")
    end

    test "with actor only" do
      assert Sashite.Pmn.valid?("e7+e8=Q")
    end

    test "with captured only" do
      assert Sashite.Pmn.valid?("d4+e5/P")
    end

    test "with both transformations" do
      assert Sashite.Pmn.valid?("b7+a8=Q/R")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: move special
  # ===========================================================================

  describe "valid?/1 accepts move special" do
    test "castling-like" do
      assert Sashite.Pmn.valid?("e1~g1")
    end

    test "en passant-like with captured" do
      assert Sashite.Pmn.valid?("e5~f6/p")
    end

    test "with both transformations" do
      assert Sashite.Pmn.valid?("e5~f6=P/p")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: static capture
  # ===========================================================================

  describe "valid?/1 accepts static capture" do
    test "simple" do
      assert Sashite.Pmn.valid?("+d4")
    end

    test "with captured transformation" do
      assert Sashite.Pmn.valid?("+d4/p")
    end

    test "3D coordinate" do
      assert Sashite.Pmn.valid?("+a1A")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: drop quiet
  # ===========================================================================

  describe "valid?/1 accepts drop quiet" do
    test "with piece" do
      assert Sashite.Pmn.valid?("P*e5")
    end

    test "contextual (piece omitted)" do
      assert Sashite.Pmn.valid?("*e5")
    end

    test "with actor transformation" do
      assert Sashite.Pmn.valid?("S*c3=+S")
    end

    test "with enhanced piece" do
      assert Sashite.Pmn.valid?("+R*d1")
    end

    test "with diminished piece" do
      assert Sashite.Pmn.valid?("-B*c4")
    end

    test "with terminal piece" do
      assert Sashite.Pmn.valid?("K^*e1")
    end

    test "with derived piece" do
      assert Sashite.Pmn.valid?("P'*e5")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: drop capture
  # ===========================================================================

  describe "valid?/1 accepts drop capture" do
    test "with piece" do
      assert Sashite.Pmn.valid?("L.b4")
    end

    test "contextual (piece omitted)" do
      assert Sashite.Pmn.valid?(".b4")
    end

    test "with both transformations" do
      assert Sashite.Pmn.valid?("L.b4=+L/p")
    end
  end

  # ===========================================================================
  # valid?/1 — acceptance: in-place mutation
  # ===========================================================================

  describe "valid?/1 accepts in-place mutation" do
    test "enhanced piece" do
      assert Sashite.Pmn.valid?("e4=+P")
    end

    test "plain piece" do
      assert Sashite.Pmn.valid?("e1=K")
    end

    test "full EPIN" do
      assert Sashite.Pmn.valid?("e1=+K^'")
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: non-string input
  # ===========================================================================

  describe "valid?/1 rejects non-string input" do
    test "nil" do
      refute Sashite.Pmn.valid?(nil)
    end

    test "integer" do
      refute Sashite.Pmn.valid?(42)
    end

    test "atom" do
      refute Sashite.Pmn.valid?(:pass)
    end

    test "list" do
      refute Sashite.Pmn.valid?([?e, ?2])
    end

    test "map" do
      refute Sashite.Pmn.valid?(%{form: :pass})
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: empty and oversized
  # ===========================================================================

  describe "valid?/1 rejects empty and oversized input" do
    test "empty string" do
      refute Sashite.Pmn.valid?("")
    end

    test "exceeds max string length" do
      refute Sashite.Pmn.valid?(String.duplicate("a", 26))
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: malformed pass
  # ===========================================================================

  describe "valid?/1 rejects malformed pass" do
    test "two dots" do
      refute Sashite.Pmn.valid?("..")
    end

    test "four dots" do
      refute Sashite.Pmn.valid?("....")
    end

    test "one dot" do
      refute Sashite.Pmn.valid?(".")
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: no operator
  # ===========================================================================

  describe "valid?/1 rejects missing operator" do
    test "no operator" do
      refute Sashite.Pmn.valid?("e2e4")
    end

    test "single coordinate" do
      refute Sashite.Pmn.valid?("e2")
    end

    test "single letter" do
      refute Sashite.Pmn.valid?("e")
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: invalid CELL tokens
  # ===========================================================================

  describe "valid?/1 rejects invalid CELL tokens" do
    test "uppercase source" do
      refute Sashite.Pmn.valid?("A1-e4")
    end

    test "uppercase destination" do
      refute Sashite.Pmn.valid?("e2-A4")
    end

    test "empty source" do
      refute Sashite.Pmn.valid?("-e4")
    end

    test "empty destination" do
      refute Sashite.Pmn.valid?("e2-")
    end

    test "invalid square in static capture" do
      refute Sashite.Pmn.valid?("+A4")
    end

    test "invalid destination in drop" do
      refute Sashite.Pmn.valid?("P*A5")
    end

    test "invalid square in mutation" do
      refute Sashite.Pmn.valid?("A4=+P")
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: invalid EPIN tokens
  # ===========================================================================

  describe "valid?/1 rejects invalid EPIN tokens" do
    test "multi-char actor" do
      refute Sashite.Pmn.valid?("e7-e8=invalid")
    end

    test "multi-char captured" do
      refute Sashite.Pmn.valid?("d4+e5/invalid")
    end

    test "multi-char piece in mutation" do
      refute Sashite.Pmn.valid?("e4=invalid")
    end

    test "multi-char piece in drop" do
      refute Sashite.Pmn.valid?("invalid*e5")
    end

    test "empty actor" do
      refute Sashite.Pmn.valid?("e7-e8=")
    end

    test "empty captured" do
      refute Sashite.Pmn.valid?("d4+e5/")
    end
  end

  # ===========================================================================
  # valid?/1 — rejection: unexpected characters
  # ===========================================================================

  describe "valid?/1 rejects unexpected characters" do
    test "space in move" do
      refute Sashite.Pmn.valid?("e2 -e4")
    end

    test "newline in move" do
      refute Sashite.Pmn.valid?("e2-e4\n")
    end

    test "tab in move" do
      refute Sashite.Pmn.valid?("e2\t-e4")
    end
  end
end
