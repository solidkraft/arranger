require "rails_helper"

RSpec.describe What do
  describe "initialization" do
    context "when valid" do
      it "returns reason or circumstance of the event" do
        what = What("Reason", duration: 30, cost: 40)

        expect(what.circumstance).to eq("Reason")
        expect(what.duration).to eq(30)
        expect(what.cost).to eq(40)
      end

      it "defaults to no duration and no cost" do
        what = What("Reason")

        expect(what.duration).to eq(0)
        expect(what.cost).to eq(0)
      end
    end

    context "when invalid" do
      it "returns exceptional value" do
        result = What(nil)

        expect(result).to be_exceptional
        expect(result.reason).to eq("Missing circumstance")
      end
    end
  end

  it "is an immutable value compared by its content" do
    what = What("Reason", duration: 30)

    expect(what).to eq(What("Reason", duration: 30))
    expect(what).not_to eq(What("Reason", duration: 45))
    expect(what).to be_frozen
    expect(what).not_to be_exceptional
  end
end
