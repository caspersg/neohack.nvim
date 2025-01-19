local chat = require("neohack.chat")
local state = require("neohack.state")
local message = require("neohack.message")
local utils = require("neohack.utils")
local constant_defs = require("neohack.constant_defs")

local M = {
  leader_key = nil,
  tick = nil,
}

M.actions = {
  ---comment
  inventory = function()
    message.notify("You have " .. state.player.inventory:get_inventory())
  end,

  ---comment
  kick = function(request)
    state.player.movement:kick(request.object)
    M.tick()
  end,

  ---comment
  pick = function(request)
    state.player.sneak:pick(request.object)
    M.tick()
  end,

  --TODO: disarm

  ---comment
  wear = function(request)
    state.player.inventory:wear(request.object, request.target)
    M.tick()
  end,

  ---comment
  fuse = function(request)
    --TODO: allow for multiple objects? or just keep to object and target
    state.player.fuse:fuse({ request.object, request.target })
    M.tick()
  end,

  ---comment
  rename = function(request)
    state.player.inventory:rename(request.object, request.target)
    M.tick()
  end,

  ---comment
  look = function(request)
    state.player.inventory:look(request.object)
  end,

  ---comment
  pilfer = function(request)
    state.player.inventory:pilfer(request.object)
  end,

  ---comment
  eat = function(request)
    state.player:eat_keys({ request.object })
    M.tick()
  end,

  ---comment
  drop = function(request)
    state.player.inventory:drop(request.object)
    M.tick()
  end,

  ---comment
  say = function(request)
    state.player.speak:say(request.object, request.target)
    M.tick()
  end,

  ---comment
  rest = function(request)
    local count = utils.string_to_int(request.object)
    if count then
      message.notify(utils.capitalize_first_letter(request.action) .. "ing " .. count .. " turns")
      for i = 1, count do
        message.notify(utils.capitalize_first_letter(request.action) .. "ing turn", i)
        --TODO: keeps being off by 1
        state.animating = false -- ignore animations, otherwise turns are skipped
        M.tick()
      end
    end
  end,

  ---comment
  help = function()
    message.notify(
      ":EndGame to quit.\n"
        .. ":StartGame to restart.\n"
        .. "Move cursor in normal mode to move and attack.\n"
        .. "Yank to search for items.\n"
        .. "Visual mode to sneak.\n"
        .. "Delete to pickup items.\n"
        .. "Insert to type an action. eg 'wear helmet head'\n"
        .. "Or use the action keymaps, which start with '"
        .. M.leader_key
        .. "'\n"
        .. "Actions: "
        .. "i to show inventory, w to wear, k to kick, f to fuse, r to rename, l to look, p to pilfer, e to eat, s to say, d to drop, R to rest, ? for help"
    )
  end,
}

M.synonyms = {
  h = "help",
  ["?"] = "help",
  ["-h"] = "help",
  ["-help"] = "help",
  ["--help"] = "help",

  i = "inventory",
  items = "inventory",

  k = "kick",

  w = "wear",
  equip = "wear",
  wield = "wear",

  f = "fuse",
  r = "rename",

  l = "look",
  read = "look",
  examine = "look",

  p = "pilfer",
  steal = "pilfer",
  loot = "pilfer",
  take = "pilfer",

  P = "pick",
  Pick = "pick",
  pick = "pick",
  pickpocket = "pick",

  e = "eat",

  d = "drop",

  s = "say",
  speak = "say",
  yell = "say",
  intone = "say",

  sleep = "rest",
  sit = "rest",
  wait = "rest",
  R = "rest",
  Rest = "rest",
}

-- ---Insert the action command
-- ---@param action_string string
-- M.insert_action = function(action_string)
--   vim.cmd("normal! i" .. action_string)
-- end

