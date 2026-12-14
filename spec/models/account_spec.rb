require "rails_helper"

RSpec.describe Account do
  it "exposes its name and email" do
    account = Account.new(name: "Name", email: "email@email.com")

    expect(account.name).to eq("Name")
    expect(account.email).to eq("email@email.com")
  end

  it "is the same account when the id matches" do
    id = SecureRandom.uuid
    account = Account.new(id: id, name: "Name", email: "email@email.com")
    renamed = Account.new(id: id, name: "Other", email: "other@email.com")
    stranger = Account.new(name: "Name", email: "email@email.com")

    expect(account).to eq(renamed)
    expect(account).not_to eq(stranger)
  end

  describe "#calendars" do
    it "returns list of calendars" do
      account = build_account
      calendar = build_calendar(account: account)
      account.calendars << calendar

      result = account.calendars

      expect(result).to include(calendar)
    end
  end
end
