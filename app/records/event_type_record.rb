class EventTypeRecord < ApplicationRecord
  self.table_name = "event_types"

  belongs_to :calendar, class_name: "CalendarRecord"
end
