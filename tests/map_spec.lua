-- lsp action, mark describe as defined global
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local helpers = require("tests.helpers")

local assert = require("luassert")
local eq = assert.is.equal

---comment
---@param expected table[]
---@param found table[]?
local function assertFound(expected, found)
  assert.is_not.equal(nil, found)
  if found then
    eq(#expected, #found)
    for i, e in ipairs(expected) do
      local row = found[i].movement.row
      local col = found[i].movement.col
      assert.are.same({ row, col }, { e[1], e[2] })
      -- eq(e[1], row, "wrong row " .. row .. " expected " .. e[1] .. "," .. e[2])
      -- eq(e[2], col, "wrong col " .. col .. " expected " .. e[1] .. "," .. e[2])
    end
  end
end

-- describe("find_deleted_positions", function()
--   it("finds deleted", function()
--     local old = {
--       { "a", "b", "c" },
--       { "d", "e", "f" },
--       { "g", "h", "i" },
--       { "j", "k", "l" },
--       { "m", "n", "o" },
--       { "p", "q", "p" },
--     }
--
--     local new = {
--       { " ", "b", "c" },
--       { "d", " ", "f" },
--       { "g", "h", " " },
--       { "l" },
--       { "m" },
--       { "p", "q" },
--     }
--
--     local result, _ = map.find_deleted_positions(toEntities(old), toEntities(new))
--
--     local deleted = ""
--     for _, entity in ipairs(result) do
--       deleted = deleted .. entity.movement.char
--     end
--     -- eq("aeijkno", deleted)
--     -- TODO: this is not correct, it should be "aeijkno"
--     eq("aeijklnop", deleted)
--     eq(9, #result)
--     eq("entity a", result[1].name)
--     eq("entity e", result[2].name)
--     eq("entity i", result[3].name)
--     eq("entity j", result[4].name)
--     eq("entity k", result[5].name)
--     -- TODO: this is not correct, l should not be deleted
--     eq("entity l", result[6].name)
--     eq("entity n", result[7].name)
--     eq("entity o", result[8].name)
--     eq("entity p", result[9].name)
--   end)
-- end)

---comment
---@param result Entity[][]
---@return string
local function as_chars(result)
  local chars = ""
  for _, entities in ipairs(result) do
    for _, entity in ipairs(entities) do
      chars = chars .. entity.movement.char
    end
    chars = chars .. "\n"
  end
  return chars
end

describe("find_all_matches", function()
  helpers.setup_game()

  it("finds single char", function()
    local cells = {
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
      { "j", "k", "l" },
      { "m", "n", "o" },
      { "p", "q", "p" },
    }
    eq("a\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "a" })))

    eq("b\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "b" })))

    eq("c\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "c" })))

    eq("p\np\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "p" })))
    eq("", as_chars(map.find_all_matches(helpers.toEntities(cells), { "z" })))
  end)

  it("finds multi char", function()
    local cells = {
      { "a", "a", "c" },
      { "d", "a", "a" },
      { "a", "a", "a" },
      { "j", "k", "l" },
      { "m", "a", "a" },
      { "a", "q", "a" },
    }
    eq("a\na\na\na\na\na\na\na\na\na\na\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "a" })))
    eq("aa\naa\naa\naa\naa\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "aa" })))
    eq("aaa\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "aaa" })))
    eq("", as_chars(map.find_all_matches(helpers.toEntities(cells), { "aaaa" })))
    eq("", as_chars(map.find_all_matches(helpers.toEntities(cells), { "cd" })))
  end)

  it("finds multi line", function()
    local cells = {
      { "a", "a", "c" },
      { "d", "a", "a" },
      { "a", "a", "a" },
      { "j", "k", "l" },
      { "m", "a", "a" },
      { "a", "q", "a" },
    }
    eq("aa\naa\naa\naa\n", as_chars(map.find_all_matches(helpers.toEntities(cells), { "a", "a" })))

    local found_1 = map.find_all_matches(helpers.toEntities(cells), { "aa", "a" })
    eq("aaa\naaa\n", as_chars(found_1))
    eq(2, #found_1)
    assertFound({
      { 2, 2 },
      { 2, 3 },
      { 3, 1 },
    }, found_1[1])
    assertFound({
      { 5, 2 },
      { 5, 3 },
      { 6, 1 },
    }, found_1[2])

    local found_2 = map.find_all_matches(helpers.toEntities(cells), { "l", "m" })
    eq("lm\n", as_chars(found_2))
    eq(1, #found_2)
    assertFound({ { 4, 3 }, { 5, 1 } }, found_2[1])

    -- no line split, so doesn't match
    local found_3 = map.find_all_matches(helpers.toEntities(cells), { "lm" })
    eq("", as_chars(found_3))
    eq(0, #found_3)
    eq(nil, found_3[1])
  end)

  it("finds over line single", function()
    local cells = {
      { "a" },
      { "b" },
    }
    local found_1 = map.find_all_matches(helpers.toEntities(cells), { "a", "b" })
    eq("ab\n", as_chars(found_1))
    eq(1, #found_1)
    assertFound({
      { 1, 1 },
      { 2, 1 },
    }, found_1[1])
  end)

  it("finds over line dual", function()
    local cells = {
      { "a", "b" },
      { "c", "d" },
    }
    local found_1 = map.find_all_matches(helpers.toEntities(cells), { "ab", "cd" })
    eq("abcd\n", as_chars(found_1))
    eq(1, #found_1)
    assertFound({
      { 1, 1 },
      { 1, 2 },
      { 2, 1 },
      { 2, 2 },
    }, found_1[1])
  end)

  it("finds over line full", function()
    local cells = {
      { "a", "b", "c" },
      { "d", "e", "f" },
    }
    local found_1 = map.find_all_matches(helpers.toEntities(cells), { "abc", "def" })
    eq("abcdef\n", as_chars(found_1))
    eq(1, #found_1)
    assertFound({
      { 1, 1 },
      { 1, 2 },
      { 1, 3 },
      { 2, 1 },
      { 2, 2 },
      { 2, 3 },
    }, found_1[1])
  end)

  it("finds over line partial", function()
    local cells = {
      { "a", "b", "c" },
      { "d", "e", "f" },
    }
    local found_1 = map.find_all_matches(helpers.toEntities(cells), { "bc", "de" })
    eq("bcde\n", as_chars(found_1))
    eq(1, #found_1)
    assertFound({
      { 1, 2 },
      { 1, 3 },
      { 2, 1 },
      { 2, 2 },
    }, found_1[1])
  end)
end)

describe("find_closest_match", function()
  it("finds single char", function()
    local cells = {
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
      { "j", "k", "l" },
      { "m", "n", "o" },
      { "p", "q", "p" },
    }
    helpers.set_buffer(cells)
    local row = 1
    local col = 1

    local found = map.find_closest_match(helpers.level, { "a" }, row, col)

    assertFound({ { 1, 1 } }, found)

    local found_last = map.find_closest_match(helpers.level, { "p" }, row, col)
    assertFound({ { 6, 1 } }, found_last)
  end)

  it("finds multi char", function()
    local cells = {
      { "a", "a", "c" },
      { "d", "a", "a" },
      { "a", "a", "a" },
      { "j", "k", "l" },
      { "m", "a", "a" },
      { "a", "q", "a" },
    }

    helpers.set_buffer(cells)

    local found = map.find_closest_match(helpers.level, { "aa" }, 1, 1)
    assertFound({ { 1, 1 }, { 1, 2 } }, found)

    local found_last = map.find_closest_match(helpers.level, { "aa" }, 6, 3)
    assertFound({ { 5, 2 }, { 5, 3 } }, found_last)
  end)

  it("finds multi line", function()
    local cells = {
      { "a", "a", "c" },
      { "d", "a", "a" },
      { "a", "a", "a" },
      { "j", "k", "l" },
      { "m", "a", "a" },
      { "a", "q", "a" },
    }

    helpers.set_buffer(cells)

    local found = map.find_closest_match(helpers.level, { "aa", "a" }, 1, 1)
    assertFound({
      { 2, 2 },
      { 2, 3 },
      { 3, 1 },
    }, found)

    local found_last = map.find_closest_match(helpers.level, { "aa", "a" }, 6, 3)
    assertFound({
      { 5, 2 },
      { 5, 3 },
      { 6, 1 },
    }, found_last)
  end)
end)

describe("scan_buf", function()
  it("finds things", function()
    local cells = {
      { "F", "x", " ", " ", "E" },
      { " ", "E", " ", "F", " " },
      { " ", " ", "F", " ", " " },
      { " ", "E", " ", "F", " " },
      { "F", " ", " ", "x", "F" },
    }
    helpers.set_buffer(cells)

    local enemies, friends, first_floor = map.scan_buf(helpers.level)
    assert.are.same({ row = 1, col = 3 }, first_floor)
    assertFound({ { 1, 5 }, { 2, 2 }, { 4, 2 } }, enemies)
    assertFound({ { 1, 1 }, { 2, 4 }, { 3, 3 }, { 4, 4 }, { 5, 1 }, { 5, 5 } }, friends)
  end)
end)

describe("scan_area", function()
  it("finds things", function()
    local cells = {
      { "I", " ", " ", "x", "E" },
      { " ", "E", " ", "I", " " },
      { "x", " ", "I", " ", " " },
      { " ", "E", " ", "I", " " },
      { "I", " ", " ", " ", "I" },
    }
    helpers.set_buffer(cells)
    local row = 3
    local col = 3

    local enemies, items = map.scan_area(helpers.level, row, col, 1)

    assertFound({ { 2, 2 }, { 4, 2 } }, enemies)
    assertFound({ { 2, 4 }, { 3, 3 }, { 4, 4 } }, items)
  end)
end)

-- describe("get_visible_entities", function()
--   it("finds things with manhattan_distance", function()
--     state.player = helpers.newE("P", 2, 3)
--     local cells = {
--       { "I", " ", " ", "x", "E" },
--       { " ", "E", " ", "I", "x" },
--       { "x", " ", "I", " ", " " },
--       { " ", "E", " ", "I", " " },
--       { "I", " ", " ", " ", "I" },
--     }
--     helpers.set_buffer(cells)
--     local entity = buffer.buffers[1].cells[3][3]
--
--     local found1 = map.get_visible_entities(helpers.level, entity, 1)
--     eq(1, #found1)
--     assertFound({ { 2, 3 } }, found1)
--
--     local found2 = map.get_visible_entities(helpers.level, entity, 2)
--     eq(6, #found2)
--     assertFound({ { 2, 2 }, { 2, 3 }, { 2, 4 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found2)
--
--     local found3 = map.get_visible_entities(helpers.level, entity, 3)
--     eq(8, #found3)
--     assertFound({ { 1, 4 }, { 2, 2 }, { 2, 3 }, { 2, 4 }, { 2, 5 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found3)
--   end)
-- end)

describe("get_visible_entities", function()
  it("finds things", function()
    state.player = helpers.newE("P", 2, 3)
    local cells = {
      { "I", " ", " ", "x", "E" },
      { " ", "E", " ", "I", "x" },
      { "x", " ", "I", " ", " " },
      { " ", "E", " ", "I", " " },
      { "I", " ", " ", " ", "I" },
    }
    helpers.set_buffer(cells)
    local entity = buffer.buffers[1].cells[3][3]

    local found0 = map.get_visible_entities(helpers.level, entity, 0)
    assertFound({}, found0)

    local found1 = map.get_visible_entities(helpers.level, entity, 1)
    assertFound({ { 2, 2 }, { 2, 3 }, { 2, 4 }, { 4, 2 }, { 4, 4 } }, found1)

    local found2 = map.get_visible_entities(helpers.level, entity, 2)
    assertFound({ { 1, 4 }, { 2, 2 }, { 2, 3 }, { 2, 4 }, { 2, 5 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found2)

    local found3 = map.get_visible_entities(helpers.level, entity, 3)
    assertFound({ { 1, 4 }, { 2, 2 }, { 2, 3 }, { 2, 4 }, { 2, 5 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found3)
  end)
end)
