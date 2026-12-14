class EventSerializer
  include JSONAPI::Serializer

  attribute(:starts_at) { |event| event.when.to_s }
  attribute(:location) { |event| event.where.to_s }
end
