local canvas = "#2E3440"
local surface = "#3B4252"
local selection = "#434C5E"
local border = "#4C566A"
local text = "#D8DEE9"
local emphasis = "#ECEFF4"
local muted = "#8793A7"
local value = "#8FBCBB"
local accent = "#88C0D0"
local keyword = "#81A1C1"
local diff = { add = "#3C4549", delete = "#3F3945", change = "#454649", text = "#523F4A" }

return {
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			style = "storm",
			transparent = true,
			cache = false, -- Keep local highlight overrides independent of the upstream cache.
			on_colors = function(colors)
				local roles = {
					bg = canvas, bg_dark = surface, bg_dark1 = canvas,
					bg_highlight = canvas, bg_sidebar = surface, bg_float = selection,
					bg_popup = selection, bg_statusline = surface, bg_visual = selection,
					bg_search = selection, border = border, border_highlight = accent,
					fg = text, fg_dark = text, fg_gutter = muted, fg_float = text,
					fg_sidebar = text, black = canvas, terminal_black = border,
					comment = muted, dark3 = border, dark5 = muted,
					blue = accent, blue0 = selection, blue1 = value, blue2 = accent,
					blue5 = keyword, blue6 = accent, blue7 = selection, cyan = keyword,
					green = value, green1 = value, green2 = value, teal = value,
					magenta = keyword, magenta2 = emphasis, orange = value,
					purple = keyword, red = text, red1 = emphasis, yellow = keyword,
					error = emphasis, warning = keyword, info = accent, hint = value,
					diff = diff,
					git = { add = "#A3BE8C", delete = "#BF616A", change = "#EBCB8B", ignore = muted },
					rainbow = { accent, value, keyword, emphasis, accent, value, keyword, emphasis },
				}
				for role, color in pairs(roles) do
					colors[role] = color
				end
				-- Embedded terminal programs use the same ANSI fallback as Ghostty.
				colors.terminal = {
					black = border, black_bright = muted, red = text, red_bright = emphasis,
					green = value, green_bright = value, yellow = keyword, yellow_bright = keyword,
					blue = keyword, blue_bright = keyword, magenta = value, magenta_bright = value,
					cyan = accent, cyan_bright = accent, white = text, white_bright = emphasis,
				}
			end,
			on_highlights = function(hl)
				hl.CursorLine = { bg = surface }
				-- Plain patches use readable text. Diff-mode line backgrounds preserve syntax.
				hl.diffAdded = { fg = text, bg = diff.add }
				hl.diffRemoved = { fg = text, bg = diff.delete }
				hl.diffChanged = { fg = text, bg = diff.change }
				hl.DiffText = { fg = emphasis, bg = diff.text }
				hl.DiffTextAdd = { fg = emphasis, bg = "#4B5653" }
				hl.CursorLine = { bg = surface }
				hl.Cursor = { fg = canvas, bg = accent }
				hl.Visual = { fg = emphasis, bg = selection }
				hl.PmenuSel = { fg = emphasis, bg = selection, bold = true }
				hl.PmenuMatch = { fg = emphasis, bg = selection, bold = true }
				hl.PmenuMatchSel = hl.PmenuSel
				hl.TabLineSel = { fg = emphasis, bg = selection, bold = true }
				hl.TabLine = { fg = text, bg = surface }
				hl.Whitespace = { fg = border }
				hl.Title = { fg = emphasis, bold = true }
				hl.Identifier = { fg = text }
				hl.Delimiter = { fg = text }
				hl.Boolean = { fg = keyword, bold = true }
				hl.Constant = { fg = value, bold = true }
				hl["@variable"] = { fg = text }
				hl["@variable.parameter"] = { fg = text }
				hl["@keyword.conditional"] = { fg = keyword, bold = true }
				hl["@keyword.repeat"] = { fg = keyword, bold = true }
				hl["@attribute"] = { fg = keyword, italic = true }
			end,
		},
		config = function(_, opts)
			require("tokyonight").setup(opts)
			vim.cmd.colorscheme("tokyonight")
		end,
	},
}
