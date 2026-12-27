# Kako je ruta nastala: "tracking" (snimljena u aplikaciji), "manual" (rucno uneta)
# ili "gpx" (uvezena iz GPX fajla). Planinarski rejting racuna samo "tracking" rute.
class AddSourceToHikeRoutes < ActiveRecord::Migration[8.0]
  def up
    add_column :hike_routes, :source, :string, null: false, default: "manual"
    add_index :hike_routes, [:user_id, :source]

    # Popunjavanje postojecih ruta. Rute sa bar 2 GPS tacke su ili snimljene ili uvezene:
    # - GpxImporter ubacuje sve tacke jednim insert_all-om, pa sve imaju ISTI created_at -> "gpx"
    # - tacke iz trackinga stizu jedna po jedna (ili u paketima), pa se created_at razlikuje -> "tracking"
    # Rute bez tacaka ostaju "manual" (podrazumevana vrednost).
    execute <<~SQL
      UPDATE hike_routes AS hr
      SET source = CASE WHEN s.min_created = s.max_created THEN 'gpx' ELSE 'tracking' END
      FROM (
        SELECT hike_route_id,
               MIN(created_at) AS min_created,
               MAX(created_at) AS max_created,
               COUNT(*)        AS cnt
        FROM points
        GROUP BY hike_route_id
      ) AS s
      WHERE s.hike_route_id = hr.id AND s.cnt >= 2
    SQL
  end

  def down
    remove_index :hike_routes, [:user_id, :source]
    remove_column :hike_routes, :source
  end
end
