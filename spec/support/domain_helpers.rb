module DomainHelpers
  def build_account(**attributes)
    Account.new(name: "Name", email: "email@email.com", **attributes)
  end

  def build_organization(**attributes)
    Organization.new(name: "Name", bio: "Bio", location: "Location", **attributes)
  end

  def build_calendar(account: build_account, organization: build_organization)
    Calendar.new(account: account, organization: organization)
  end

  def build_event(starts_at:, duration: 30)
    Event.new(
      id: SecureRandom.uuid,
      what: [What("Meeting", duration: duration)],
      starts_at: When(starts_at)
    )
  end
end

RSpec.configure do |config|
  config.include Conversions
  config.include DomainHelpers
end
