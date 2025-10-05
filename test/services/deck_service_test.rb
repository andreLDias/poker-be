require "test_helper"

class DeckServiceTest < ActiveSupport::TestCase
CARD_REGEX = /\A[2-9TJQKA][HDCS]\z/

  test "should generate complete deck" do
    deck = DeckService.new
    assert_equal 52, deck.remaining
  end

  test "should draw specified number of cards" do
    number_of_drawn_cards = Faker::Number.between(from: 1, to: 26)
    remaining_cards = 52 - number_of_drawn_cards

    deck = DeckService.new
    cards = deck.draw(number_of_drawn_cards)

    assert_equal number_of_drawn_cards, cards.size
    assert_equal remaining_cards, deck.remaining
  end

  test "should draw single card by default" do
    deck = DeckService.new
    card = deck.draw

    assert_equal 1, card.size
    assert_equal 51, deck.remaining
  end

  test "should generate valid card format" do
    deck = DeckService.new
    cards = deck.draw(5)

    cards.each do |card|
      assert_match CARD_REGEX, card
    end
  end

  test "should shuffle deck" do
    deck1 = DeckService.new
    deck2 = DeckService.new

    cards1 = deck1.draw(52)
    cards2 = deck2.draw(52)

    refute_equal cards1, cards2
  end

  test "should raise error when drawing from empty deck" do
    deck = DeckService.new
    deck.draw(52)

    assert_raises(StandardError) do
      deck.draw(1)
    end
  end

  test "should raise error when drawing more cards than the deck has" do
    deck = DeckService.new

    assert_raises(StandardError) do
      deck.draw(53)
    end
  end
end
