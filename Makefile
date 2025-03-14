.PHONY: test ci clean

TARGET = Neohack.love
SRC = lua

test:
	nvim --headless -u lua/config.lua -c "PlenaryBustedDirectory tests { minimal_init = 'lua/config.lua' }"

ci:
	nvim --headless --noplugin -u scripts/minimal_init.vim -c "PlenaryBustedDirectory tests { minimal_init = './scripts/minimal_init.vim' }"

clean:
	rm -f $(TARGET)

run_love: $(TARGET)
	love $(TARGET)

$(TARGET): $(SRC)
	cd $(SRC) && zip -9 -r ../$(TARGET) *
