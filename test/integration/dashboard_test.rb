require "test_helper"

class DashboardTest < ActionDispatch::IntegrationTest
  test "should create new greeting and add to list" do
    assert_difference("Greeting.count", 1) do
      post create_greeting_path, params: { greeting: { message: "Hello AI!" } }
    end

    assert_redirected_to dashboard_path
    follow_redirect!
    assert_select "div", text: /Hello AI!/
  end
end
