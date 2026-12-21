local HOME = tern.getenv("HOME") or ""
local FILE_PICK = HOME .. "/.config/tmux/bin/tmux-file-pick"
local WORKSPACE_PLAN = tern.plugin.dir .. "/workspace_plan.py"

local function shell_quote(value)
	return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function focused_info(cx)
	local id = cx.session:focused()
	if not id then
		return nil
	end
	for _, pane in cx.session:panes() do
		if pane.pane == id then
			return pane
		end
	end
	return nil
end

local function open_popup(cx, cwd, command)
	local target = cx.session:focused()
	if not target then
		cx:toast("warning", "No focused pane")
		return
	end
	local launch = { command = command }
	if cwd and cwd ~= "" then
		launch.cwd = cwd
	end
	local pane = cx.layout:split(target, "right", launch)
	if not pane then
		cx:toast("error", "Could not open popup pane")
		return
	end
	local ok, err = cx.layout:float(pane, target, "tr", { focus = true, size = { 0.8, 0.8 } })
	if not ok then
		cx:toast("warning", "Could not float popup", err or "")
		return
	end
	cx.layout:focus(pane)
end

local function vim_like(program)
	if type(program) ~= "string" or program == "" then
		return false
	end
	local name = string.lower(program)
	name = name:gsub("diff$", "")
	if name == "fzf" then
		return true
	end
	if name == "view" or name == "gview" then
		return true
	end
	return name:match("^l?n?vim?x?$") ~= nil
end

local function send_control(cx, pane, byte)
	cx:run(pane, string.char(byte))
end

local function nav(direction, byte)
	return function(cx)
		local id = cx.session:focused()
		if not id then
			return
		end
		local info = focused_info(cx)
		if info and vim_like(info.program) then
			send_control(cx, id, byte)
		else
			cx:action("focus_pane:" .. direction)
		end
	end
end

local previous_focus = nil
local current_focus = nil

tern.on("focus", function(ev, _cx)
	if ev.pane ~= current_focus then
		previous_focus = current_focus
		current_focus = ev.pane
	end
end)

local function projects_root()
	local root = nil
	local config = HOME .. "/.config/tmux-bro.yaml"
	local ok, text = pcall(tern.fs.read, config, 65536)
	if ok and type(text) == "string" then
		for line in text:gmatch("[^\r\n]+") do
			local value = line:match("^%s*projects_dir:%s*(.-)%s*$")
			if value and value ~= "" then
				value = value:match('^"(.*)"$') or value:match("^'(.*)'$") or value
				if value ~= "" then
					root = value
					break
				end
			end
		end
	end
	return root or (HOME .. "/workspace")
end

local function fallback_projects()
	local root = projects_root()
	local paths = {}
	local ok, entries = pcall(tern.fs.list, root)
	if ok and type(entries) == "table" then
		for _, name in ipairs(entries) do
			local path = root .. "/" .. name
			if
				tern.fs.exists(path .. "/.git")
				or tern.fs.exists(path .. "/Cargo.toml")
				or tern.fs.exists(path .. "/package.json")
			then
				table.insert(paths, path)
			end
		end
	end
	return paths
end

local function leaf(pane)
	if type(pane.command) == "string" and pane.command ~= "" then
		return { launch = { command = pane.command } }
	end
	return {}
end

local function stack(panes, from, direction)
	local total = #panes
	if from >= total then
		return leaf(panes[from])
	end
	return {
		split = direction,
		ratio = 1 / (total - from + 1),
		[1] = leaf(panes[from]),
		[2] = stack(panes, from + 1, direction),
	}
end

local function build_tab(plan_tab)
	local spec = { cwd = plan_tab.cwd }
	if type(plan_tab.name) == "string" and plan_tab.name ~= "" then
		spec.name = plan_tab.name
	end
	local panes = plan_tab.panes or {}
	local count = #panes
	if count == 0 then
		return spec
	end
	if count == 1 then
		local only = leaf(panes[1])
		spec.launch = only.launch
		return spec
	end

	local layout = plan_tab.layout or "main-vertical"
	local ratio = tonumber(plan_tab.ratio) or 0.5

	if layout == "even-horizontal" then
		local root = stack(panes, 1, "right")
		root.cwd = plan_tab.cwd
		if spec.name then
			root.name = spec.name
		end
		return root
	end
	if layout == "even-vertical" then
		local root = stack(panes, 1, "down")
		root.cwd = plan_tab.cwd
		if spec.name then
			root.name = spec.name
		end
		return root
	end
	if layout == "main-horizontal" then
		spec.split = "down"
		spec.ratio = ratio
		spec[1] = leaf(panes[1])
		if count == 2 then
			spec[2] = leaf(panes[2])
		else
			spec[2] = stack(panes, 2, "right")
		end
		return spec
	end

	-- main-vertical is tmux-bro's default; tiled falls back to it.
	spec.split = "right"
	spec.ratio = ratio
	spec[1] = leaf(panes[1])
	if count == 2 then
		spec[2] = leaf(panes[2])
	else
		spec[2] = stack(panes, 2, "down")
	end
	return spec
