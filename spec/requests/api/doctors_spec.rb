# spec/integration/doctors_spec.rb
require 'swagger_helper'

RSpec.describe 'Doctors API', type: :request do
  path '/doctors' do
    get 'List all doctors' do
      tags 'Doctors'
      produces 'application/json'

      response '200', 'doctors found' do
        schema type: :array,
               items: SwaggerSchemas::DOCTOR_SCHEMA
        run_test!
      end
    end

    post 'Create a doctor' do
      tags 'Doctors'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          doctor: {
            type: :object,
            properties: {
              first_name: { type: :string },
              last_name: { type: :string },
              middle_name: { type: :string }
            },
            required: %w[first_name last_name]
          }
        },
        required: ['doctor']
      }

      response '201', 'doctor created' do
        let(:doctor) {
          {
            doctor: {
              first_name: 'Anna',
              last_name: 'Smith',
              middle_name: 'Marie'
            }
          }
        }

        schema type: :object,
               properties: {
                 id: { type: :integer },
                 first_name: { type: :string },
                 last_name: { type: :string },
                 middle_name: { type: :string, nullable: true },
                 created_at: { type: :string, format: 'date-time' },
                 updated_at: { type: :string, format: 'date-time' }
               }

        run_test!
      end

      response '422', 'invalid request' do
        let(:doctor) { { doctor: { first_name: '' } } }
        run_test!
      end
    end
  end

  path '/doctors/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'Doctor ID'

    get 'Retrieve a doctor' do
      tags 'Doctors'
      produces 'application/json'

      response '200', 'doctor found' do
        let!(:patient) { Patient.create(first_name: 'John', last_name: 'Doe', birthday: '1990-01-01', gender: 'male') }
        let(:doctor_record) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let(:id) {
          doctor_record.patients << patient
          doctor_record.id
        }

        schema SwaggerSchemas::DOCTOR_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['patients']).to be_present
        end
      end

      response '404', 'doctor not found' do
        let(:id) { 0 }
        run_test!
      end
    end

    patch 'Update a doctor' do
      tags 'Doctors'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          doctor: {
            type: :object,
            properties: {
              first_name: { type: :string },
              last_name: { type: :string },
              middle_name: { type: :string }
            }
          }
        }
      }

      response '200', 'doctor updated' do
        let(:doctor_record) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let(:id) { doctor_record.id }
        let(:doctor) {
          {
            doctor: {
              first_name: 'Ane'
            }
          }
        }

        schema type: :object,
               properties: {
                 id: { type: :integer },
                 first_name: { type: :string },
                 last_name: { type: :string },
                 middle_name: { type: :string, nullable: true },
                 created_at: { type: :string, format: 'date-time' },
                 updated_at: { type: :string, format: 'date-time' }
               }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['first_name']).to eq('Ane')
        end
      end

      response '422', 'invalid request' do
        let(:id) { Doctor.create(first_name: 'Anna', last_name: 'Smith').id }
        let(:doctor) { { doctor: { first_name: '' } } }
        run_test!
      end
    end

    delete 'Delete a doctor' do
      tags 'Doctors'

      response '204', 'doctor deleted' do
        let(:id) { Doctor.create(first_name: 'Anna', last_name: 'Smith').id }
        run_test!
      end

      response '404', 'doctor not found' do
        let(:id) { 0 }
        run_test!
      end
    end
  end

  path '/doctors/paginate' do
    get 'Get paginated doctors' do
      tags 'Doctors'
      produces 'application/json'
      parameter name: :limit, in: :query, type: :integer, description: 'Number of results (default: 20)'
      parameter name: :offset, in: :query, type: :integer, description: 'Offset for pagination (default: 0)'

      response '200', 'doctors found' do
        schema type: :array,
               items: SwaggerSchemas::DOCTOR_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data).to be_an(Array)
        end
      end
    end
  end
end