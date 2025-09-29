# frozen_string_literal: true

module SwaggerSchemas
  PATIENT_SCHEMA = {
    type: :object,
    properties: {
      id: { type: :integer },
      first_name: { type: :string },
      last_name: { type: :string },
      middle_name: { type: :string, nullable: true },
      birthday: { type: :string, format: 'date' },
      gender: { type: :string },
      height: { type: :number, nullable: true },
      weight: { type: :number, nullable: true },
      created_at: { type: :string, format: 'date-time' },
      updated_at: { type: :string, format: 'date-time' },
      doctors: {
        type: :array,
        items: {
          type: :object,
          properties: {
            id: { type: :integer },
            first_name: { type: :string },
            last_name: { type: :string },
            middle_name: { type: :string, nullable: true }
          }
        }
      }
    }
  }.freeze

  DOCTOR_SCHEMA = {
    type: :object,
    properties: {
      id: { type: :integer },
      first_name: { type: :string },
      last_name: { type: :string },
      middle_name: { type: :string, nullable: true },
      created_at: { type: :string, format: 'date-time' },
      updated_at: { type: :string, format: 'date-time' },
      patients: {
        type: :array,
        items: {
          type: :object,
          properties: {
            id: { type: :integer },
            first_name: { type: :string },
            last_name: { type: :string },
            middle_name: { type: :string, nullable: true },
            birthday: { type: :string, format: 'date' },
            gender: { type: :string },
            height: { type: :number, nullable: true },
            weight: { type: :number, nullable: true }
          }
        }
      }
    }
  }.freeze
end
