local state = require("neohack.state")
local utils = require("neohack.utils")
local constant_defs = require("neohack.constant_defs")
local actions = require("neohack.actions")

local M = {}

---comment
---@param prompt string
---@return string
M.prompt = function(prompt)
  local result
  vim.ui.input({ prompt = prompt .. " " }, function(input)
    result = input
  end)
  return result
end

---create buffer local keymaps for every possible action, including containing inventory
---The name of the keymap should be a valid command to insert
M.dynamic_keymaps = function()
  local bufnr = 0
  M._remove_keymaps(bufnr)

  local wk = require("which-key")
  -- require("which-key").setup({
  --   triggers = {
  --     { "<leader>", mode = { "n", "v" } },
  --   },
  -- })

  local letters = utils.split_to_chars(constant_defs.letters)
  local add_group = function(key, desc)
    wk.add({ mode = { "n", "v" }, { actions.leader_key .. key, desc = desc } })
  end
  local hide_group = function(key, desc)
    wk.add({ mode = { "n", "v" }, { actions.leader_key .. key, desc = desc, hidden = true } })
  end
  local function map(key, func, desc)
    vim.keymap.set({ "n", "v" }, actions.leader_key .. key, func, { buffer = bufnr, desc = desc })
  end

  local function direction_keymaps(key, func, name)
    add_group(key, name)
    for _, map_info in ipairs(constant_defs.directions) do
      map(key .. map_info.key, function()
        func({ object = map_info.key })
      end, name .. " " .. map_info.name)
    end
  end

  local inventory = state.player.inventory.items
  local function inv_maps(key, func, name)
    if #inventory == 0 then
      hide_group(key, name)
      return
    end
    add_group(key, name)
    for index, item in ipairs(inventory) do
      map(key .. letters[index], function()
        func({ object = index })
      end, name .. " " .. item.name)
    end
  end

  local function wear_maps(key, func, name)
    add_group(key, name)

    for index, item in ipairs(inventory) do
      for slot_name, slot_key in pairs(state.slot_types) do
        add_group(key .. letters[index], name .. " " .. item.name)
        map(key .. letters[index] .. slot_key, function()
          func({ object = index, target = slot_key })
        end, name .. " " .. item.name .. " " .. slot_name)
        -- print("add keymap", key .. letters[index] .. slot_key, name .. " " .. item.name .. " " .. slot_name)
      end
    end

    for slot_name, slot_key in pairs(state.slot_types) do
      local nothing_key = "0"
      add_group(key .. nothing_key, name .. " nothing")
      map(key .. nothing_key .. slot_key, function()
        func({ object = nothing_key, target = slot_key })
      end, name .. " nothing " .. slot_name)
    end
  end

  local function inv_inv_maps(key, func, name)
    if #inventory < 2 then
      hide_group(key, name)
      return
    end
    add_group(key, name)
    for index1, item1 in ipairs(inventory) do
      add_group(key .. letters[index1], name .. " " .. item1.name)
      for index2, item2 in ipairs(inventory) do
        if index1 ~= index2 then
          map(key .. letters[index1] .. letters[index2], function()
            func({ object = index1, target = index2 })
          end, name .. " " .. item1.name .. " " .. item2.name)
        end
      end
    end
  end

  map("?", actions.actions.help, "help")
  map("q", function()
    vim.cmd(":qa!")
  end, "quit")
  -- map("?", function() actions.insert_action("help") end, "help")
  map("i", actions.actions.inventory, "inventory")
  -- map("i", function() actions.insert_action("inventory") end, "inventory")

  -- map("w", actions.prompt_wear, "wear")
  wear_maps("w", actions.actions.wear, "wear")

  -- map("k", actions.prompt_kick, "kick")
  direction_keymaps("k", actions.actions.kick, "kick")

  -- map("f", actions.prompt_fuse, "fuse")
  inv_inv_maps("f", actions.actions.fuse, "fuse")

  -- map("r", actions.prompt_rename, "rename")
  inv_maps("R", actions.prompt_rename_to, "Rename")

  -- map("l", actions.prompt_look, "look")
  map("l0", function()
    actions.actions.look({ object = "0" })
  end, "look self")
  inv_maps("l", actions.actions.look, "look")
  add_group("l", "look")

  -- map("p", actions.prompt_pilfer, "pilfer")
  inv_maps("p", actions.actions.pilfer, "pilfer")

  direction_keymaps("P", actions.actions.pick, "Pick")

  -- map("e", actions.prompt_eat, "eat")
  inv_maps("e", actions.actions.eat, "eat")

  -- map("d", actions.prompt_drop, "drop")
  inv_maps("d", actions.actions.drop, "drop")

  --TODO: could limit which spells you can say to the ones you've read?
  -- map("s", actions.prompt_say, "say")
  local player = state.player
  local spells = player.inventory:get_spell_items()
  if #spells == 0 then
    hide_group("s", "say")
  else
    add_group("s", "say")
    for index, spell_item in ipairs(spells) do
      local word = spell_item.speak.spell.inscription
      add_group("s" .. letters[index], "say " .. word)
      local enemies, items =
        state.scan_area(state.current_level, player.movement.row, player.movement.col, player.vision:view_distance())
      local names = {}
      for _, enemy in ipairs(enemies) do
        table.insert(names, enemy.name)
      end
      for _, item in ipairs(items) do
        table.insert(names, item.name)
      end

      for i, name in ipairs(utils.unique(names)) do
        map("s" .. letters[index] .. letters[i], function()
          actions.actions.say({ object = word, target = name })
        end, "say " .. word .. " " .. name)
      end
    end
  end

  add_group("r", "rest")
  for i = 1, 9, 1 do
    map("r" .. i, function()
      actions.actions.rest({ action = "rest", object = tostring(i) })
    end, "rest " .. tostring(i))
  end

  -- refresh to get new keymaps
  -- wk.setup({
  --   triggers = {
  --     { "<leader>", mode = { "n", "v" } },
  --   },
  -- })
end

---remove all existing buffer keymaps
---@param bufnr number
M._remove_keymaps = function(bufnr)
  -- local modes = { "n", "i", "v", "x", "s", "o" }  -- common modes
  local wk = require("which-key")
  local modes = { "n", "v" }
  for _, mode in ipairs(modes) do
    local keymaps = vim.api.nvim_buf_get_keymap(bufnr, mode)
    for _, keymap in ipairs(keymaps) do
      vim.api.nvim_buf_del_keymap(bufnr, mode, keymap.lhs)
      -- print("removed keymap", keymap.lhs)
    end
  end

  -- special case for wear, otherwise the old keymaps stay around
  for _, letter in ipairs(utils.split_to_chars(constant_defs.letters)) do
    wk.add({ mode = { "n", "v" }, { "<leader>w" .. letter, hidden = true } })
    wk.add({ mode = { "n", "v" }, { "<leader>s" .. letter, hidden = true } })
  end
end

---comment
---@return boolean
M.in_sneak_mode = function()
  local mode = vim.api.nvim_get_mode().mode
  return mode == "v"
end

M.in_aim_mode = function()
  local mode = vim.api.nvim_get_mode().mode
  return mode == "V"
end

M.in_other_mode = function()
  local mode = vim.api.nvim_get_mode().mode
  local block_visual = "\22"
  return mode == block_visual
end

local game_mode = {
  n = "walking",
  i = "action",
  v = "sneaking",
  V = "aiming",
  ["\22"] = "other", -- CTRL-V
}

---@return string
M.get_mode = function()
  local mode = vim.fn.mode()
  return game_mode[mode]
end

return M
