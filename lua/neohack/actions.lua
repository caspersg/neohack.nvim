local chat = require("neohack.chat")
local state = require("neohack.state")
local message = require("neohack.message")
local utils = require("neohack.utils")
local api = require("neohack.api")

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
--   api.async.defer(function()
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
--   api.async.defer(function()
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
--   api.async.defer(function()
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
--   api.async.defer(function()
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
--   api.async.defer(function()
--     local index = M.prompt_one_word("Pilfer from what?")
--     if index then
--       M.actions.pilfer({ object = index })
--     end
--   end, 50)
-- end

---comment
-- M.prompt_eat = function()
--   message.notify("You have:\n" .. state.player.inventory:get_inventory_item_with_index())
--   api.async.defer(function()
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
--   api.async.defer(function()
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
--   api.async.defer(function()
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

---comment
---@param tick function
M.setup = function(tick)
  M.tick = tick
  api.keymaps.dynamic_keymaps()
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
