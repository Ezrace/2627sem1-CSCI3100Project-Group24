require "rails_helper"

RSpec.describe "User Registration", type: :request do
  let!(:library) do
    Facility.create!(name: "University Library", location: "Central Campus")
  end

  describe "GET /register" do
    it "shows the registration form" do
      get register_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create Account")
    end
  end

  describe "POST /register" do
    let(:valid_params) do
      {
        user: {
          name: "New User",
          email: "newuser@example.com",
          password: "Password123!",
          password_confirmation: "Password123!",
          role: "claimant"
        }
      }
    end

    it "creates a new claimant account" do
      expect do
        post register_path, params: valid_params
      end.to change(User, :count).by(1)

      expect(User.last.role).to eq("claimant")
      expect(User.last.facility).to be_nil
      expect(response).to redirect_to(login_path)
    end

    it "rejects duplicate email" do
      User.create!(
        name: "Existing User",
        email: "newuser@example.com",
        password: "Password123!",
        role: "claimant"
      )

      expect do
        post register_path, params: valid_params
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "rejects invalid params" do
      expect do
        post register_path, params: { user: { name: "", email: "", password: "" } }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
