class PatientsController < ApplicationController
  before_action :set_patient, only: %i[ show update destroy ]

  # GET /patients
  def index
    @patients = Patient.all

    render json: @patients, include: :doctors
  end

  # GET /patients/1
  def show
    render json: @patient, include: :doctors
  end

  # POST /patients
  def create
    @patient = Patient.new(patient_params)

    if @patient.save
      sync_doctors if params[:patient][:doctor_ids].present?
      render json: @patient.reload, include: :doctors, status: :created, location: @patient
    else
      render json: @patient.errors, status: :unprocessable_content
    end
  end

  # PATCH/PUT /patients/1
  def update
    if @patient.update(patient_params)
      sync_doctors if params[:patient][:doctor_ids].present?
      render json: @patient.reload, include: :doctors
    else
      render json: @patient.errors, status: :unprocessable_content
    end
  end

  # DELETE /patients/1
  def destroy
    @patient.doctors.clear
    @patient.destroy!
  end

  # GET /patients/search
  # Параметры запроса:
  #   full_name, gender, start_age, end_age, limit, offset
  def search
    patients = Patient
                 .by_full_name(params[:full_name])
                 .by_gender(params[:gender])
                 .by_age_range(params[:start_age], params[:end_age])
    limit = (params[:limit] || 20).to_i
    offset = (params[:offset] || 0).to_i
    patients = patients.limit(limit).offset(offset)

    render json: patients, include: :doctors
  end

  private
    # Use callbacks to share common setup or constraints between actions.
  def set_patient
    @patient = Patient.includes(:doctors).find(params.expect(:id))
  end

  # Only allow a list of trusted parameters through.
  def patient_params
    params.require(:patient).permit(
      :first_name, :last_name, :middle_name, :birthday,
      :gender, :height, :weight
    )
  end

  def sync_doctors
    doctor_ids = params[:patient][:doctor_ids]
    if doctor_ids.is_a?(Array)
      valid_doctor_ids = Doctor.where(id: doctor_ids).pluck(:id)
      @patient.doctor_ids = valid_doctor_ids
    end
  end
end