end

local function find_named_session(cx, name)
	for _, session in cx.sessions:list() do
		if session.name == name then
			return session
		end
	end
	return nil
end

local function open_plan(cx, plan, directory)
	if type(plan.tabs) ~= "table" or #plan.tabs == 0 then
		cx:toast("error", "Workspace plan is empty", directory)
		return
	end
	local name = plan.session
	if type(name) ~= "string" or name == "" then
		local trimmed = directory:gsub("/+$", "")
		name = trimmed:match("([^/]+)$") or trimmed
	end
	local existing = find_named_session(cx, name)
	if existing then
		cx.sessions:switch(existing.id)
		return
	end

	local first_cwd = plan.tabs[1].cwd
	local created = cx.sessions:create({ name = name, cwd = first_cwd })
	local initial_tabs = {}
	for _, tab in cx.session:tabs() do
		if tab.session == created.id then
			table.insert(initial_tabs, tab)
		end
	end

	local built = 0
	local first_tab = nil
	local errors = {}
	for _, plan_tab in ipairs(plan.tabs) do
		local tab, err = cx.layout:tab(build_tab(plan_tab))
		if tab then
			built = built + 1
			if not first_tab then
				first_tab = tab
			end
		end
		if type(err) == "string" and err ~= "" then
			table.insert(errors, err)
		end
	end

	if built > 0 then
		for _, tab in ipairs(initial_tabs) do
			local layout = cx.session:layout(tab.id)
			local pane = layout and layout.focus or tab.pane
			if pane then
				pcall(function()
					cx.layout:close(pane)
				end)
			end
		end
		if first_tab then
			local layout = cx.session:layout(first_tab)
			if layout and layout.focus then
				pcall(function()
					cx.layout:focus(layout.focus)
				end)
			end
		end
	end

	if #errors > 0 then
		cx:toast("warning", "Workspace opened incomplete", table.concat(errors, ", "))
	end
end

local function open_project(cx, directory)
	local trimmed = directory:gsub("/+$", "")
	if trimmed == "" then
		return
	end
	local name = trimmed:match("([^/]+)$") or trimmed
	local existing = find_named_session(cx, name)
	if existing then
		cx.sessions:switch(existing.id)
		return
	end

	local ok, awaitable = pcall(function()
		return tern.process.run({ "python3", WORKSPACE_PLAN, trimmed }, { cwd = trimmed, timeout_ms = 8000 })
	end)
	if not ok then
		cx:toast("error", "Cannot start workspace helper", tostring(awaitable))
		return
	end
	awaitable:next(function(result, err, cx2)
		if not cx2 then
			return
		end
		if err or not result or result.status ~= 0 then
			local detail = err
			if result then
				detail = result.stderr ~= "" and result.stderr or result.stdout
			end
			cx2:toast("error", "Workspace plan failed", detail or trimmed)
			return
		end
		local decoded, plan = pcall(tern.json.decode, result.stdout)
		if not decoded or type(plan) ~= "table" then
			cx2:toast("error", "Workspace plan is not valid JSON", result.stdout)
			return
		end
		open_plan(cx2, plan, trimmed)
	end)
end

local function show_workspace_picker(cx, paths)
	local items = {}
	for _, session in cx.sessions:list() do
		table.insert(items, {
			label = session.name,
			detail = string.format("%d tabs", session.tabs or 0),
			group = "Live sessions",
			icon = "terminal",
			kind = "session",
			session_id = session.id,
		})
	end
	local seen = {}
	for _, path in ipairs(paths) do
		if path ~= "" and not seen[path] then
			seen[path] = true
			local name = path:match("([^/]+)/*$") or path
			table.insert(items, {
				label = path,
				detail = name,
				group = "Projects",
				icon = "folder",
				kind = "project",
				path = path,
			})
		end
	end
	table.insert(items, {
		label = "new project…",
		detail = "enter a directory",
		group = "New",
		icon = "plus",
		kind = "new",
	})

	cx:pick({
		placeholder = "workspace>",
		icon = "folder",
		action = "open",
		items = items,
	}):next(function(item, _err, cx2)
		if not item or not cx2 then
			return
		end
		if item.kind == "session" then
			cx2.sessions:switch(item.session_id)
		elseif item.kind == "project" then
			open_project(cx2, item.path)
		elseif item.kind == "new" then
			cx2:prompt({
				placeholder = "Project directory",
				icon = "folder",
				action = "open",
			}):next(function(text, _err2, cx3)
				if text and text ~= "" and cx3 then
					if text:sub(1, 1) == "~" then
						text = HOME .. text:sub(2)
					end
					open_project(cx3, text)
				end
			end)
		end
	end)
