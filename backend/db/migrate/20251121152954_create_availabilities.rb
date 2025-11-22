class CreateAvailabilities < ActiveRecord::Migration[8.1]
  def change
    create_table :availabilities do |t|
      t.references :doctor, null: false, foreign_key: { to_table: :users }
      t.datetime :start_time
      t.datetime :end_time

      t.timestamps
    end
  end
end
