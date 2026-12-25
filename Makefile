.DEFAULT_GOAL := ci
PAGES_DIST_DIR ?= $(CURDIR)/.pages-dist
MUSIC_CI_TARGET ?= ci
ANSIBLE_PLAYBOOK ?= $(abspath ../fwd/.venv/bin/ansible-playbook)
ANSIBLE_INVENTORY_BIN ?= $(abspath ../fwd/.venv/bin/ansible-inventory)
UP_PORT ?= 8080
API_PORT ?= 8082
PAYMENT_PORT ?= 8446
LOCAL_PROJECT ?= tyemirov-site-local
MUSIC_LOCAL_ROOT ?= $(CURDIR)/assets/music
GHTTP ?= ghttp
LOCAL_CERT_ROOT ?= $(HOME)/.local/share/tyemirov-site/certs
LOCAL_ENV = UP_PORT="$(UP_PORT)" API_PORT="$(API_PORT)" PAYMENT_PORT="$(PAYMENT_PORT)" MUSIC_LOCAL_ROOT="$(MUSIC_LOCAL_ROOT)" LOCAL_PROJECT="$(LOCAL_PROJECT)" GHTTP="$(GHTTP)" LOCAL_CERT_ROOT="$(LOCAL_CERT_ROOT)"

.PHONY: up down local-test local-prepare-test local-recordings-test local-receipts
up down:
	@$(LOCAL_ENV) node local/stack.mjs $@

local-receipts:
	@$(LOCAL_ENV) node local/stack.mjs receipts

local-test:
	@GHTTP="$(GHTTP)" LOCAL_CERT_ROOT="$(LOCAL_CERT_ROOT)" node --test $(LOCAL_TEST_ARGS) tests/music/local-config.test.mjs tests/music/local.test.mjs

local-recordings-test:
	@$(LOCAL_ENV) node --test tests/music/local-recordings.test.mjs

local-prepare-test:
	@node --test tests/music/local-prepare.test.mjs

local-shutdown-test:
	@node --test tests/music/local-shutdown.test.mjs

.PHONY: lifecycle-contract-test
lifecycle-contract-test:
	@FWD_EXECUTABLE="$(FWD_EXECUTABLE)" node --test tests/music/lifecycle.test.mjs

.PHONY: ci pages-build loopaware-site-id-test release publish deploy

.PHONY: music-package-test music-api-test music-browser-test music-browser-lock-test music-check music-artifact-test music-container-test music-ci-container music-runtime-test music-catalog-test music-deployment-container-test

music-runtime-test:
	@node --test tests/music/runtime-catalog.test.mjs

.PHONY: music-preview music-preview-test
music-preview:
	@node scripts/music/preview.mjs --album "$(ALBUM)"

music-preview-test:
	@node --test tests/music/preview.test.mjs

music-deployment-container-test:
	@node --test tests/music/deployment-container.test.mjs

music-catalog-test:
	@node --test tests/music/catalog.test.mjs

music-package-test:
	@node --test tests/music/package.test.mjs tests/music/activation.test.mjs

.PHONY: music-load-test music-load music-load-container
music-load-test:
	@node --test tests/music/load.test.mjs

music-load:
	@node tests/music/load.mjs $(MUSIC_LOAD_ARGS)

music-load-container:
	@docker build -q -t music-ci:local -f tests/music/Dockerfile.ci .
	@mkdir -p output/playwright/load
	@docker run --rm --init --network none --mount "type=bind,src=$(CURDIR)/output/playwright/load,dst=/workspace/output/playwright" music-ci:local make music-load MUSIC_LOAD_ARGS="$(MUSIC_LOAD_ARGS)"

.PHONY: music-host-test
music-host-test:
	@ANSIBLE_PLAYBOOK="$(ANSIBLE_PLAYBOOK)" node --test tests/music/host.test.mjs

.PHONY: music-release-test
music-release-test:
	@node --test tests/music/release.test.mjs

.PHONY: music-publication-test
music-publication-test:
	@node --test tests/music/publication.test.mjs

.PHONY: music-deployment-test
music-deployment-test:
	@MUSIC_QUALIFICATION_PHASE=deployment node --test tests/music/publication.test.mjs

music-artifact-test:
	@node --test tests/music/artifact.test.mjs

.PHONY: require-fwd-version
require-fwd-version:
	@printf '%s\n' "$$FWD_VERSION" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$$' || { echo "Set FWD_VERSION to an exact release tag" >&2; exit 2; }

music-ci-container: require-fwd-version
	@set -eu; \
	gateway_download="$$(mktemp -d)"; \
	trap 'rm -rf "$$gateway_download"' EXIT; \
	gateway_asset="fwd-$(FWD_VERSION)-$$(docker version --format '{{.Server.Os}}-{{.Server.Arch}}').tar.gz"; \
	gh release download "$(FWD_VERSION)" --repo MarcoPoloResearchLab/fwd --pattern "$$gateway_asset" --dir "$$gateway_download"; \
	gateway_digest="$$(gh api "repos/MarcoPoloResearchLab/fwd/releases/tags/$(FWD_VERSION)" --jq ".assets[] | select(.name == \"$$gateway_asset\") | .digest")"; \
	$(MAKE) music-ci-archive FWD_CI_ARCHIVE="$$gateway_download/$$gateway_asset" FWD_CI_DIGEST="$$gateway_digest"

