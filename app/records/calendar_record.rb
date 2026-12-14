class CalendarRecord < ApplicationRecord
  self.table_name = "calendars"

  belongs_to :account, class_name: "AccountRecord"
  belongs_to :organization, class_name: "OrganizationRecord"
  has_many :event_types, class_name: "EventTypeRecord", foreign_key: :calendar_id
  has_many :events, class_name: "EventRecord", foreign_key: :calendar_id
end
