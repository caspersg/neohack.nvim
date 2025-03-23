.PHONY: test ci clean

BUILD = build
TARGET = $(BUILD)/Neohack.love
SRC = lua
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

$(TARGET): $(BUILD) $(SRC)
	cd $(SRC) && zip -9 -r ../$(TARGET) *

run_love: $(TARGET)
	love $(TARGET)

$(EXE): $(TARGET) $(DIST)
	cat love/love.exe $(TARGET) > $(EXE)

$(ZIP): $(EXE)
	cd $(DIST) && zip -9 -r ../$(ZIP) *

dist: $(ZIP)

