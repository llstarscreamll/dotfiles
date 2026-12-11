-- Omarchy only (macOS imports these in lua/config/lazy.lua). Omarchy owns
-- lazy.lua, so the extras are imported here, after `plugins`; that trips
-- LazyVim's import-order check, hence it is disabled.
vim.g.lazyvim_check_order = false
vim.opt.spelllang = { "en", "es" }

return {
  { import = "lazyvim.plugins.extras.lang.markdown" },
  { import = "lazyvim.plugins.extras.lang.json" },
  { import = "lazyvim.plugins.extras.formatting.prettier" },
}
