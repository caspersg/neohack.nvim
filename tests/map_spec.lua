-- lsp action, mark describe as defined global
local map = require("neohack.map")
local Entity = require("neohack.entity")
local message = require("neohack.message")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local Def = require("neohack.def")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print

local enemy = "E"
local friend = "F"

---comment
---@param name string
---@return Entity
local function newE(name, row, col)
  local type = Def.DefType.item
  if name == enemy or name == "x" then
    type = Def.DefType.enemy
  elseif name == friend then
    type = Def.DefType.friend
  elseif name == " " then
    type = Def.DefType.floor
  elseif name == "P" then
    type = Def.DefType.player
  end
  ---@diagnostic disable-next-line: missing-fields
  return Entity.new({
    char = name,
    name = "entity " .. name,
    type = type,
    block_vision = true,
  }, row, col)
end

---comment
---@param chars string[][]
---@return Entity[][]
local function toEntities(chars)
  local entities = {}
  for i, row in ipairs(chars) do
    local entity_row = {}
    for j, char in ipairs(row) do
      table.insert(entity_row, newE(char, i, j))
    end
    table.insert(entities, entity_row)
  end
  return entities
end

---comment
---@param expected table[]
---@param found table[]?
local function assertFound(expected, found)
  not_nil(found)
  if found then
    eq(#expected, #found)
    for i, e in ipairs(expected) do
      local row = found[i].movement.row
      local col = found[i].movement.col
      eq(e[1], row, "wrong row " .. row .. " expected " .. e[1] .. "," .. e[2])
      eq(e[2], col, "wrong col " .. col .. " expected " .. e[1] .. "," .. e[2])
    end
  end
end

local bufnr = 1
---comment
---@param chars string[][]
local function set_buffer(chars)
  state.current_bufnr = bufnr
  ---@diagnostic disable-next-line: missing-fields
  buffer.buffers[bufnr] = {
    cells = toEntities(chars),
  }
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
  it("finds single char", function()
    local cells = {
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
      { "j", "k", "l" },
      { "m", "n", "o" },
      { "p", "q", "p" },
    }
    eq("a\n", as_chars(map.find_all_matches(toEntities(cells), { "a" })))

    eq("b\n", as_chars(map.find_all_matches(toEntities(cells), { "b" })))

    eq("c\n", as_chars(map.find_all_matches(toEntities(cells), { "c" })))

    eq("p\np\n", as_chars(map.find_all_matches(toEntities(cells), { "p" })))
    eq("", as_chars(map.find_all_matches(toEntities(cells), { "z" })))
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
    eq("a\na\na\na\na\na\na\na\na\na\na\n", as_chars(map.find_all_matches(toEntities(cells), { "a" })))
    eq("aa\naa\naa\naa\naa\n", as_chars(map.find_all_matches(toEntities(cells), { "aa" })))
    eq("aaa\n", as_chars(map.find_all_matches(toEntities(cells), { "aaa" })))
    eq("", as_chars(map.find_all_matches(toEntities(cells), { "aaaa" })))
    eq("", as_chars(map.find_all_matches(toEntities(cells), { "cd" })))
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
    eq("aa\naa\naa\naa\n", as_chars(map.find_all_matches(toEntities(cells), { "a", "a" })))

    local found_1 = map.find_all_matches(toEntities(cells), { "aa", "a" })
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

    local found_2 = map.find_all_matches(toEntities(cells), { "l", "m" })
    eq("lm\n", as_chars(found_2))
    eq(1, #found_2)
    assertFound({ { 4, 3 }, { 5, 1 } }, found_2[1])

    -- no line split, so doesn't match
    local found_3 = map.find_all_matches(toEntities(cells), { "lm" })
    eq("", as_chars(found_3))
    eq(0, #found_3)
    assertFound({}, found_3[1])
  end)

  it("finds over line single", function()
    local cells = {
      { "a" },
      { "b" },
    }
    local found_1 = map.find_all_matches(toEntities(cells), { "a", "b" })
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
    local found_1 = map.find_all_matches(toEntities(cells), { "ab", "cd" })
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
    local found_1 = map.find_all_matches(toEntities(cells), { "abc", "def" })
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
    local found_1 = map.find_all_matches(toEntities(cells), { "bc", "de" })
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
    set_buffer(cells)
    local row = 1
    local col = 1

    local found = map.find_closest_match(bufnr, { "a" }, row, col)

    assertFound({ { 1, 1 } }, found)

    local found_last = map.find_closest_match(bufnr, { "p" }, row, col)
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

    set_buffer(cells)

    local found = map.find_closest_match(bufnr, { "aa" }, 1, 1)
    assertFound({ { 1, 1 }, { 1, 2 } }, found)

    local found_last = map.find_closest_match(bufnr, { "aa" }, 6, 3)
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

    set_buffer(cells)

    local found = map.find_closest_match(bufnr, { "aa", "a" }, 1, 1)
    assertFound({
      { 2, 2 },
      { 2, 3 },
      { 3, 1 },
    }, found)

    local found_last = map.find_closest_match(bufnr, { "aa", "a" }, 6, 3)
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
    set_buffer(cells)

    local enemies, friends, first_floor = map.scan_buf(bufnr)
    match.equal({ row = 1, col = 3 }, first_floor)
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
    set_buffer(cells)
    local row = 3
    local col = 3

    local enemies, items = map.scan_area(bufnr, row, col, 1)

    assertFound({ { 2, 2 }, { 4, 2 } }, enemies)
    assertFound({ { 2, 4 }, { 3, 3 }, { 4, 4 } }, items)
  end)
end)

describe("get_visible_entities", function()
  it("finds things", function()
    state.player = newE("P", 2, 3)
    local cells = {
      { "I", " ", " ", "x", "E" },
      { " ", "E", " ", "I", "x" },
      { "x", " ", "I", " ", " " },
      { " ", "E", " ", "I", " " },
      { "I", " ", " ", " ", "I" },
    }
    set_buffer(cells)
    local entity = buffer.buffers[1].cells[3][3]

    local found1 = map.get_visible_entities(bufnr, entity, 1)
    eq(1, #found1)
    assertFound({ { 2, 3 } }, found1)

    local found2 = map.get_visible_entities(bufnr, entity, 2)
    eq(6, #found2)
    assertFound({ { 2, 2 }, { 2, 3 }, { 2, 4 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found2)

    local found3 = map.get_visible_entities(bufnr, entity, 3)
    eq(8, #found3)
    assertFound({ { 1, 4 }, { 2, 2 }, { 2, 3 }, { 2, 4 }, { 2, 5 }, { 3, 1 }, { 4, 2 }, { 4, 4 } }, found3)
  end)
end)