---comment
-- M.prompt_kick = function()
--   local direction = M.prompt_one_char("Kick direction? hjkl")
--   if direction then
--     -- M.insert_action("kick " .. direction)
--     M.actions.kick({ object = direction })
--   end
-- end

---comment
-- M.prompt_wear = function()
--   message.notify("You have:\n0:nothing\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local object = M.prompt_one_word("Wear what?")
--     if object then
--       local slot = M.prompt_one_word("Wear on? h:head r:right_hand l:left_hand b:body f:feet")
--       if slot then
--         -- M.insert_action("wear " .. object .. " " .. slot)
--         M.actions.wear({ object = object, target = slot })
--       end
--     end
--   end, 50)
-- end

---comment
-- M.prompt_fuse = function()
--   message.notify("You have:\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt("Fuse what?")
--     if index then
--       -- M.insert_action("fuse " .. index)
--       local words = utils.split_words(index)
--       if words then
--         M.actions.fuse({ object = words[1], target = words[2] })
--       end
--     end
--   end, 50)
-- end

---comment
-- M.prompt_rename = function()
--   message.notify("You have:\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt_one_word("Rename what?")
--     if index then
--       local name = M.prompt_one_word("New name?")
--       if name then
--         M.actions.rename({ object = index, target = name })
--       end
--     end
--   end, 50)
-- end

M.prompt_rename_to = function(request)
  local name = M.prompt_one_word("New name?")
  if name then
    M.actions.rename({ object = request.object, target = name })
  end
end

---comment
-- M.prompt_look = function()
--   message.notify("You have:\n0:self\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt_one_word("Look at what?")
--     if index then
--       -- M.insert_action("look " .. index)
--       M.actions.look({ object = index })
--     end
--   end, 50)
-- end

---comment
-- M.prompt_pilfer = function()
--   message.notify("You have:\n0:self\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt_one_word("Pilfer from what?")
--     if index then
--       M.actions.pilfer({ object = index })
--     end
--   end, 50)
-- end

---comment
-- M.prompt_eat = function()
--   message.notify("You have:\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt_one_word("Eat what?")
--     if index then
--       -- M.insert_action("eat " .. index)
--       M.actions.eat({ object = index })
--     end
--   end, 50)
-- end

---comment
-- M.prompt_drop = function()
--   message.notify("You have:\n" .. state.player.inventory:get_inventory_item_with_index())
--   vim.defer_fn(function()
--     local index = M.prompt_one_word("Drop what?")
--     if index then
--       -- M.insert_action("drop " .. index)
--       M.actions.drop({ object = index })
--     end
--   end, 50)
-- end

---comment
-- M.prompt_say = function()
--   vim.defer_fn(function()
--     local words = M.prompt("Say what?")
--     if words then
--       -- M.insert_action("say " .. words)
--       local w = utils.split_words(words)
--       if w then
--         M.actions.say({ object = w[1], target = w[2] })
--       end
--     end
--   end, 50)
-- end

---comment
-- M.prompt_rest = function()
--   vim.defer_fn(function()
--     local str = M.prompt_one_word("Rest how long?")
--     if str then
--       -- M.insert_action("rest " .. str)
--       M.actions.rest({ action = "rest", object = str })
--     end
--   end, 50)
-- end

---parse a string into an action and the request
---@param inserted_chars string
---@return function?
---@return Request?
M.parse_action = function(inserted_chars)
  local request = chat.parse_request(inserted_chars)
  if request == nil then
    return nil, nil
  end
  local action_word = M.synonyms[request.action] or request.action
  local action = M.actions[action_word]
  if action == nil then
    return chat.no_action, request
  else
    return action, request
  end
end

---perform an action from free text
---@param inserted_chars string
M.execute_action = function(inserted_chars)
  local action, request = M.parse_action(inserted_chars)
  if action then
    action(request)
  end
end

local directions = {
  { key = "h", name = "left" },
  { key = "j", name = "down" },
  { key = "k", name = "up" },
  { key = "l", name = "right" },
}

