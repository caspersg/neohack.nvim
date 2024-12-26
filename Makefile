.PHONY: test

test:
	nvim --headless -u lua/config.lua -c "PlenaryBustedDirectory tests { minimal_init = 'lua/config.lua' }"
