# frozen_string_literal: true

class CreateDiscourseRfdTables < ActiveRecord::Migration[8.0]
  def change
    create_table :discourse_rfd_rfds do |t|
      t.integer :topic_id, null: false
      t.integer :number, null: false
      t.integer :state, null: false, default: 0
      t.bigint :superseded_by_id
      t.datetime :state_changed_at
      t.timestamps
    end

    add_index :discourse_rfd_rfds, :topic_id, unique: true
    add_index :discourse_rfd_rfds, :number, unique: true
    add_index :discourse_rfd_rfds, :superseded_by_id

    create_table :discourse_rfd_cosponsors do |t|
      t.bigint :rfd_id, null: false
      t.integer :user_id, null: false
      t.timestamps
    end

    add_index :discourse_rfd_cosponsors, %i[rfd_id user_id], unique: true
    add_index :discourse_rfd_cosponsors, :user_id
  end
end
