require "rails_helper"

RSpec.describe "Items", type: :request do
  describe "GET /items" do
    it "returns a successful response" do
      get items_path

      expect(response).to have_http_status(:ok)
    end

    it "allows guests to browse found items" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost and Found")
    end

    it "accepts a keyword search" do
      get items_path, params: { keyword: "Earbuds" }

      expect(response).to have_http_status(:ok)
    end

    it "handles a search with no matching items" do
      get items_path, params: {
        keyword: "NonexistentItem123456"
      }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(
        "No matching items were found."
      )
    end
  end
end
