local data = vim.fn.stdpath("data")
local lazy = vim.env.LAZY or data .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazy) then
  local output = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", lazy,
  })

  if vim.v.shell_error ~= 0 then error("Failed to install lazy.nvim: " .. output) end
end

vim.opt.rtp:prepend(lazy)

if vim.g.neovide then
  vim.g.neovide_transparency = 0.0
  vim.g.transparency = 0.8
end

local bone = { b = "h", n = "j", r = "k", s = "l", h = "b", j = "n", k = "r", l = "s" }

local cat = [[
   |\      _,,,---,,_
  /,`.-'`'    -.  ;-;;,_
 |,4-  ) )-,_. ,\ (  `'-'
'---''(_/--'  `-'\_)]]

-- Snacks centers each line separately, so keep the cat's rows the same width.
local header = cat:gsub("[^\n]+", function(line) return ("%-25s"):format(line) end) .. "\n\nHellooo ~ mia"

require("lazy").setup({
  { "AstroNvim/AstroNvim", version = "^7", import = "astronvim.plugins" },

  {
    "AstroNvim/astrocore",
    opts = {
      options = { opt = { wrap = true } },
      mappings = { n = bone, x = bone, s = bone },
    },
  },

  { "AstroNvim/astroui", opts = { colorscheme = "monokai-pro" } },

  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local preset = opts.dashboard.preset
      preset.header = header

      for _, item in ipairs(preset.keys) do
        if bone[item.key] then item.key = item.key:upper() end
      end
    end,
  },

  {
    "loctvl842/monokai-pro.nvim",
    opts = {
      override_scheme = function()
        local menu = { background = "#272427" }

        return { editorSuggestWidget = menu, editorHoverWidget = menu }
      end,

      override = function(scheme) return { FloatBorder = { bg = scheme.editorSuggestWidget.background } } end,
    },
  },

  { "xiyaowong/transparent.nvim", opts = { extra_groups = { "SnacksDashboardNormal" } } },

  { "AstroNvim/astrolsp", opts = { features = { signature_help = true } } },

  { "max397574/better-escape.nvim", enabled = false },
}, {
  lockfile = data .. "/lazy-lock.json",
  install = { colorscheme = { "astrotheme", "habamax" } },
  ui = { backdrop = 100 },
  performance = { rtp = { disabled_plugins = { "gzip", "netrwPlugin", "tarPlugin", "tohtml", "zipPlugin" } } },
})
