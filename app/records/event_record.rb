class EventRecord < ApplicationRecord
  self.table_name = "events"

  belongs_to :calendar, class_name: "CalendarRecord"
end