.PHONY: music-ci-archive
music-ci-archive: require-fwd-version
	@test -n "$(FWD_CI_ARCHIVE)" || { echo "FWD_CI_ARCHIVE is required" >&2; exit 2; }
	@test -n "$(FWD_CI_DIGEST)" || { echo "FWD_CI_DIGEST is required" >&2; exit 2; }
	@set -eu; \
	test "sha256:$$(shasum -a 256 "$(FWD_CI_ARCHIVE)" | cut -d ' ' -f 1)" = "$(FWD_CI_DIGEST)" || { echo "Gateway archive checksum mismatch" >&2; exit 2; }; \
	ci_platform="$$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')"; \
	ci_image="$$(docker build --platform "$$ci_platform" -q -f tests/music/Dockerfile.ci .)"; \
	mkdir -p output/playwright/linux; \
	ci_status=0; \
	docker run --rm --init --platform "$$ci_platform" --shm-size=1g \
		--env FWD_VERSION="$(FWD_VERSION)" \
		--mount "type=bind,src=$(abspath $(FWD_CI_ARCHIVE)),dst=/gateway-runtime.tar.gz,readonly" \
		--mount "type=bind,src=$(CURDIR)/output/playwright/linux,dst=/workspace/output/playwright" \
		"$$ci_image" bash tests/music/run-ci.sh "$(MUSIC_CI_TARGET)" || ci_status=$$?; \
	docker run --rm --platform "$$ci_platform" \
		--mount "type=bind,src=$(CURDIR)/output/playwright/linux,dst=/results" \
		"$$ci_image" chown -R "$$(id -u):$$(id -g)" /results; \
	exit "$$ci_status"

music-container-test:
	@node --test $(MUSIC_CONTAINER_ARGS) tests/music/container.test.mjs

music-api-test:
	@cd services/music-stream && go test -race ./...

.PHONY: gallery-check gallery-contract-test gallery-api-test gallery-browser-test gallery-container-test
gallery-container-test:
	@node --test tests/gallery/container.test.mjs

gallery-check:
	@cd services/gallery && go vet ./...
	@cd services/gallery && go vet ../../tests/gallery/server/main.go
	@cd services/gallery && go vet ../../tests/gallery/mail-seed/main.go

gallery-contract-test:
	@node --test tests/gallery/api.test.mjs

gallery-api-test:
	@cd services/gallery && go test -race $(GALLERY_API_ARGS) ./...

gallery-browser-test:
	@npm run test:music -- gallery/ $(GALLERY_BROWSER_ARGS)

music-browser-test:
	@npm run test:music -- $(MUSIC_BROWSER_ARGS)

music-browser-lock-test:
	@node --test tests/music/browser-lock.test.mjs

music-check:
	@cd services/music-stream && go vet ./...

ci: school-atlas-check site-contract-test pages-build lifecycle-contract-test loopaware-site-id-test music-package-test music-api-test music-check music-artifact-test music-runtime-test music-preview-test music-catalog-test local-prepare-test local-shutdown-test music-load-test music-browser-lock-test music-browser-test gallery-api-test gallery-contract-test gallery-check

.PHONY: school-atlas-check school-atlas-browser-test
school-atlas-check:
	@node research/school-atlas/check-frozen.mjs
	@node research/school-atlas/value-model/check-calculation.mjs
	@node research/school-atlas/value-model/check-catalog.mjs
	@python3 research/school-atlas/family-budget/check-source.py

school-atlas-browser-test:
	@npm run test:music -- site/school-atlas.spec.mjs $(SCHOOL_ATLAS_BROWSER_ARGS)

pages-build:
	@PAGES_DIST_DIR="$(PAGES_DIST_DIR)" ./scripts/build-pages-artifact.sh

loopaware-site-id-test:
	@./tests/loopaware_site_id_test.sh

FWD_EXECUTABLE ?= fwd

.PHONY: release publish deploy

.PHONY: validate
validate:
	@"$(FWD_EXECUTABLE)" app-validate --app-root "$(CURDIR)" </dev/null

release publish deploy:
	@application_root="$$(git rev-parse --show-toplevel)"; \
	if ! command -v "$(FWD_EXECUTABLE)" >/dev/null 2>&1; then \
		printf 'Gateway runtime is unavailable: %s. Install a released runtime and add its command directory to PATH.\n' \
			"$(FWD_EXECUTABLE)" >&2; \
		exit 2; \
	fi; \
	exec "$(FWD_EXECUTABLE)" "$@" --app-root "$${application_root}"

.PHONY: site-contract-test site-browser-test contracts-generate
site-contract-test:
	@node --test tests/site/*.test.mjs

site-browser-test:
	@npx playwright test --config tests/site/playwright.config.mjs $(SITE_BROWSER_ARGS)

contracts-generate:
	@node scripts/contracts/generate.mjs
