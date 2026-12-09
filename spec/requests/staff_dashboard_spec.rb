require "rails_helper"

RSpec.describe "Staff Dashboard", type: :request do
  let!(:library) do
    Facility.create!(name: "University Library", location: "Central Campus")
  end

  let!(:sports_centre) do
    Facility.create!(name: "Sports Centre", location: "Sports Complex")
  end

  let!(:staff_user) do
    User.create!(
      name: "Staff Member",
      email: "staff@example.com",
      password: "Password123!",
      role: "staff",
      facility: library
    )
  end

  let!(:admin_user) do
    User.create!(
      name: "Admin User",
      email: "admin@example.com",
      password: "Password123!",
      role: "admin"
    )
  end

  let!(:claimant_user) do
    User.create!(
      name: "Claimant",
      email: "claimant@example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: "Password123!" }
    follow_redirect! if response.redirect?
  end

  it "allows staff to access the dashboard" do
    sign_in(staff_user)
    get staff_root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("University Library")
  end

  it "allows admin to access the dashboard" do
    sign_in(admin_user)
    get staff_root_path

    expect(response).to have_http_status(:ok)
  end

  it "redirects claimants away from the dashboard" do
    sign_in(claimant_user)
    get staff_root_path

    expect(response).to redirect_to(root_path)
    expect(response).to have_http_status(:found)
  end

  it "redirects unauthenticated users to login" do
    get staff_root_path

    expect(response).to redirect_to(login_path)
  end

  it "shows facility-specific stats for staff" do
    Item.create!(
      title: "Lost Book",
      description: "Found near circulation desk",
      category: "Books",
      found_at: Time.current,
      facility: library,
      status: "available"
    )

    Item.create!(
      title: "Lost Tennis Racket",
      description: "Found on court 3",
      category: "Sports Equipment",
      found_at: Time.current,
      facility: sports_centre,
      status: "available"
    )

    sign_in(staff_user)
    get staff_root_path

    expect(response.body).to include("Available Items")
    expect(response.body).to include("1")
  end
end
