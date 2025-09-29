# spec/integration/bmi_spec.rb
require 'swagger_helper'

RSpec.describe 'BMI API', type: :request do
  path '/bmi/calculate' do
    get 'Calculate BMI for a patient' do
      tags 'BMI'
      produces 'application/json'
      parameter name: :patient_id, in: :query, type: :integer, required: true, description: 'Patient ID'

      response '200', 'BMI calculated successfully' do
        let(:patient_record) { Patient.create(
          first_name: 'John',
          last_name: 'Doe',
          birthday: '1990-01-01',
          gender: 'male',
          height: 180,
          weight: 75
        )}
        let(:patient_id) { patient_record.id }

        schema type: :object,
               properties: {
                 category: { type: :string, example: 'Normal weight' },
                 bmi: { type: :number, example: 23.15 },
                 height: { type: :number },
                 weight: { type: :number }
               }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['bmi']).to be_present
          expect(data['category']).to be_present
        end
      end

      response '404', 'patient not found' do
        let(:patient_id) { 0 }

        schema type: :object,
               properties: {
                 error: { type: :string, example: 'Patient not found' }
               }

        run_test!
      end

      response '400', 'bad request - missing height or weight' do
        let(:patient_record) { Patient.create(
          first_name: 'John',
          last_name: 'Doe',
          birthday: '1990-01-01',
          gender: 'male',
          height: nil,
          weight: nil
        )}
        let(:patient_id) { patient_record.id }

        schema type: :object,
               properties: {
                 error: { type: :string, example: 'Height and weight are required' }
               }

        run_test!
      end
    end
  end
end
