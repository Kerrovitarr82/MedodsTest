require "test_helper"

class BmrRecordsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @bmr_record = bmr_records(:one)
  end

  test "should get index" do
    get bmr_records_url, as: :json
    assert_response :success
  end

  test "should create bmr_record" do
    assert_difference("BmrRecord.count") do
      post bmr_records_url, params: { bmr_record: { formula: @bmr_record.formula, patient_id: @bmr_record.patient_id, value: @bmr_record.value } }, as: :json
    end

    assert_response :created
  end

  test "should show bmr_record" do
    get bmr_record_url(@bmr_record), as: :json
    assert_response :success
  end

  test "should update bmr_record" do
    patch bmr_record_url(@bmr_record), params: { bmr_record: { formula: @bmr_record.formula, patient_id: @bmr_record.patient_id, value: @bmr_record.value } }, as: :json
    assert_response :success
  end

  test "should destroy bmr_record" do
    assert_difference("BmrRecord.count", -1) do
      delete bmr_record_url(@bmr_record), as: :json
    end

    assert_response :no_content
  end
end
