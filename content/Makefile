APP_ID=ff-app-id
AUTHOR_ID=ff-author-id
ARCHIVE=${AUTHOR_ID}.${APP_ID}.zip
HOSTNAME=localhost
APP_PATH=ff/${APP_ID}
APP_URL=https://${HOSTNAME}/${APP_PATH}
SERVER_ROOT=/tmp
SERVER_PATH=${SERVER_ROOT}/${APP_PATH}
SHOTS_DIR=~/.local/share/firefly/data/${AUTHOR_ID}/${APP_ID}/shots

.PHONY: all watch run build export deploy

all: watch

watch:
	@zig build --watch run

run:
	@zig build run

build:
	@firefly_cli build --no-tip

export: build
	@firefly_cli export

deploy: export
	@ssh ${HOSTNAME} 'mkdir -p ${SERVER_PATH}/src ${SERVER_PATH}/rom'
	@scp -q *.zig *.zon *.toml *.fff *.md ${HOSTNAME}:${SERVER_PATH}/
	@scp -q src/*.zig ${HOSTNAME}:${SERVER_PATH}/src/
	@echo "✔ Updated ${APP_ID} on ${APP_URL}"
	@scp -q ${ARCHIVE} ${HOSTNAME}:${SERVER_PATH}/rom/${ARCHIVE}
	@echo "✔ Archive ${APP_URL}/rom/${ARCHIVE}"
	@if [ -d ${SHOTS_DIR} ]; then \
		ssh ${HOSTNAME} 'mkdir -p ${SERVER_PATH}/shots'; \
		scp -q -r ${SHOTS_DIR}/*.png ${HOSTNAME}:${SERVER_PATH}/shots/; \
		echo "✔ Screens ${APP_URL}/shots/?layout=grid"; \
	fi
