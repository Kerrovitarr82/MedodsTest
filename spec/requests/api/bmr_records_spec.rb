require 'swagger_helper'

RSpec.describe 'BMR Records API', type: :request do
  path '/bmr/calculate' do
    post 'Calculate BMR and create a record' do
      tags 'BMR Records'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :patient_id, in: :query, type: :integer, required: true, description: 'Patient ID'
      parameter name: :formula, in: :query, type: :string, required: true, description: 'Formula for calculation (mifflin or harris_benedict)'

      response '200', 'BMR successfully calculated' do
        schema type: :object,
               properties: {
                 id: { type: :integer },
                 value: { type: :number, format: :float },
                 formula: { type: :string },
                 patient_id: { type: :integer },
                 created_at: { type: :string, format: :'date-time' }
               },
               required: %w[id value formula patient_id created_at]

        run_test!
      end

      response '400', 'Invalid parameters' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               },
               required: ['error']

        run_test!
      end

      response '404', 'Patient not found' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               },
               required: ['error']

        run_test!
      end

      response '500', 'Internal server error' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               },
               required: ['error']

        run_test!
      end
    end
  end

  path '/bmr/history' do
    get 'Get BMR calculation history for a patient' do
      tags 'BMR Records'
      produces 'application/json'
      parameter name: :patient_id, in: :query, type: :integer, required: true, description: 'Patient ID'
      parameter name: :limit, in: :query, type: :integer, required: false, description: 'Number of records (default 10)'
      parameter name: :offset, in: :query, type: :integer, required: false, description: 'Offset (default 0)'

      response '200', 'History retrieved successfully' do
        schema type: :array,
               items: {
                 type: :object,
                 properties: {
                   id: { type: :integer },
                   value: { type: :number, format: :float },
                   formula: { type: :string },
                   patient_id: { type: :integer },
                   created_at: { type: :string, format: :'date-time' }
                 },
                 required: %w[id value formula patient_id created_at]
               }

        run_test!
      end

      response '404', 'Patient not found' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               },
               required: ['error']

        run_test!
      end
    end
  end
end

