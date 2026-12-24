local o = vim.opt
o.number = true; o.termguicolors = true; o.expandtab = true; o.shiftwidth = 4; o.tabstop = 4
o.ignorecase = true; o.smartcase = true; o.clipboard = "unnamedplus"; o.showmode = false; o.laststatus = 3
o.modeline = false -- evita ejecutar opciones incrustadas en archivos ajenos
local h = function(g, v) vim.api.nvim_set_hl(0, g, v) end
h("Normal", { fg = "#d8dee3", bg = "NONE" }); h("Comment", { fg = "#7d8f99" }); h("LineNr", { fg = "#5b6b75" })
h("Statement", { fg = "#35dbe6" }); h("Identifier", { fg = "#8fd3dd" }); h("Constant", { fg = "#e6d3a0" })
h("String", { fg = "#9fd9c7" }); h("Type", { fg = "#5fa8c4" }); h("PreProc", { fg = "#5fa8c4" })
h("Visual", { bg = "#1f5a6b" }); h("StatusLine", { fg = "#d8dee3", bg = "#1c2f3a" })
h("Modo", { fg = "#0b0f12", bg = "#35dbe6", bold = true })
local m = { n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK", c = "COMMAND", R = "REPLACE", t = "TERMINAL" }
function _G.Modo() return m[vim.fn.mode()] or vim.fn.mode() end
o.statusline = "%#Modo# %{v:lua.Modo()} %#StatusLine# %f %m%=%{&fenc} < %{&ff} < %{&ft} %#Modo# %l:%c  %p%% "
