.PHONY: test ci clean dist
.DEFAULT_GOAL := dist

BUILD = build
TARGET = $(BUILD)/Neohack.love
SRC_DIR = lua
SRC = $(shell find $(SRC_DIR) -type f)
EXE = $(DIST)/Neohack.exe
DIST = Neohack
ZIP = Neohack.zip
DEPS = love/deps
DATA = data

test:
	nvim --headless -u lua/config.lua -c "PlenaryBustedDirectory tests { minimal_init = 'lua/config.lua' }"

ci:
	nvim --headless --noplugin -u scripts/minimal_init.vim -c "PlenaryBustedDirectory tests { minimal_init = './scripts/minimal_init.vim' }"

clean:
	rm -rf $(TARGET)
	rm -rf $(DIST)
	rm -rf $(BUILD)
	rm $(ZIP)

updateRotLove:
	cp -r ../rotLove/src/* lua/lib/rotLove/

$(BUILD):
	mkdir $(BUILD)

$(DIST): $(DATA) $(DEPS)
	rm -rf $(DIST)
	mkdir $(DIST)
	cp $(DEPS)/* $(DIST)
	mkdir $(DIST)/$(DATA)
	cp $(DATA)/* $(DIST)/$(DATA)

$(TARGET): $(SRC) $(BUILD)
	cd $(SRC_DIR) && zip -9 -r ../$(TARGET) *

run_love: $(TARGET)
	love $(TARGET)

$(EXE): $(TARGET) $(DIST)
	cat love/love.exe $(TARGET) > $(EXE)

$(ZIP): $(EXE)
	cd $(DIST) && zip -9 -r ../$(ZIP) *

dist: $(ZIP)

run: dist
	love $(BUILD)/Neohack.love
