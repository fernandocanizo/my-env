---@meta

-- Omarchy injects this global before it loads personal bindings.
---@class OmarchyBindings
---@field rebind fun(keys: string, description: string, dispatcher: fun()|HL.Dispatcher|string, options?: table)
---@type OmarchyBindings
o = { rebind = function(_, _, _, _) end }
