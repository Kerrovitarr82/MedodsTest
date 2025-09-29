class CreatePatients < ActiveRecord::Migration[8.0]
  def change
    create_table :patients do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :middle_name
      t.date :birthday, null: false
      t.string :gender, null: false
      t.integer :height, null: false
      t.integer :weight, null: false

      t.timestamps
    end
    change_column_default :patients, :middle_name, ""
    change_column_null :patients, :middle_name, false
    add_index :patients, [:first_name, :last_name, :middle_name, :birthday], unique: true, name: "index_patients_on_full_name_and_birthday"
    add_check_constraint :patients, "EXTRACT(YEAR FROM birthday) >= 1900", name: "birthday_min_year"
    add_check_constraint :patients, "height > 0", name: "height_must_be_positive"
    add_check_constraint :patients, "weight > 0", name: "weight_must_be_positive"
    add_check_constraint :patients, "gender IN ('male', 'female')", name: "gender_check"
  end
end
