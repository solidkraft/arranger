require "rails_helper"

RSpec.describe Who do
  describe "initialization" do
    context "when valid" do
      it "returns host and invitees of the event" do
        who = Who(host: "organizer", invitees: ["invitee"])

        expect(who.host).to eq("organizer")
        expect(who.invitees).to eq(["invitee"])
      end
    end

    context "when invitees are missing" do
      it "returns exceptional value" do
        result = Who(host: "organizer", invitees: nil)

        expect(result).to be_exceptional
        expect(result.reason).to eq("Missing host or invitees")
      end
    end

    context "when host is missing" do
      it "returns exceptional value" do
        result = Who(host: nil, invitees: ["invitee"])

        expect(result).to be_exceptional
      end
    end
  end

  it "is an immutable value compared by its content" do
    who = Who(host: "organizer", invitees: ["invitee"])

    expect(who).to eq(Who(host: "organizer", invitees: ["invitee"]))
    expect(who).to be_frozen
    expect(who).not_to be_exceptional
  end
end
