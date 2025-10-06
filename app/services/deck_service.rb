class DeckService
  SUITS = %w[H D C S]  # H -> Hearts, D -> Diamonds, C -> Clubs, S -> Spades
  RANKS = %w[2 3 4 5 6 7 8 9 T J Q K A]  # T -> Ten, J -> Jack, Q -> Queen, K -> King, A -> Ace

  def initialize
    @cards = generate_deck
    shuffle!
  end

  def draw(num = 1)
    if !@cards || @cards.empty?
      raise StandardError, "Deck is empty"
    end

    if num > @cards.size
      raise StandardError, "Not enough cards in deck"
    end

    @cards.pop(num)
  end

  def remaining
    @cards.size
  end

  private

  def generate_deck
    SUITS.flat_map do |suit|
      RANKS.map { |rank| "#{rank}#{suit}" }
    end
  end

  def shuffle!
    @cards.shuffle!
  end
end
