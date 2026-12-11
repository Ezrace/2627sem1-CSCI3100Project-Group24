require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let!(:user) do
    User.create!(
      name: "Test Claimant",
      email: "session-test@example.com",
      password: "TestPassword123!",
      password_confirmation: "TestPassword123!",
      role: "claimant"
    )
  end

  describe "GET /login" do
    it "displays the login page" do
      get login_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /login" do
    it "authenticates valid credentials" do
      post login_path, params: {
        email: user.email,
        password: "TestPassword123!"
      }

      expect(response).to redirect_to(root_path)

      follow_redirect!

      expect(response.body).to include("My Claims")
    end

    it "rejects an incorrect password" do
      post login_path, params: {
        email: user.email,
        password: "incorrect-password"
      }

      expect(response).to have_http_status(422)
      expect(response.body).to include(
        "Invalid email or password."
      )
    end

    it "rejects an unknown email address" do
      post login_path, params: {
        email: "unknown@example.com",
        password: "TestPassword123!"
      }

      expect(response).to have_http_status(422)
    end
  end

  describe "DELETE /logout" do
    it "terminates the authenticated session" do
      post login_path, params: {
        email: user.email,
        password: "TestPassword123!"
      }

      delete logout_path

      expect(response).to redirect_to(root_path)

      get claims_path

      expect(response).to redirect_to(login_path)
    end
  end
end
