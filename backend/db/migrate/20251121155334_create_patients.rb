class CreatePatients < ActiveRecord::Migration[8.1]
  def change
    create_table :patients do |t|
      t.references :user, null: false, foreign_key: true
      t.date :birthdate
      t.string :phone

      t.timestamps
    end
  end
end
