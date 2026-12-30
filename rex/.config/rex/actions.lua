local terminal = "com.superlogical.terminal"

-- the focused pane's foreground process, with its name, pid and cwd
local function foreground(ctx)
	local proc = rex.block.call(terminal, "process", { block_id = ctx.block_id })
	return proc and proc.foreground
end

-- the focused pane's directory, from what the shell last reported or else its foreground process
local function focused_cwd(ctx)
	local pwd = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
	if pwd and pwd.pwd then
		return (pwd.pwd:gsub("^file://[^/]*", ""))
	end
	local fg = foreground(ctx)
	return fg and fg.cwd
end

-- a terminal pane layout running command, or a shell if command is nil, in cwd
local function shell(command, cwd)
	return rex.layout.block({ flavor = terminal .. ".shell", options = { command = command, cwd = cwd } })
end

-- a palette action that opens a floating pane in the focused pane's directory, running command or a shell
-- bounds is x, y, w, h as fractions of the window, nearly full-window by default
local function float(spec)
	rex.action({
		name = spec.name,
		title = spec.title,
		keywords = spec.keywords,
		run = function(ctx)
			local _, err = rex.session.new_layer({
				bounds = spec.bounds or { 0.05, 0.05, 0.9, 0.9 },
				layout = shell(spec.command, focused_cwd(ctx)),
				focus = true,
			})
			if err then
				error(err)
			end
		end,
	})
end

-- the scripts next to this file, and the float sizes they use
local scripts = os.getenv("HOME") .. "/.config/rex/"
local picker = { 0.25, 0.2, 0.5, 0.5 }
local prompt = { 0.3, 0.4, 0.4, 0.2 }

float({
	name = "scratch_float",
	title = "Scratch Terminal",
	keywords = "scratch terminal float",
	command = { "env", "REX_SCRATCH=1", os.getenv("SHELL") or "/bin/zsh", "-l" },
})

float({
	name = "lazygit_float",
	title = "Lazygit",
	keywords = "git lazygit float",
	command = { "env", "XDG_CONFIG_HOME=" .. os.getenv("HOME") .. "/.config", "COLORTERM=truecolor", "PATH=/opt/homebrew/bin:/usr/local/bin:" .. os.getenv("PATH") or "/usr/bin:/bin", "/opt/homebrew/bin/lazygit" },
})

float({
	name = "open_project",
	title = "Open Project",
	keywords = "project folder session open",
	command = { scripts .. "open-project.sh" },
	bounds = picker,
})

float({
	name = "azb_float",
	title = "Azure Boards",
	keywords = "azb azure boards devops float",
	command = { "env", "PATH=/opt/homebrew/bin:/usr/local/bin:" .. os.getenv("PATH") or "/usr/bin:/bin", os.getenv("HOME") .. "/dotfiles/scripts/azb" },
})

float({
	name = "bookmarks_float",
	title = "Bookmarks",
	keywords = "b bookmarks browser safari float",
	command = { "env", "B_POPUP=1", "PATH=/opt/homebrew/bin:/usr/local/bin:" .. os.getenv("PATH") or "/usr/bin:/bin", os.getenv("HOME") .. "/dotfiles/scripts/b" },
	bounds = picker,
})
