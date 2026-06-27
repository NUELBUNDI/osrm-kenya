# Self-hosted OSRM for Kenya on Railway
# All preprocessing happens at BUILD time, so the image ships ready to serve.
FROM ghcr.io/project-osrm/osrm-backend:latest

# Which OpenStreetMap extract to use (Geofabrik). Override at build if needed.
ARG PBF_URL=https://download.geofabrik.de/africa/kenya-latest.osm.pbf
WORKDIR /data

# Download the Kenya extract and run the MLD pipeline:
#   extract -> partition -> customize  (produces kenya.osrm.* graph files)
# The raw .pbf is deleted afterwards to keep the image smaller.
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fSL "$PBF_URL" -o kenya.osm.pbf \
 && osrm-extract   -p /opt/car.lua kenya.osm.pbf \
 && osrm-partition  kenya.osrm \
 && osrm-customize  kenya.osrm \
 && rm -f kenya.osm.pbf

# Railway injects $PORT; bind to it on all interfaces.
CMD osrm-routed --algorithm mld /data/kenya.osrm --ip 0.0.0.0 --port ${PORT:-5000}