---comment
---@param bufnr number
---@param tick function
M.setup = function(bufnr, tick)
  M.tick = tick
  M.dynamic_keymaps(bufnr)
end

---create buffer local keymaps for every possible action, including containing inventory
---The name of the keymap should be a valid command to insert
---@param bufnr any
M.dynamic_keymaps = function(bufnr)
  M.remove_keymaps(bufnr)

  local wk = require("which-key")
  -- require("which-key").setup({
  --   triggers = {
  --     { "<leader>", mode = { "n", "v" } },
  --   },
  -- })

  local letters = utils.split_to_chars(constant_defs.letters)
  local add_group = function(key, desc)
    wk.add({ mode = { "n", "v" }, { M.leader_key .. key, desc = desc } })
  end
  local hide_group = function(key, desc)
    wk.add({ mode = { "n", "v" }, { M.leader_key .. key, desc = desc, hidden = true } })
  end
  local function map(key, func, desc)
    vim.keymap.set({ "n", "v" }, M.leader_key .. key, func, { buffer = bufnr, desc = desc })
  end

  local function direction_keymaps(key, func, name)
    add_group(key, name)
    for _, map_info in ipairs(directions) do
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

  map("?", M.actions.help, "help")
  -- map("?", function() M.insert_action("help") end, "help")
  map("i", M.actions.inventory, "inventory")
  -- map("i", function() M.insert_action("inventory") end, "inventory")

  -- map("w", M.prompt_wear, "wear")
  wear_maps("w", M.actions.wear, "wear")

  -- map("k", M.prompt_kick, "kick")
  direction_keymaps("k", M.actions.kick, "kick")

  -- map("f", M.prompt_fuse, "fuse")
  inv_inv_maps("f", M.actions.fuse, "fuse")

  -- map("r", M.prompt_rename, "rename")
  inv_maps("r", M.prompt_rename_to, "rename")

  -- map("l", M.prompt_look, "look")
  map("l0", function()
    M.actions.look({ object = "0" })
  end, "look self")
  inv_maps("l", M.actions.look, "look")
  add_group("l", "look")

  -- map("p", M.prompt_pilfer, "pilfer")
  inv_maps("p", M.actions.pilfer, "pilfer")

  direction_keymaps("P", M.actions.pick, "Pick")

  -- map("e", M.prompt_eat, "eat")
  inv_maps("e", M.actions.eat, "eat")

  -- map("d", M.prompt_drop, "drop")
  inv_maps("d", M.actions.drop, "drop")

  --TODO: could limit which spells you can say to the ones you've read?
  -- map("s", M.prompt_say, "say")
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
        state.scan_area(state.current_bufnr, player.movement.row, player.movement.col, player.vision:view_distance())
      local names = {}
      for _, enemy in ipairs(enemies) do
        table.insert(names, enemy.name)
      end
      for _, item in ipairs(items) do
        table.insert(names, item.name)
      end

      for i, name in ipairs(utils.unique(names)) do
        map("s" .. letters[index] .. letters[i], function()
          M.actions.say({ object = word, target = name })
        end, "say " .. word .. " " .. name)
      end
    end
  end

  add_group("R", "rest")
  for i = 1, 9, 1 do
    map("R" .. i, function()
      M.actions.rest({ action = "rest", object = tostring(i) })
    end, "Rest " .. tostring(i))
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
M.remove_keymaps = function(bufnr)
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

M.prompt_one_char = function(prompt)
  local result = M.prompt(prompt)
  if result and #result ~= 1 then
    message.notify("1 only")
    return nil
  end
  return result
end

---comment
---@param prompt string
---@return string|nil
M.prompt_one_word = function(prompt)
  local words = utils.split_words(M.prompt(prompt))
  if words then
    if #words ~= 1 then
      message.notify("1 only")
      return nil
    else
      return words[1]
    end
  end
  return nil
end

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

return M
