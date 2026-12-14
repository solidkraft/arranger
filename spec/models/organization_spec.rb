require "rails_helper"

RSpec.describe Organization do
  describe "#accounts" do
    context "when it has no accounts" do
      it "returns empty list" do
        organization = build_organization

        result = organization.accounts

        expect(result).to be_empty
      end
    end

    context "when an account joins" do
      it "includes the account" do
        organization = build_organization
        account = build_account
        organization.accounts << account

        result = organization.accounts

        expect(result).to include(account)
      end
    end
  end
end
