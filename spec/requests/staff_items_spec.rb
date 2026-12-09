require "rails_helper"

RSpec.describe "Staff Items", type: :request do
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

  let!(:other_staff_user) do
    User.create!(
      name: "Other Staff",
      email: "otherstaff@example.com",
      password: "Password123!",
      role: "staff",
      facility: sports_centre
    )
  end

  let!(:item_at_library) do
    Item.create!(
      title: "Lost Book",
      description: "Found near circulation desk",
      category: "Books",
      found_at: Time.current,
      facility: library,
      status: "available"
    )
  end

  let!(:item_at_sports_centre) do
    Item.create!(
      title: "Lost Tennis Racket",
      description: "Found on court 3",
      category: "Sports Equipment",
      found_at: Time.current,
      facility: sports_centre,
      status: "available"
    )
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: "Password123!" }
    follow_redirect! if response.redirect?
  end

  describe "GET /staff/items" do
    it "allows staff to view their facility's items" do
      sign_in(staff_user)
      get staff_items_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
      expect(response.body).not_to include("Lost Tennis Racket")
    end

    it "allows admin to view all items" do
      sign_in(admin_user)
      get staff_items_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
      expect(response.body).to include("Lost Tennis Racket")
    end

    it "redirects unauthenticated users" do
      get staff_items_path

      expect(response).to redirect_to(login_path)
    end
  end

  describe "GET /staff/items/new" do
    it "allows staff to access the new item form" do
      sign_in(staff_user)
      get new_staff_item_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add New Item")
    end

    it "allows admin to access the new item form with facility dropdown" do
      sign_in(admin_user)
      get new_staff_item_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add New Item")
      expect(response.body).to include("Select Facility")
      expect(response.body).to include("University Library")
      expect(response.body).to include("Sports Centre")
    end
  end

  describe "POST /staff/items" do
    let(:valid_params) do
      {
        item: {
          title: "Found Umbrella",
          description: "Black umbrella near entrance",
          category: "Personal Items",
          found_at: Time.current.strftime("%Y-%m-%dT%H:%M"),
          found_location: "Main entrance",
          distinguishing_features: "Navy blue with wooden handle"
        }
      }
    end

    it "creates a new item for the staff's facility" do
      sign_in(staff_user)
      expect do
        post staff_items_path, params: valid_params
      end.to change(Item, :count).by(1)

      new_item = Item.last
      expect(new_item.facility).to eq(library)
      expect(new_item.status).to eq("available")
      expect(new_item.found_location).to eq("Main entrance")
    end

    it "creates an audit log entry" do
      sign_in(staff_user)
      expect do
        post staff_items_path, params: valid_params
      end.to change(AuditLog, :count).by(1)

      expect(AuditLog.last.action).to eq("item_created")
      expect(AuditLog.last.user).to eq(staff_user)
    end

    it "renders new form with errors for invalid params" do
      sign_in(staff_user)
      post staff_items_path, params: { item: { title: "" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("Add New Item")
    end

    it "creates a new item for admin's selected facility" do
      sign_in(admin_user)
      expect do
        post staff_items_path, params: valid_params.merge(
          item: valid_params[:item].merge(facility_id: sports_centre.id)
        )
      end.to change(Item, :count).by(1)

      new_item = Item.last
      expect(new_item.facility).to eq(sports_centre)
      expect(new_item.status).to eq("available")
    end

    it "rejects admin item creation without selecting a facility" do
      sign_in(admin_user)
      post staff_items_path, params: valid_params

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("Add New Item")
    end
  end

  describe "GET /staff/items/:id/edit" do
    it "allows staff to edit their own facility's items" do
      sign_in(staff_user)
      get edit_staff_item_path(item_at_library)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
    end

    it "prevents staff from editing another facility's items" do
      sign_in(staff_user)
      get edit_staff_item_path(item_at_sports_centre)

      expect(response).to redirect_to(root_path)
    end
  end

  describe "PATCH /staff/items/:id" do
    it "allows staff to update their own facility's items" do
      sign_in(staff_user)
      patch staff_item_path(item_at_library),
            params: { item: { title: "Updated Book Title" } }

      expect(response).to redirect_to(staff_items_path)
      expect(item_at_library.reload.title).to eq("Updated Book Title")
    end

    it "prevents staff from updating another facility's items" do
      sign_in(staff_user)
      patch staff_item_path(item_at_sports_centre),
            params: { item: { title: "Hacked Title" } }

      expect(response).to redirect_to(root_path)
      expect(item_at_sports_centre.reload.title).to eq("Lost Tennis Racket")
    end
  end

  describe "DELETE /staff/items/:id" do
    it "allows staff to delete their own facility's items" do
      sign_in(staff_user)
      expect do
        delete staff_item_path(item_at_library)
      end.to change(Item, :count).by(-1)
    end

    it "prevents staff from deleting another facility's items" do
      sign_in(staff_user)
      expect do
        delete staff_item_path(item_at_sports_centre)
      end.not_to change(Item, :count)

      expect(response).to redirect_to(root_path)
    end
  end
end
