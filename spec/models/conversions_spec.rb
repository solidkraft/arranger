require "rails_helper"

RSpec.describe Conversions do
  it "does not add its functions to every object" do
    expect(Object.private_method_defined?(:When)).to eq(false)
    expect(Object.private_method_defined?(:Where)).to eq(false)
    expect(Object.private_method_defined?(:What)).to eq(false)
    expect(Object.private_method_defined?(:Who)).to eq(false)
  end

  it "can be called on the module" do
    expect(Conversions.Where("Room 4")).to eq(Where["Room 4"])
  end
end
