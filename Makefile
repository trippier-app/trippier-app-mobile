ENGINE ?= docker

BUILDER_IMAGE = trippier-apk-builder
APK_OUT       = android/app/build/outputs

ifndef NO_COLOR
GRN  := \033[1;32m
CYAN := \033[1;36m
BOLD := \033[1m
DIM  := \033[2m
RST  := \033[0m
endif

step = @printf "$(GRN)▶$(RST) %s\n"

.PHONY: help setup doctor \
	install start start-clean android ios \
	build-apk \
	lint fix-lint types test check \
	reset clean

.DEFAULT_GOAL := help

#################################### Setup #####################################

setup:
	@if [ -f .env ]; then echo ".env already exists, nothing to do."; else \
		cp .env.example .env; \
		echo "Created .env. Fill in the MapTiler keys and check API_URL."; \
	fi

doctor:
	@printf "$(BOLD)app-mobile doctor$(RST)\n"
	@command -v bun >/dev/null 2>&1 \
		&& printf "  [ok] bun: %s\n" "$$(bun --version)" \
		|| printf "  [!!] bun not found\n"
	@command -v $(ENGINE) >/dev/null 2>&1 \
		&& printf "  [ok] $(ENGINE): %s\n" "$$($(ENGINE) --version | head -1)" \
		|| printf "  [!!] $(ENGINE) not found (only needed for 'make build-apk')\n"
	@command -v adb >/dev/null 2>&1 \
		&& printf "  [ok] adb: %s\n" "$$(adb --version | head -1)" \
		|| printf "  [!!] adb not found (needed to run on a device)\n"
	@[ -f .env ] && printf "  [ok] .env present\n" || printf "  [!!] .env missing, run 'make setup'\n"
	@[ -d node_modules ] && printf "  [ok] node_modules installed\n" || printf "  [!!] run 'make install'\n"

################################## Development #################################

install:
	$(step) "Installing dependencies…"
	@bun install --frozen-lockfile

start: install
	$(step) "Starting Metro…"
	@bun run start

start-clean: install
	$(step) "Starting Metro with a reset cache…"
	@bun run start:clean

android: install
	$(step) "Forwarding the API port and running on Android…"
	@adb reverse tcp:3001 tcp:3001 || true
	@bun run android

ios: install
	$(step) "Running on iOS…"
	@bun run ios

################################# Android APK ##################################

build-apk:
	$(step) "Building the debug APK in a container…"
	@$(ENGINE) build -f docker/builder-apk/Dockerfile -t $(BUILDER_IMAGE) .
	@$(ENGINE) run --rm -v $(CURDIR)/$(APK_OUT):/app/$(APK_OUT):z $(BUILDER_IMAGE)
	@printf "$(GRN)▶$(RST) APK written to $(APK_OUT)/apk/debug/\n"

#################################### Quality ###################################

lint: install
	$(step) "Linting the app (eslint)…"
	@bun run lint

fix-lint: install
	$(step) "Linting the app and fixing what can be fixed…"
	@bunx eslint . --fix

types: install
	$(step) "Type-checking the app (tsc)…"
	@bunx tsc --noEmit

test: install
	$(step) "Running the unit tests (jest)…"
	@bun run test

check: lint types test

##################################### Misc #####################################

reset:
	$(step) "Clearing the app data on the connected device…"
	@adb shell pm clear com.mobile

clean:
	$(step) "Removing build outputs and caches…"
	@rm -rf $(APK_OUT) android/.gradle android/build
	@-$(ENGINE) rmi $(BUILDER_IMAGE) 2>/dev/null

help:
	@printf "$(BOLD)Usage:$(RST) make $(CYAN)<target>$(RST)  [ENGINE=podman]\n"
	@printf "\n$(BOLD)Development$(RST)\n"
	@printf "  $(CYAN)setup$(RST)\t\t Create .env from .env.example\n"
	@printf "  $(CYAN)doctor$(RST)\t Check the machine is ready to build and run the app\n"
	@printf "  $(CYAN)install$(RST)\t Install the dependencies (bun)\n"
	@printf "  $(CYAN)start$(RST)\t\t Start Metro \n"
	@printf "  $(CYAN)start-clean$(RST)\t Start Metro resetting its cache\n"
	@printf "  $(CYAN)android$(RST) / $(CYAN)ios$(RST)\t Run on a device or emulator (android also runs adb reverse)\n"
	@printf "\n$(BOLD)Android APK$(RST)\n"
	@printf "  $(CYAN)build-apk$(RST)\t Build the debug APK in a container (no local SDK needed)\n"
	@printf "\n$(BOLD)Quality$(RST)\n"
	@printf "  $(CYAN)lint$(RST)\t\t Lint the app (eslint), optionally auto-fixing\n"
	@printf "  $(CYAN)fix-lint$(RST)\t auto-fix the app lint\n"
	@printf "  $(CYAN)types$(RST)\t\t Type-check (tsc)\n"
	@printf "  $(CYAN)test$(RST)\t\t Unit tests (jest)\n"
	@printf "  $(CYAN)check$(RST)\t\t lint + types + test\n"
	@printf "\n$(BOLD)Misc$(RST)\n"
	@printf "  $(CYAN)reset$(RST)\t\t Clear the app data on the device (needed after onboarding changes)\n"
	@printf "  $(CYAN)clean$(RST)\t\t Remove build outputs, caches and the builder image\n"
	@printf "\n$(DIM)The API lives in trippier-app-back — point API_URL at it.$(RST)\n"
