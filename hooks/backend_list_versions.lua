local http = require("http")
local json = require("json")
local index = require("../lib/index")

---@param ctx { tool: string }
function PLUGIN:BackendListVersions(ctx)
  local tool = ctx.tool

  -- Validate tool name
  if not tool or tool == "" then
    error("Tool name cannot be empty")
  end

  local data = index.fetch_index()
  if not data[tool] then
    error("Tool not found: " .. tool)
  end

  local remote_version = index.fetch_version(tool)

  return {
    versions = { remote_version },
  }
end
