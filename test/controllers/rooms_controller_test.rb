require "test_helper"

class RoomsControllerTest < ActionDispatch::IntegrationTest
  test "should create room" do
    assert_difference("Room.count") do
      post rooms_url, params: { room: { name: "Test Room", max_players: 6 } }
    end
    assert_response :created
  end
end
