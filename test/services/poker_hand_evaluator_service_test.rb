require "test_helper"

class PokerHandEvaluatorServiceTest < ActiveSupport::TestCase
  test "should detect high card" do
    cards = [ "2H", "5D", "8C", "JS", "AH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :high_card, result[:hand_type]
    assert_equal 1, result[:rank]
  end

  test "should detect pair" do
    cards = [ "2H", "2D", "8C", "JS", "AH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :pair, result[:hand_type]
    assert_equal 2, result[:rank]
  end

  test "should detect straight" do
    cards = [ "4H", "5D", "6C", "7S", "8H" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :straight, result[:hand_type]
    assert_equal 5, result[:rank]
  end

  test "should detect straight with ace low" do
    cards = [ "AH", "2D", "3C", "4S", "5H" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :straight, result[:hand_type]
    assert_equal 5, result[:rank]
  end

  test "should detect flush" do
    cards = [ "2H", "5H", "8H", "JH", "AH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :flush, result[:hand_type]
    assert_equal 6, result[:rank]
  end

  test "should detect four of a kind" do
    cards = [ "2H", "2D", "2C", "2S", "AH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :four_of_a_kind, result[:hand_type]
    assert_equal 8, result[:rank]
  end

  test "should detect royal flush" do
    cards = [ "TH", "JH", "QH", "KH", "AH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :royal_flush, result[:hand_type]
    assert_equal 10, result[:rank]
  end

  test "should handle pair" do
    player_cards = [ "2H", "2D" ]
    community_cards = [ "8C", "JS", "AH", "3D", "4S" ]
    all_cards = player_cards + community_cards

    result = PokerHandEvaluatorService.evaluate(all_cards)

    assert_equal :pair, result[:hand_type]
    assert_equal 2, result[:rank]
  end

  test "should handle flush" do
    player_cards = [ "2H", "5H" ]
    community_cards = [ "8H", "JH", "AH", "3D", "4S" ]
    all_cards = player_cards + community_cards

    result = PokerHandEvaluatorService.evaluate(all_cards)

    assert_equal :flush, result[:hand_type]
    assert_equal 6, result[:rank]
  end

  test "should handle straight" do
    player_cards = [ "6C", "7D" ]
    community_cards = [ "8H", "9S", "TH", "2D", "3S" ]
    all_cards = player_cards + community_cards

    result = PokerHandEvaluatorService.evaluate(all_cards)

    assert_equal :straight, result[:hand_type]
    assert_equal 5, result[:rank]
  end

  test "should detect flush with 5 cards of same suit" do
    cards = [ "2H", "5H", "8H", "JH", "AH", "3D", "4D" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :flush, result[:hand_type]
    assert_equal 6, result[:rank]
  end

  test "should detect straight flush" do
    cards = [ "7H", "8H", "9H", "TH", "JH", "2C", "3D" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :straight_flush, result[:hand_type]
    assert_equal 9, result[:rank]
  end

  test "should detect full house" do
    cards = [ "2H", "2D", "2C", "8S", "8H", "9C", "TD" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :full_house, result[:hand_type]
    assert_equal 7, result[:rank]
  end

  test "should detect two pair" do
    cards = [ "2H", "2D", "8C", "8S", "AH", "3C", "4D" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :two_pair, result[:hand_type]
    assert_equal 3, result[:rank]
  end

  test "should detect three of a kind" do
    cards = [ "2H", "2D", "8S", "2C", "AH", "3C", "4D" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :three_of_a_kind, result[:hand_type]
    assert_equal 4, result[:rank]
  end

  test "should handle ace both high and low in straight detection" do
    cards = [ "AH", "2D", "3C", "4S", "5H", "9C", "TD" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :straight, result[:hand_type]
    assert_equal 5, result[:rank]
  end

  test "should return high card when no combinations" do
    cards = [ "2H", "5D", "8C", "JS", "KH" ]
    result = PokerHandEvaluatorService.evaluate(cards)

    assert_equal :high_card, result[:hand_type]
    assert_equal 1, result[:rank]
  end
end
