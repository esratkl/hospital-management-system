class UpdateAppointmentsAndAvailabilities < ActiveRecord::Migration[8.1]
  def change
    # Remove old references to users table
    remove_reference :appointments, :doctor, foreign_key: { to_table: :users }
    remove_reference :appointments, :patient, foreign_key: { to_table: :users }
    remove_reference :availabilities, :doctor, foreign_key: { to_table: :users }

    # Add new references to doctors and patients tables
    add_reference :appointments, :doctor, null: false, foreign_key: true
    add_reference :appointments, :patient, null: false, foreign_key: true
    add_reference :availabilities, :doctor, null: false, foreign_key: true
  end
end