end

tern.command({
	id = "workspace",
	title = "Workspace picker",
	icon = "folder",
	run = function(cx)
		local ok, awaitable = pcall(function()
			return tern.process.run({ "zoxide", "query", "-l" }, { timeout_ms = 2000 })
		end)
		if not ok then
			show_workspace_picker(cx, fallback_projects())
			return
		end
		awaitable:next(function(result, _err, cx2)
			if not cx2 then
				return
			end
			if result and result.status == 0 and result.stdout ~= "" then
				local paths = {}
				for line in result.stdout:gmatch("[^\r\n]+") do
					if line ~= "" then
						table.insert(paths, line)
					end
				end
				show_workspace_picker(cx2, paths)
			else
				show_workspace_picker(cx2, fallback_projects())
			end
		end)
	end,
})

tern.command({
	id = "edit_file",
	title = "Edit project file in Helix popup",
	icon = "file",
	run = function(cx)
		local info = focused_info(cx)
		local cwd = info and info.cwd or nil
		local command = "env -u TMUX -u TMUX_PANE bash "
			.. shell_quote(FILE_PICK)
			.. " edit"
		open_popup(cx, cwd, command)
	end,
})

tern.command({
	id = "copy_path",
	title = "Copy project-relative path",
	icon = "file",
	run = function(cx)
		local info = focused_info(cx)
		local cwd = info and info.cwd or nil
		local command = "env -u TMUX -u TMUX_PANE bash "
			.. shell_quote(FILE_PICK)
			.. " copy"
		open_popup(cx, cwd, command)
	end,
})

tern.command({
	id = "lazygit",
	title = "Lazygit popup",
	icon = "branch",
	run = function(cx)
		local info = focused_info(cx)
		local cwd = info and info.cwd or nil
		open_popup(cx, cwd, "lazygit")
	end,
})

tern.command({
	id = "menu",
	title = "tmux menu popup",
	icon = "terminal",
	run = function(cx)
		cx:pick({
			placeholder = "tmux menu",
			icon = "terminal",
			action = "open",
			items = {
				{
					label = "cal",
					detail = "calendar",
					icon = "clock",
					command = [=[bash -c 'cal -n6; printf "\n\nPress any key"; read -r -n 1 -s']=],
				},
				{
					label = "btop",
					detail = "system monitor",
					icon = "gauge",
					command = "btop",
				},
				{
					label = "weather",
					detail = "wttr.in/Krasnodar",
					icon = "globe",
					command = [=[bash -c 'curl -s https://wttr.in/Krasnodar; printf "\n\nPress any key"; read -r -n 1 -s']=],
				},
			},
		}):next(function(item, _err, cx2)
			if item and cx2 then
				local info = focused_info(cx2)
				local cwd = info and info.cwd or nil
				open_popup(cx2, cwd, item.command)
			end
		end)
	end,
})

tern.command({
	id = "save",
	title = "Save workspace",
	icon = "check",
	run = function(cx)
		cx:toast("info", "Sessions are saved automatically", "Tern's daemon persists panes and scrollback")
	end,
})

tern.command({
	id = "rerun_all",
	title = "Rerun last command in every pane",
	icon = "terminal",
	run = function(cx)
		local id = cx.session:focused()
		if not id then
			return
		end
		local tab_id = nil
		local panes = cx.session:panes()
		for _, pane in panes do
			if pane.pane == id then
				tab_id = pane.tab
				break
			end
		end
		if not tab_id then
			return
		end
		for _, pane in panes do
			if pane.tab == tab_id then
				pcall(function()
					cx:run(pane.pane, "\x1b[A\r")
				end)
			end
		end
	end,
})

tern.command({
	id = "nav_left",
	title = "Pane left (vim-aware)",
	icon = "terminal",
	run = nav("left", 8),
})

tern.command({
	id = "nav_down",
	title = "Pane down (vim-aware)",
	icon = "terminal",
	run = nav("down", 10),
})

tern.command({
	id = "nav_up",
	title = "Pane up (vim-aware)",
	icon = "terminal",
	run = nav("up", 11),
})

tern.command({
	id = "nav_right",
	title = "Pane right (vim-aware)",
	icon = "terminal",
	run = nav("right", 12),
})

tern.command({
	id = "nav_last",
	title = "Last pane (vim-aware)",
	icon = "terminal",
	run = function(cx)
		local id = cx.session:focused()
		if not id then
			return
		end
		local info = focused_info(cx)
		if info and vim_like(info.program) then
			send_control(cx, id, 28)
			return
		end
		if previous_focus and previous_focus ~= id then
			for _, pane in cx.session:panes() do
				if pane.pane == previous_focus then
					cx.layout:focus(previous_focus)
					return
				end
			end
		end
		cx:action("previous_pane")
	end,
})
