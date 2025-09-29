class DoctorsController < ApplicationController
  before_action :set_doctor, only: %i[ show update destroy ]

  # GET /doctors
  def index
    @doctors = Doctor.all

    render json: @doctors, include: :patients
  end

  # GET /doctors/1
  def show
    render json: @doctor, include: :patients
  end

  # POST /doctors
  def create
    @doctor = Doctor.new(doctor_params)

    if @doctor.save
      render json: @doctor, status: :created, location: @doctor
    else
      render json: @doctor.errors, status: :unprocessable_content
    end
  end

  # PATCH/PUT /doctors/1
  def update
    if @doctor.update(doctor_params)
      render json: @doctor
    else
      render json: @doctor.errors, status: :unprocessable_content
    end
  end

  # DELETE /doctors/1
  def destroy
    @doctor.patients.clear
    @doctor.destroy!
  end

  # GET /doctors?limit=2&offset=0
  def paginate
    limit = (params[:limit] || 20).to_i
    offset = (params[:offset] || 0).to_i
    doctors = Doctor.limit(limit).offset(offset)

    render json: doctors, include: :patients
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_doctor
      @doctor = Doctor.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def doctor_params
      params.require(:doctor).permit(:first_name, :last_name, :middle_name)
    end
end
