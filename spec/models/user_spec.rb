require "rails_helper"

RSpec.describe User, type: :model do
  let(:valid_attributes) do
    {
      name: "Test User",
      email: "test@example.com",
      password: "Password123!",
      role: "claimant"
    }
  end

  it "creates a valid claimant without a facility" do
    user = User.new(valid_attributes)

    expect(user).to be_valid
  end

  it "requires staff to belong to a facility" do
    user = User.new(
      valid_attributes.merge(role: "staff")
    )

    expect(user).not_to be_valid
  end

  it "rejects an invalid role" do
    user = User.new(
      valid_attributes.merge(role: "invalid")
    )

    expect(user).not_to be_valid
  end

  it "authenticates a correct password" do
    user = User.create!(valid_attributes)

    expect(user.authenticate("Password123!")).to eq(user)
  end

  it "rejects an incorrect password" do
    user = User.create!(valid_attributes)

    expect(user.authenticate("wrong")).to be_falsey
  end

  it "rejects duplicate email addresses" do
    User.create!(valid_attributes)

    duplicate = User.new(valid_attributes)

    expect(duplicate).not_to be_valid
  end
end
