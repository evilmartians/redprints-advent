web: HTTP_PORT=$PORT TARGET_PORT=3001 ANYCABLE_PORT=8080 ANYCABLE_CONFIG_PATH=anycable.production.toml bin/thrust bin/rails server
release: bin/rails db:prepare
worker: bin/jobs
