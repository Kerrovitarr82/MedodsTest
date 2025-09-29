class CreateBmrRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :bmr_records do |t|
      t.references :patient, null: false, foreign_key: true
      t.decimal :value
      t.string :formula

      t.timestamps
    end
    add_foreign_key :bmr_records, :patients, on_delete: :cascade
  end
end
