local M = {}

local http = require("http")
local json = require("json")
function M.fetch_index()
  -- TODO: cache the index locally to avoid repeated network calls
  local api_url =
  "https://api.github.com/repos/cargo-prebuilt/index/releases/tags/stable-index"

  local resp, err = http.get({
    url = api_url,
  })

  if err then
    error("Failed to fetch index from API: " .. err)
  end

  if resp.status_code ~= 200 then
    error("API returned status " .. resp.status_code)
  end

  local data = json.decode(resp.body)
  local packages = {}
  for _, asset in ipairs(data.assets) do
    local name = asset.name
    packages[name] = true
  end
  return packages
end

---@param tool string
function M.fetch_version(tool)
  local api_url =
      "https://github.com/cargo-prebuilt/index/releases/download/stable-index/" .. tool

  local resp, err = http.get({
    url = api_url,
  })

  if err then
    error("Failed to fetch index from API: " .. err)
  end

  if resp.status_code ~= 200 then
    error("API returned status " .. resp.status_code)
  end

  return string.gsub(resp.body, "^%s*(.-)%s*$", "%1") -- trim whitespace
end

function M.fetch_version_info(tool, version)
  local api_url =
      "https://api.github.com/repos/cargo-prebuilt/index/releases/tags/" .. tool .. "-" .. version

  local resp, err = http.get({
    url = api_url,
  })

  if err then
    error("Failed to fetch version info from API: " .. err)
  end

  if resp.status_code ~= 200 then
    error("API returned status " .. resp.status_code)
  end

  local data = json.decode(resp.body)
  local assets = {}
  for _, asset in ipairs(data.assets) do
    local name = asset.name
    local url = asset.browser_download_url
    if name:match("%.tar%.gz$") then
      -- strip the .tar.gz suffix to get the target triple
      assets[name:sub(1, #name - 7)] = {
        url = url,
      }
    end
  end

  return assets
end

function M.available_targets()
  if RUNTIME.osType == "windows" then
    if RUNTIME.archType == "amd64" then
      return { "x86_64-pc-windows-msvc" }
    elseif RUNTIME.archType == "arm64" then
      return { "aarch64-pc-windows-msvc" }
    end
  elseif RUNTIME.osType == "linux" then
    -- TODO: allow user to choose between gnu and musl
    if RUNTIME.archType == "amd64" then
      return { "x86_64-unknown-linux-gnu", "x86_64-unknown-linux-musl" }
    elseif RUNTIME.archType == "arm64" then
      return { "aarch64-unknown-linux-gnu", "aarch64-unknown-linux-musl" }
    elseif RUNTIME.archType == "armv7l" then
      return { "armv7-unknown-linux-gnueabihf", "armv7-unknown-linux-musleabihf" }
    end
  elseif RUNTIME.osType == "darwin" then
    if RUNTIME.archType == "amd64" then
      return { "x86_64-apple-darwin" }
    elseif RUNTIME.archType == "arm64" then
      return { "aarch64-apple-darwin" }
    end
  end
  return {}
end

return M
