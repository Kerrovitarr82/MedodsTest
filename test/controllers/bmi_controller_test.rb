require "test_helper"

class BmiControllerTest < ActionDispatch::IntegrationTest
  test "should get calculate" do
    get bmi_calculate_url
    assert_response :success
  end
end
