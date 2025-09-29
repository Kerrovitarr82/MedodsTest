class BmrRecordsController < ApplicationController

  def calculate
    patient = Patient.find_by(id: params[:patient_id])
    return render json: { error: "Patient not found" }, status: :not_found unless patient
    formula = params[:formula]
    begin
      bmr_value = BmrService.calculate(patient, formula)
      record = BmrRecord.create!(value: bmr_value, formula: formula, patient: patient)
      render json: record
    rescue ArgumentError => e
      render json: { error: e.message }, status: :bad_request
    rescue StandardError => e
      Rails.logger.error("BMR calculation error: #{e.message}")
      render json: { error: "Unexpected error" }, status: :internal_server_error
    end
  end

  def history
    limit = (params[:limit] || 20).to_i
    offset = (params[:offset] || 0).to_i
    records = BmrRecord.where(patient_id: params[:patient_id]).limit(limit).offset(offset)
    render json: records
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_bmr_record
      @bmr_record = BmrRecord.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def bmr_record_params
      params.expect(bmr_record: [ :patient_id, :value, :formula ])
    end
end
