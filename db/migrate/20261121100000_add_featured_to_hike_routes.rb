class AddFeaturedToHikeRoutes < ActiveRecord::Migration[8.0]
  def change
    # Ručno izdvojene ("izuzetne") rute — admin ih označava; prikazuju se prve u listi.
    add_column :hike_routes, :featured, :boolean, default: false, null: false
    add_column :hike_routes, :featured_at, :datetime
    add_index :hike_routes, :featured
  end
end
