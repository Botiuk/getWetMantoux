# frozen_string_literal: true

class AddSurnameToDoctors < ActiveRecord::Migration[7.2]
  def change
    change_table :doctors, bulk: true do |t|
      t.string :doctor_first_name
      t.string :doctor_middle_name
      t.string :doctor_last_name
    end
  end
end
