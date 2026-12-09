# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
demo_password =
  if Rails.env.production?
    ENV.fetch("DEMO_PASSWORD")
  else
    ENV.fetch("DEMO_PASSWORD", "DemoOnly123!")
  end

library = Facility.find_or_create_by!(
  name: "University Library"
) do |facility|
  facility.location = "Central Campus"
end

sports_centre = Facility.find_or_create_by!(
  name: "Sports Centre"
) do |facility|
  facility.location = "Sports Complex"
end

User.find_or_create_by!(
  email: "claimant@example.com"
) do |user|
  user.name = "Demo Claimant"
  user.password = demo_password
  user.password_confirmation = demo_password
  user.role = "claimant"
end

User.find_or_create_by!(
  email: "library.staff@example.com"
) do |user|
  user.name = "Library Staff"
  user.password = demo_password
  user.password_confirmation = demo_password
  user.role = "staff"
  user.facility = library
end

User.find_or_create_by!(
  email: "sports.staff@example.com"
) do |user|
  user.name = "Sports Centre Staff"
  user.password = demo_password
  user.password_confirmation = demo_password
  user.role = "staff"
  user.facility = sports_centre
end

User.find_or_create_by!(
  email: "admin@example.com"
) do |user|
  user.name = "Demo Administrator"
  user.password = demo_password
  user.password_confirmation = demo_password
  user.role = "admin"
end

[
  {
    title: "Black Wireless Earbuds",
    description: "Wireless earbuds found in the reading area.",
    category: "Electronics",
    facility: library
  },
  {
    title: "Blue Umbrella",
    description: "Foldable umbrella found near the library entrance.",
    category: "Accessories",
    facility: library
  },
  {
    title: "Water Bottle",
    description: "Reusable bottle found near the basketball court.",
    category: "Personal Items",
    facility: sports_centre
  },
  {
    title: "Sports Jacket",
    description: "Dark sports jacket found in the changing area.",
    category: "Clothing",
    facility: sports_centre
  }
].each do |attributes|
  Item.find_or_create_by!(
    title: attributes[:title],
    facility: attributes[:facility]
  ) do |item|
    item.description = attributes[:description]
    item.category = attributes[:category]
    item.found_at = 1.day.ago
    item.status = "available"
  end
end

puts "Demo data created successfully."
puts "Facilities: #{Facility.count}"
puts "Users: #{User.count}"
puts "Items: #{Item.count}"
