SimpleCov.start "rails" do
  enable_coverage :branch

  add_filter "/spec/"
  add_filter "/features/"
  add_filter "/test/"
  add_filter "/config/"
  add_filter "/db/"

  add_group "Models", "app/models"
  add_group "Controllers", "app/controllers"
  add_group "Services", "app/services"
  add_group "Helpers", "app/helpers"

  track_files "app/**/*.rb"
end
