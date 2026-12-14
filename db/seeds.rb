# A calendar to try the API with. Safe to run more than once.
organization = OrganizationRecord.find_or_create_by!(name: "Default") do |record|
  record.bio = "..."
  record.location = "Location"
end

account = AccountRecord.find_or_create_by!(email: "email@email.com") do |record|
  record.name = "Name"
  record.organization = organization
end

calendar = CalendarRecord.find_or_create_by!(account: account, organization: organization)

[["Intro call", 30, 0], ["Consultation", 60, 40]].each do |name, duration, cost|
  EventTypeRecord.find_or_create_by!(calendar: calendar, name: name) do |record|
    record.duration = duration
    record.cost = cost
  end
end

puts "Calendar #{calendar.id}"
calendar.event_types.each { |type| puts "  #{type.name} (#{type.duration} min): #{type.id}" }
