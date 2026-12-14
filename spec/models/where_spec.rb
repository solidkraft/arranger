require "rails_helper"

RSpec.describe Where do
  describe "initialization" do
    context "when location is valid" do
      it "returns location" do
        location = "location"
        where = Where(location)

        expect(where.location).to eq(location)
      end
    end

    context "when it is already a Where" do
      it "returns the same object" do
        where = Where("location")

        expect(Where(where)).to equal(where)
      end
    end

    context "when location is invalid" do
      it "returns exceptional value" do
        result = Where(nil)

        expect(result).to be_exceptional
        expect(result.reason).to eq("Unrecognized location")
      end
    end
  end

  it "is equal to another Where for the same location" do
    expect(Where("Room 4")).to eq(Where("Room 4"))
    expect(Where("Room 4")).not_to eq(Where("Room 5"))
  end

  it "is immutable, not exceptional and readable" do
    where = Where("Room 4")

    expect(where).to be_frozen
    expect(where).not_to be_exceptional
    expect(where.to_s).to eq("Room 4")
    expect(where.inspect).to eq("Where(Room 4)")
  end
end
