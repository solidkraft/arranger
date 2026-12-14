require "rails_helper"

RSpec.describe When do
  let(:ten_o_clock) { Time.utc(2026, 12, 14, 10, 0) }

  describe "initialization" do
    context "when starting date/time is an ISO 8601 text" do
      it "returns starting date/time in UTC" do
        result = When("2026-12-14T07:00:00-03:00")

        expect(result.starts_at).to eq(ten_o_clock)
        expect(result.starts_at).to be_utc
      end
    end

    context "when starting date/time is a time value" do
      it "accepts Time, DateTime and time with zone" do
        expect(When(ten_o_clock).starts_at).to eq(ten_o_clock)
        expect(When(ten_o_clock.to_datetime).starts_at).to eq(ten_o_clock)
        expect(When(ten_o_clock.in_time_zone("Buenos Aires")).starts_at).to eq(ten_o_clock)
      end
    end

    context "when it is already a When" do
      it "returns the same object" do
        starts_at = When(ten_o_clock)

        expect(When(starts_at)).to equal(starts_at)
      end
    end

    context "when starting date/time is not a time" do
      it "returns exceptional value" do
        result = When(nil)

        expect(result).to be_exceptional
        expect(result.reason).to eq("Unrecognized time format")
        expect(result.class).to eq(ExceptionalValue)
      end
    end

    context "when the text is not ISO 8601" do
      it "returns exceptional value keeping the text" do
        result = When("starts_at")

        expect(result).to be_exceptional
        expect(result.reason).to eq("Time is not ISO 8601")
        expect(result.to_s).to eq("starts_at")
      end
    end
  end

  it "is equal to another When for the same instant" do
    expect(When(ten_o_clock)).to eq(When("2026-12-14T10:00:00Z"))
    expect(When(ten_o_clock).hash).to eq(When("2026-12-14T10:00:00Z").hash)
    expect(When(ten_o_clock)).not_to eq(When(ten_o_clock + 1))
  end

  it "is immutable, not exceptional and readable" do
    starts_at = When(ten_o_clock)

    expect(starts_at).to be_frozen
    expect(starts_at).not_to be_exceptional
    expect(starts_at.to_s).to eq("2026-12-14T10:00:00Z")
    expect(starts_at.inspect).to eq("When(2026-12-14T10:00:00Z)")
  end

  describe "#lasting" do
    it "returns the period covered for a number of minutes" do
      result = When(ten_o_clock).lasting(30)

      expect(result).to eq(ten_o_clock...Time.utc(2026, 12, 14, 10, 30))
    end
  end
end
