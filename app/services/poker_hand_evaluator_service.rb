class PokerHandEvaluatorService
  HAND_RANKS = {
    high_card: 1,
    pair: 2,
    two_pair: 3,
    three_of_a_kind: 4,
    straight: 5,
    flush: 6,
    full_house: 7,
    four_of_a_kind: 8,
    straight_flush: 9,
    royal_flush: 10
  }

  RANK_ORDER = "23456789TJQKA".chars

  def self.evaluate(cards)
    ranks = cards.map { |c| c[0] }
    suits = cards.map { |c| c[1] }

    rank_counts = ranks.tally
    suit_counts = suits.tally

    flush_suit = suit_counts.key(5) || suit_counts.key(6) || suit_counts.key(7)
    flush_cards = flush_suit ? cards.select { |c| c[1] == flush_suit } : []

    unique_rank_indexes = ranks.uniq.map { |r| RANK_ORDER.index(r) }.compact.sort
    straight = detect_straight(unique_rank_indexes)

    if flush_cards.size >= 5
      flush_ranks = flush_cards.map { |c| c[0] }
      flush_rank_indexes = flush_ranks.map { |r| RANK_ORDER.index(r) }.compact.sort
      straight_flush = detect_straight(flush_rank_indexes)

      if straight_flush
        return {
          hand_type: :royal_flush,
          rank: HAND_RANKS[:royal_flush]
        } if straight_flush.max == RANK_ORDER.index("A")

        return {
          hand_type: :straight_flush,
          rank: HAND_RANKS[:straight_flush]
        }
      end
    end

    if rank_counts.values.include?(4)
      { hand_type: :four_of_a_kind, rank: HAND_RANKS[:four_of_a_kind] }
    elsif rank_counts.values.sort.reverse[0..1] == [ 3, 2 ]
      { hand_type: :full_house, rank: HAND_RANKS[:full_house] }
    elsif flush_cards.size >= 5
      { hand_type: :flush, rank: HAND_RANKS[:flush] }
    elsif straight
      { hand_type: :straight, rank: HAND_RANKS[:straight] }
    elsif rank_counts.values.include?(3)
      { hand_type: :three_of_a_kind, rank: HAND_RANKS[:three_of_a_kind] }
    elsif rank_counts.values.count(2) >= 2
      { hand_type: :two_pair, rank: HAND_RANKS[:two_pair] }
    elsif rank_counts.values.include?(2)
      { hand_type: :pair, rank: HAND_RANKS[:pair] }
    else
      { hand_type: :high_card, rank: HAND_RANKS[:high_card] }
    end
  end

  def self.detect_straight(indexes)
    return nil if indexes.size < 5

    indexes = indexes.uniq.sort

    indexes.each_cons(5) do |sequence|
      return sequence if sequence.each_cons(2).all? { |a, b| b == a + 1 }
    end

    if indexes.include?(12)
      low_straight = [ 0, 1, 2, 3 ]
      if low_straight.all? { |i| indexes.include?(i) }
        return [ 0, 1, 2, 3, 12 ]
      end
    end

    nil
  end
end
