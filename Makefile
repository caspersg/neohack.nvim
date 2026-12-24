.PHONY: test ci clean deps stage win macos love linux dist updateRotLove run_love run
.DEFAULT_GOAL := dist

BIN = bin

GH_BASE = https://github.com
BOON_VERSION = 0.4.0
LOVE_VERSION = 11.5

BOON_REPO = camchenry/boon
BOON_ASSET = boon-linux-amd64.zip
BOON_URL = $(GH_BASE)/$(BOON_REPO)/releases/download/$(BOON_VERSION)/$(BOON_ASSET)
BOON = $(BIN)/boon

LOVE_REPO = love2d/love
LOVE_ASSET = love-$(LOVE_VERSION)-x86_64.AppImage
LOVE_APPIMAGE_URL = $(GH_BASE)/$(LOVE_REPO)/releases/download/$(LOVE_VERSION)/$(LOVE_ASSET)
LOVE_APPIMAGE = $(BIN)/$(LOVE_ASSET)

PLENARY_REPO = nvim-lua/plenary.nvim
PLENARY_DIR = $(BIN)/plenary.nvim

APP_NAME = Neohack
PKG_VERSION = $(shell if [ -f .version ]; then tr -d '[:space:]' < .version; else echo 0.1.0; fi)
BOON_FLAGS = --version $(LOVE_VERSION)

BUILD = build
STAGE_DIR = $(BUILD)/src
RELEASE = releases
DIST = dist
SRC_DIR = lua
DATA = data
TARGET = $(BUILD)/$(APP_NAME).love
SRC = $(shell find $(SRC_DIR) -type f)
DATA_FILES = $(shell [ -d "$(DATA)" ] && find $(DATA) -type f)

$(PLENARY_DIR):
	mkdir -p $(BIN)
	git clone --depth 1 "$(GH_BASE)/$(PLENARY_REPO)" "$(PLENARY_DIR)"

test: $(PLENARY_DIR)
	nvim --headless -u lua/config.lua \
		-c "set rtp+=$(CURDIR)/$(PLENARY_DIR)" \
		-c "runtime plugin/plenary.vim" \
		-c "PlenaryBustedDirectory tests { minimal_init = 'lua/config.lua' }"

ci:
	nvim --headless --noplugin -u scripts/minimal_init.vim -c "PlenaryBustedDirectory tests { minimal_init = './scripts/minimal_init.vim' }"

clean:
	rm -rf $(BIN) $(BUILD) $(RELEASE) $(DIST) $(APP_NAME) $(APP_NAME).zip

updateRotLove:
	cp -r ../rotLove/src/* lua/lib/rotLove/

$(BOON):
	mkdir -p $(BIN)
	curl -fSL "$(BOON_URL)" -o $(BIN)/boon.zip
	unzip -o $(BIN)/boon.zip boon -d $(BIN)
	rm -f $(BIN)/boon.zip
	chmod +x $(BOON)

$(LOVE_APPIMAGE):
	mkdir -p $(BIN)
	curl -fSL "$(LOVE_APPIMAGE_URL)" -o $(LOVE_APPIMAGE)
	chmod +x $(LOVE_APPIMAGE)

deps: $(BOON) $(LOVE_APPIMAGE)
	./$(BOON) love download $(LOVE_VERSION)

stage: $(SRC) $(DATA_FILES)
	rm -rf $(STAGE_DIR)
	mkdir -p $(STAGE_DIR)
	cp -r $(SRC_DIR)/* $(STAGE_DIR)/
	if [ -d "$(DATA)" ]; then cp -r $(DATA) $(STAGE_DIR)/$(DATA); fi
	if [ -f Boon.toml ]; then \
		sed 's/^version = .*/version = "$(PKG_VERSION)"/' Boon.toml > $(STAGE_DIR)/Boon.toml; \
	fi

