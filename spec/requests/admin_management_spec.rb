require "rails_helper"

RSpec.describe "Administrator management", type: :request do
  let(:facility) { Facility.create!(name: "Library", location: "Campus") }

  def login_as(role)
    user = User.create!(name: "Demo", email: "#{role}@example.com", role: role,
                        password: "TestOnly123!", facility: role == "staff" ? facility : nil)
    post login_path, params: { email: user.email, password: "TestOnly123!" }
  end

  it "lets an administrator create a facility and assign a staff member" do
    login_as("admin")
    get admin_root_path
    expect(response).to have_http_status(:ok)
    post admin_facilities_path, params: { facility: { name: "Sports", location: "Campus" } }
    sports = Facility.find_by!(name: "Sports")
    post admin_users_path, params: { user: { name: "Staff", email: "sports@example.com",
      role: "staff", password: "TestOnly123!", facility_id: sports.id } }
    expect(User.find_by!(email: "sports@example.com").facility).to eq(sports)
    delete admin_facility_path(sports)
    expect(Facility.exists?(sports.id)).to be(true)
    get admin_audit_logs_path
    expect(response).to have_http_status(:ok)
  end

  it "redirects a guest to login" do
    get admin_users_path
    expect(response).to redirect_to(login_path)
  end

  it "rejects staff account creation through the administrator endpoint by a non-admin" do
    login_as("staff")
    expect {
      post admin_users_path, params: { user: { name: "Another", role: "admin",
        email: "another@example.com", password: "TestOnly123!" } }
    }.not_to change(User, :count)
    expect(response).to redirect_to(root_path)
  end
end
