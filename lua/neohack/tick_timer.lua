local M = {
  events = {},
}

---comment
---@param total_ticks integer
---@param per_tick function(tick_count: integer): boolean return true if event continues
M.add_event = function(total_ticks, per_tick)
  local ticks = total_ticks
  table.insert(M.events, function()
    ticks = ticks - 1
    return per_tick(ticks)
  end)
end

---comment
M.on_tick = function()
  local new_events = {}
  for _, event in pairs(M.events) do
    if not event() then
      table.insert(new_events, event)
    end
  end
  M.events = new_events
end

return M
