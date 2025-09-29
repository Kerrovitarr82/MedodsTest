class BmiController < ApplicationController
  def calculate
    patient = Patient.find_by(id: params[:patient_id])
    render json: { error: "Patient not found" }, status: :not_found unless patient
    response = BmiService.calculate(patient)
    if response.success?
      render json: response.data
    else
      render json: { error: response.error }, status: :bad_request
    end
  end
end
