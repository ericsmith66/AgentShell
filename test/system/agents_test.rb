require "application_system_test_case"

class AgentsTest < ApplicationSystemTestCase
  setup do
    @agent = agents(:one)
  end

  test "visiting the index" do
    visit agents_url
    assert_selector "h1", text: "Agents"
  end

  test "creating a new agent" do
    visit agents_url
    click_on "New Agent"

    fill_in "Name", with: @agent.name
    fill_in "Email", with: @agent.email

    click_on "Create Agent"

    assert_text "Agent was successfully created"
    assert_selector "h1", text: "Agents"
  end

  test "trying to create an agent with invalid data" do
    visit agents_url
    click_on "New Agent"

    fill_in "Name", with: ""
    fill_in "Email", with: ""

    click_on "Create Agent"

    assert_text "2 errors prohibited this agent from being saved:"
    assert_selector ".error", text: "Name can't be blank"
    assert_selector ".error", text: "Email can't be blank"
  end
end