love: deps stage
	mkdir -p $(RELEASE)
	rm -rf $(STAGE_DIR)/release
	./$(BOON) build $(STAGE_DIR) --target love $(BOON_FLAGS)
	for f in $(STAGE_DIR)/release/*.love; do cp "$$f" "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION).love"; done

win: deps stage
	mkdir -p $(RELEASE)
	rm -rf $(STAGE_DIR)/release
	./$(BOON) build $(STAGE_DIR) --target windows $(BOON_FLAGS)
	for f in $(STAGE_DIR)/release/*win32*.zip; do \
		[ -e "$$f" ] && cp "$$f" "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-win32.zip" && \
		if [ -d "$(DATA)" ]; then zip -9 -r "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-win32.zip" "$(DATA)"; fi; \
	done
	for f in $(STAGE_DIR)/release/*win64*.zip; do \
		[ -e "$$f" ] && cp "$$f" "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-win64.zip" && \
		if [ -d "$(DATA)" ]; then zip -9 -r "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-win64.zip" "$(DATA)"; fi; \
	done

macos: deps stage
	mkdir -p $(RELEASE)
	rm -rf $(STAGE_DIR)/release
	./$(BOON) build $(STAGE_DIR) --target macos $(BOON_FLAGS)
	rm -f "$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-macos.zip"
	cd $(STAGE_DIR)/release && for app in *.app; do \
		rm -rf "$(APP_NAME).app" "$(DATA)"; \
		mv "$$app" "$(APP_NAME).app"; \
		if [ -d "$(CURDIR)/$(DATA)" ]; then \
			cp -r "$(CURDIR)/$(DATA)" "$(APP_NAME).app/Contents/Resources/$(DATA)"; \
			cp -r "$(CURDIR)/$(DATA)" "$(DATA)"; \
			zip -y -9 -r "$(CURDIR)/$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-macos.zip" "$(APP_NAME).app" "$(DATA)"; \
		else \
			zip -y -9 -r "$(CURDIR)/$(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-macos.zip" "$(APP_NAME).app"; \
		fi; \
	done

linux: $(LOVE_APPIMAGE) $(TARGET)
	mkdir -p $(BUILD)/linux $(RELEASE)
	rm -rf $(BUILD)/linux/squashfs-root
	cd $(BUILD)/linux && ../../$(LOVE_APPIMAGE) --appimage-extract
	cat $(BUILD)/linux/squashfs-root/bin/love $(TARGET) > $(BUILD)/linux/squashfs-root/bin/$(APP_NAME)
	chmod +x $(BUILD)/linux/squashfs-root/bin/$(APP_NAME)
	rm -f $(BUILD)/linux/squashfs-root/bin/love
	if [ -d "$(DATA)" ]; then cp -r "$(DATA)" "$(BUILD)/linux/squashfs-root/$(DATA)"; fi
	printf '#!/bin/sh\nDIR="$$(dirname "$$(readlink -f "$$0")")"\nexec "$$DIR/bin/$(APP_NAME)" "$$@"\n' > $(BUILD)/linux/squashfs-root/$(APP_NAME)
	chmod +x $(BUILD)/linux/squashfs-root/$(APP_NAME)
	tar -czf $(RELEASE)/$(APP_NAME)-$(PKG_VERSION)-linux-x86_64.tar.gz -C $(BUILD)/linux/squashfs-root .

dist: win macos linux
	rm -rf $(DIST)
	mkdir -p $(DIST)
	cp -r $(RELEASE)/* $(DIST)/
	cd $(DIST) && zip -9 -r ../$(APP_NAME)-$(PKG_VERSION).zip *

$(BUILD):
	mkdir -p $(BUILD)

$(TARGET): stage $(BUILD)
	cd $(STAGE_DIR) && zip -9 -r ../../$(TARGET) . -x 'Boon.toml' 'release/*'

run_love: $(TARGET)
	love $(TARGET)

run: $(TARGET)
	love $(TARGET)

