require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  test "should create player" do
    assert_difference("Player.count") do
      post players_url, params: { player: { name: "Test Player" } }
    end

    assert_response :created
  end

  test "should list players" do
    Player.create!(name: "Test Player")

    get players_url

    assert_response :success
    assert_not_nil JSON.parse(response.body)
  end
end
