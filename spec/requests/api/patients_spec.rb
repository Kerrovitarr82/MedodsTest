# spec/integration/patients_spec.rb
require 'swagger_helper'

RSpec.describe 'Patients API', type: :request do
  path '/patients' do
    get 'List all patients' do
      tags 'Patients'
      produces 'application/json'

      response '200', 'patients found' do
        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test!
      end
    end

    post 'Create a patient' do
      tags 'Patients'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :patient, in: :body, schema: {
        type: :object,
        properties: {
          patient: {
            type: :object,
            properties: {
              first_name: { type: :string },
              last_name: { type: :string },
              middle_name: { type: :string },
              birthday: { type: :string, format: 'date' },
              gender: { type: :string, enum: ['male', 'female'] },
              height: { type: :number },
              weight: { type: :number },
              doctor_ids: {
                type: :array,
                items: { type: :integer },
                description: 'Array of doctor IDs'
              }
            },
            required: %w[first_name last_name birthday gender]
          }
        },
        required: ['patient']
      }

      response '201', 'patient created' do
        let!(:doctor1) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let!(:doctor2) { Doctor.create(first_name: 'Bob', last_name: 'Johnson') }
        let(:patient) {
          {
            patient: {
              first_name: 'John',
              last_name: 'Doe',
              birthday: '1990-01-01',
              gender: 'male',
              height: 180,
              weight: 75,
              doctor_ids: [doctor1.id, doctor2.id]
            }
          }
        }

        schema SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['doctors'].length).to eq(2)
        end
      end

      response '422', 'invalid request' do
        let(:patient) { { patient: { first_name: '' } } }
        run_test!
      end
    end
  end

  path '/patients/{id}' do
    parameter name: :id, in: :path, type: :integer, description: 'Patient ID'

    get 'Retrieve a patient' do
      tags 'Patients'
      produces 'application/json'

      response '200', 'patient found' do
        let!(:doctor) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let(:patient_record) { Patient.create(first_name: 'John', last_name: 'Doe', birthday: '1990-01-01', gender: 'male') }
        let(:id) {
          patient_record.doctors << doctor
          patient_record.id
        }

        schema SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['doctors']).to be_present
        end
      end

      response '404', 'patient not found' do
        let(:id) { 0 }
        run_test!
      end
    end

    patch 'Update a patient' do
      tags 'Patients'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :patient, in: :body, schema: {
        type: :object,
        properties: {
          patient: {
            type: :object,
            properties: {
              first_name: { type: :string },
              last_name: { type: :string },
              middle_name: { type: :string },
              birthday: { type: :string, format: 'date' },
              gender: { type: :string, enum: ['male', 'female'] },
              height: { type: :number },
              weight: { type: :number },
              doctor_ids: {
                type: :array,
                items: { type: :integer },
                description: 'Array of doctor IDs to replace existing doctors'
              }
            }
          }
        }
      }

      response '200', 'patient updated' do
        let!(:doctor1) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let!(:doctor2) { Doctor.create(first_name: 'Bob', last_name: 'Johnson') }
        let(:patient_record) { Patient.create(first_name: 'John', last_name: 'Doe', birthday: '1990-01-01', gender: 'male') }
        let(:id) { patient_record.id }
        let(:patient) {
          {
            patient: {
              height: 185,
              doctor_ids: [doctor1.id, doctor2.id]
            }
          }
        }

        schema SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['height']).to eq(185)
          expect(data['doctors'].length).to eq(2)
        end
      end

      response '422', 'invalid request' do
        let(:id) { Patient.create(first_name: 'John', last_name: 'Doe', birthday: '1990-01-01', gender: 'male').id }
        let(:patient) { { patient: { birthday: 'invalid-date' } } }
        run_test!
      end
    end

    delete 'Delete a patient' do
      tags 'Patients'

      response '204', 'patient deleted' do
        let(:id) { Patient.create(first_name: 'John', last_name: 'Doe', birthday: '1990-01-01', gender: 'male').id }
        run_test!
      end

      response '404', 'patient not found' do
        let(:id) { 0 }
        run_test!
      end
    end
  end

  path '/patients/search' do
    get 'Search patients' do
      tags 'Patients'
      produces 'application/json'
      parameter name: :full_name, in: :query, type: :string, description: 'Full name of patient (partial match)'
      parameter name: :gender, in: :query, type: :string, schema: { type: :string, enum: ['male', 'female'] }
      parameter name: :start_age, in: :query, type: :integer, description: 'Minimum age'
      parameter name: :end_age, in: :query, type: :integer, description: 'Maximum age'
      parameter name: :limit, in: :query, type: :integer, description: 'Number of results (default: 20)'
      parameter name: :offset, in: :query, type: :integer, description: 'Offset for pagination (default: 0)'

      # Тест 1: Без параметров - возвращает всех пациентов
      response '200', 'all patients found' do
        let!(:doctor) { Doctor.create(first_name: 'Anna', last_name: 'Smith') }
        let!(:patient1) {
          p = Patient.create(
            first_name: 'John',
            last_name: 'Doe',
            birthday: '1990-01-01',
            gender: 'male',
            height: 180,
            weight: 75
          )
          p.doctors << doctor
          p
        }
        let!(:patient2) {
          Patient.create(
            first_name: 'Jane',
            last_name: 'Smith',
            birthday: '1995-05-15',
            gender: 'female',
            height: 165,
            weight: 60
          )
        }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(2)
        end
      end

      # Тест 2: Фильтр по полу (male)
      response '200', 'male patients found' do
        let!(:patient1) {
          Patient.create(
            first_name: 'John',
            last_name: 'Doe',
            birthday: '1990-01-01',
            gender: 'male',
            height: 180,
            weight: 75
          )
        }
        let!(:patient2) {
          Patient.create(
            first_name: 'Jane',
            last_name: 'Smith',
            birthday: '1995-05-15',
            gender: 'female',
            height: 165,
            weight: 60
          )
        }

        # Задаем параметр gender
        let(:gender) { 'male' }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(1)
          expect(data.first['gender']).to eq('male')
        end
      end

      # Тест 3: Фильтр по полному имени
      response '200', 'patients found by name' do
        let!(:patient1) {
          Patient.create(
            first_name: 'John',
            last_name: 'Doe',
            birthday: '1990-01-01',
            gender: 'male'
          )
        }
        let!(:patient2) {
          Patient.create(
            first_name: 'Jane',
            last_name: 'Smith',
            birthday: '1995-05-15',
            gender: 'female'
          )
        }

        # Задаем параметр full_name
        let(:full_name) { 'John' }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(1)
          expect(data.first['first_name']).to eq('John')
        end
      end

      # Тест 4: Фильтр по возрасту
      response '200', 'patients found by age range' do
        let!(:patient1) {
          Patient.create(
            first_name: 'John',
            last_name: 'Doe',
            birthday: 25.years.ago.to_date, # 25 лет
            gender: 'male'
          )
        }
        let!(:patient2) {
          Patient.create(
            first_name: 'Jane',
            last_name: 'Smith',
            birthday: 35.years.ago.to_date, # 35 лет
            gender: 'female'
          )
        }

        # Задаем параметры возраста
        let(:start_age) { 20 }
        let(:end_age) { 30 }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(1)
          expect(data.first['first_name']).to eq('John')
        end
      end

      # Тест 5: Пагинация
      response '200', 'paginated patients' do
        let!(:patients) {
          5.times do |i|
            Patient.create(
              first_name: "Patient#{i}",
              last_name: 'Test',
              birthday: '1990-01-01',
              gender: 'male'
            )
          end
        }

        # Задаем параметры пагинации
        let(:limit) { 2 }
        let(:offset) { 1 }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(2)
        end
      end

      # Тест 6: Комбинация фильтров
      response '200', 'patients found with multiple filters' do
        let!(:patient1) {
          Patient.create(
            first_name: 'John',
            last_name: 'Doe',
            birthday: 25.years.ago.to_date,
            gender: 'male'
          )
        }
        let!(:patient2) {
          Patient.create(
            first_name: 'Jane',
            last_name: 'Smith',
            birthday: 25.years.ago.to_date,
            gender: 'female'
          )
        }

        # Задаем несколько параметров одновременно
        let(:gender) { 'male' }
        let(:start_age) { 20 }
        let(:end_age) { 30 }

        schema type: :array,
               items: SwaggerSchemas::PATIENT_SCHEMA

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(1)
          expect(data.first['first_name']).to eq('John')
          expect(data.first['gender']).to eq('male')
        end
      end
    end
  end
end