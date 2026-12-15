class CreateSchedulingTables < ActiveRecord::Migration[8.1]
  def change
    enable_extension "btree_gist" unless extension_enabled?("btree_gist")

    create_table :organizations, id: :uuid do |t|
      t.string :name, null: false
      t.text :bio
      t.string :location, null: false
      t.timestamps
    end

    create_table :accounts, id: :uuid do |t|
      t.references :organization, type: :uuid, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false, index: { unique: true }
      t.timestamps
    end

    create_table :calendars, id: :uuid do |t|
      t.references :account, type: :uuid, null: false, foreign_key: true
      t.references :organization, type: :uuid, null: false, foreign_key: true
      t.timestamps
    end

    create_table :event_types, id: :uuid do |t|
      t.references :calendar, type: :uuid, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :duration, null: false, default: 0, comment: "Minutes"
      t.integer :cost, null: false, default: 0
      t.timestamps
    end

    # The id comes from the client, so a retried request cannot create the
    # event twice. `what` and `invitees` are snapshots of value objects.
    create_table :events, id: :uuid, default: nil do |t|
      t.references :calendar, type: :uuid, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.string :location, null: false
      t.jsonb :what, null: false, default: []
      t.jsonb :invitees, null: false, default: []
      t.timestamps

      t.check_constraint "ends_at >= starts_at", name: "events_end_after_start"
      # Two events in one calendar can never take up the same time, even when
      # two requests race. An event with no length has an empty range and
      # collides with nothing, the same rule Calendar#available? applies.
      t.exclusion_constraint "calendar_id WITH =, tsrange(starts_at, ends_at) WITH &&",
        using: :gist, name: "events_no_overlap"
    end
  end
end
