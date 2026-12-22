---@meta

-- Omarchy injects this global before it loads personal bindings.
---@class OmarchyWorkspaces
---@field workspace_id fun(monitor: HL.Monitor, slot: integer): integer
---@field move_window fun(slot: integer, follow?: boolean): fun()

---@class OmarchyBindings
---@field rebind fun(keys: string, description: string, dispatcher: fun()|HL.Dispatcher|string, options?: table)
---@field workspaces OmarchyWorkspaces
---@field move_tab_to_workspace table<integer, {stay: fun(), follow: fun()}>
---@field move_tab_to_scratchpad fun()
---@field bind_expressions table<fun(), string>
---@type OmarchyBindings
o = {
  rebind = function(_, _, _, _) end,
  workspaces = {
    workspace_id = function(_, _) return 0 end,
    move_window = function(_, _) return function() end end,
  },
  move_tab_to_workspace = {},
  move_tab_to_scratchpad = function() end,
  bind_expressions = {},
}
