class AccountRecord < ApplicationRecord
  self.table_name = "accounts"

  belongs_to :organization, class_name: "OrganizationRecord"
end
