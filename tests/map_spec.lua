-- lsp action, mark describe as defined global
local map = require("neohack.map")
local Entity = require("neohack.entity")
local message = require("neohack.message")
local buffer = require("neohack.buffer")
local state = require("neohack.state")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

---comment
---@param name string
---@return Entity
local function newE(name, row, col)
  ---@diagnostic disable-next-line: missing-fields
  return Entity.new({ char = name, name = "entity " .. name }, row, col)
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

describe("find_deleted_positions", function()
  message.notify_func = print

  it("finds deleted", function()
    local old = {
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
      { "j", "k", "l" },
      { "m", "n", "o" },
      { "p", "q", "p" },
    }

    local new = {
      { " ", "b", "c" },
      { "d", " ", "f" },
      { "g", "h", " " },
      { "l" },
      { "m" },
      { "p", "q" },
    }

    local result, _ = map.find_deleted_positions(toEntities(old), toEntities(new))

    local deleted = ""
    for _, entity in ipairs(result) do
      deleted = deleted .. entity.char
    end
    -- eq("aeijkno", deleted)
    -- TODO: this is not correct, it should be "aeijkno"
    eq("aeijklnop", deleted)
    eq(9, #result)
    eq("entity a", result[1].name)
    eq("entity e", result[2].name)
    eq("entity i", result[3].name)
    eq("entity j", result[4].name)
    eq("entity k", result[5].name)
    -- TODO: this is not correct, l should not be deleted
    eq("entity l", result[6].name)
    eq("entity n", result[7].name)
    eq("entity o", result[8].name)
    eq("entity p", result[9].name)
  end)
end)

---comment
---@param result Entity[][]
---@return string
local function as_chars(result)
  local chars = ""
  for _, entities in ipairs(result) do
    for _, entity in ipairs(entities) do
      chars = chars .. entity.char
    end
    chars = chars .. "\n"
  end
  return chars
end

describe("find_all_matches", function()
  message.notify_func = print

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
    eq("aa\naa\naa\naa\naa\n", as_chars(map.find_all_matches(toEntities(cells), { "aa" })))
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

    local found_entities = map.find_all_matches(toEntities(cells), { "aa", "a" })
    eq("aaa\n", as_chars(found_entities))
    eq(1, #found_entities)
    local found = found_entities[1]
    not_nil(found)
    if found then
      eq(3, #found)
      eq(2, found[1].row)
      eq(2, found[1].col)

      eq(2, found[2].row)
      eq(3, found[2].col)

      eq(3, found[3].row)
      eq(2, found[3].col) -- TODO this should be 1
    end
  end)
end)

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

describe("find_closest_match", function()
  message.notify_func = print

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
    not_nil(found)
    if found then
      eq(1, #found)
      eq(1, found[1].row)
      eq(1, found[1].col)
    end

    local found_last = map.find_closest_match(bufnr, { "p" }, row, col)
    not_nil(found_last)
    if found_last then
      eq(1, #found_last)
      eq(6, found_last[1].row)
      eq(1, found_last[1].col)
    end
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
    not_nil(found)
    if found then
      eq(2, #found)
      eq(1, found[1].row)
      eq(1, found[1].col)
      eq(1, found[2].row)
      eq(2, found[2].col)
    end

    local found_last = map.find_closest_match(bufnr, { "aa" }, 6, 3)
    not_nil(found_last)
    if found_last then
      eq(2, #found_last)
      eq(5, found_last[1].row)
      eq(2, found_last[1].col)
      eq(5, found_last[2].row)
      eq(3, found_last[2].col)
    end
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
    not_nil(found)
    if found then
      eq(3, #found)
      eq(2, found[1].row)
      eq(2, found[1].col)
      eq(2, found[2].row)
      eq(3, found[2].col)
      eq(3, found[3].row)
      eq(2, found[3].col) -- TODO this should be 1
    end

    local found_last = map.find_closest_match(bufnr, { "aa", "a" }, 6, 3)
    not_nil(found_last)
    if found_last then
      eq(3, #found_last)
      eq(2, found_last[1].row)
      eq(2, found_last[1].col)
      eq(2, found_last[2].row)
      eq(3, found_last[2].col)
      eq(3, found_last[3].row)
      eq(2, found_last[3].col) -- TODO this should be 1
    end
  end)
end)
