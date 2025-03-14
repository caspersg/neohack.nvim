.PHONY: test ci clean

BUILD = build
TARGET = $(BUILD)/Neohack.love
SRC = lua
EXE = $(DIST)/Neohack.exe
DIST = Neohack
ZIP = Neohack.zip
DEPS = love/deps

test:
	nvim --headless -u lua/config.lua -c "PlenaryBustedDirectory tests { minimal_init = 'lua/config.lua' }"

ci:
	nvim --headless --noplugin -u scripts/minimal_init.vim -c "PlenaryBustedDirectory tests { minimal_init = './scripts/minimal_init.vim' }"

clean:
	rm -rf $(TARGET)
	rm -rf $(DIST)
	rm -rf $(BUILD)

$(BUILD):
	mkdir $(BUILD)

$(DIST):
	mkdir $(DIST)

$(TARGET): $(BUILD) $(SRC)
	cd $(SRC) && zip -9 -r ../$(TARGET) *

run_love: $(TARGET)
	love $(TARGET)

$(EXE): $(TARGET) $(DIST)
	cat love/love.exe $(TARGET) > $(EXE)

deps: $(DIST) $(DEPS)
	cp $(DEPS)/* $(DIST)

$(ZIP): $(EXE) deps
	cd $(DIST) && zip -9 -r ../$(ZIP) *

dist: $(ZIP)

