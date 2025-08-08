-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")

local gears = require("gears")
local gfs = require("gears.filesystem")
local awful = require("awful")
require("awful.autofocus")
local wibox = require("wibox")
local beautiful = require("beautiful")
local naughty = require("naughty")
local menubar = require("menubar")
-- local hotkeys_popup = require("awful.hotkeys_popup")
-- local dpi = require("beautiful.xresources").apply_dpi

-- Enable hotkeys help widget for VIM and other apps
-- when client with a matching name is opened:
require("awful.hotkeys_popup.keys")

-- Run startup applications
require("startup")

if awesome.startup_errors then
	naughty.notify({
		preset = naughty.config.presets.critical,
		title = "Oops, there were errors during startup!",
		text = awesome.startup_errors,
	})
end
do
	local in_error = false
	awesome.connect_signal("debug::error", function(err)
		-- Make sure we don't go into an endless error loop
		if in_error then
			return
		end
		in_error = true

		naughty.notify({
			preset = naughty.config.presets.critical,
			title = "Oops, an error happened!",
			text = tostring(err),
		})
		in_error = false
	end)
end

-- Theme
beautiful.init(gears.filesystem.get_themes_dir() .. "default/theme.lua")
beautiful.font = "JetBrains Mono Nerd Font 11"
beautiful.menubar_bg_normal = "#111111"
beautiful.menubar_fg_normal = "#a9b1d6"
-- beautiful.menubar_border_color = "#87ff00"
-- beautiful.menubar_border_width = 1

terminal = "alacritty"
editor = os.getenv("EDITOR") or "nvim"
editor_cmd = terminal .. " -e " .. editor

ALT = "Mod1"
WIN = "Mod4"

awful.layout.layouts = {
	awful.layout.suit.max,
	awful.layout.suit.tile,
	awful.layout.suit.tile.left,
}

menubar.utils.terminal = terminal -- Set the terminal for applications that require it
-- menubar.geometry = { x = 0, y = -1 };

-- Wallpaper
local function set_wallpaper(s)
	if beautiful.wallpaper then
		local wallpaper = beautiful.wallpaper
		if type(wallpaper) == "function" then
			wallpaper = wallpaper(s)
		end
		gears.wallpaper.maximized(wallpaper, s, true)
	end
end
screen.connect_signal("property::geometry", set_wallpaper)

local seperator = wibox.widget.textbox("  ")

awful.screen.connect_for_each_screen(function(s)
	set_wallpaper(s)
	awful.tag({ "1", "2", "3", "4", "5", "6", "7:Spotify", "8", "9:Mail" }, s, awful.layout.layouts[1])
	s.mytaglist = awful.widget.taglist({
		screen = s,
		filter = awful.widget.taglist.filter.noempty,
		style = {
			shape = function(cr, wid, hei)
				gears.shape.rounded_rect(cr, wid, hei, 3)
			end,
		},
		layout = {
			spacing = 10,
			layout = wibox.layout.fixed.horizontal,
		},
	})

	s.mywibox = awful.wibar({ position = "top", screen = s, height = 25 })
	s.mywibox:setup({
		layout = wibox.layout.align.horizontal,
		{
			layout = wibox.layout.fixed.horizontal,
			awful.widget.layoutbox(s),
			seperator,
			s.mytaglist,
			seperator,
			awful.widget.keyboardlayout(),
			wibox.widget.systray(),
			wibox.widget.textclock('<span color="#a9b1d6"> %a %b %d, %H:%M </span>', 10),
		},
	})
	-- No borders when there is only one window
	s:connect_signal("arrange", function()
		local clients = awful.client.visible(s)
		local layout = awful.layout.getname(awful.layout.get(s))
		for _, c in pairs(clients) do
			if c.maximized or #clients == 1 or layout == "max" then
				c.border_width = 0
			else
				c.border_width = beautiful.border_width
			end
		end
	end)
end)

-- {{{ Key bindings
local globalkeys = gears.table.join(
	awful.key({ ALT }, "j", function()
		awful.client.focus.byidx(1)
	end, { description = "focus next by index", group = "client" }),
	awful.key({ ALT }, "k", function()
		awful.client.focus.byidx(-1)
	end, { description = "focus previous by index", group = "client" }),

	-- screen
	awful.key({ ALT }, ",", function()
		awful.screen.focus_relative(1)
	end, { description = "focus next screen", group = "screen" }),
	awful.key({ ALT, "Shift" }, "b", function()
		local s = awful.screen.focused()
		s.mywibox.visible = not s.mywibox.visible
	end, { description = "toggle wibox", group = "awesome" }),

	-- Layout manipulation
	awful.key({ ALT }, "space", function()
		awful.layout.inc(1)
	end, { description = "select next", group = "layout" }),
	awful.key({ ALT, "Shift" }, "j", function()
		awful.client.swap.byidx(1)
	end, { description = "swap with next client by index", group = "client" }),
	awful.key({ ALT, "Shift" }, "l", function()
		awful.tag.incmwfact(0.05)
	end, { description = "increase master width factor", group = "layout" }),
	awful.key({ ALT, "Shift" }, "h", function()
		awful.tag.incmwfact(-0.05)
	end, { description = "decrease master width factor", group = "layout" }),

	-- awful.key({ modkey, "Shift" }, "h", function()
	-- 	awful.tag.incnmaster(1, nil, true)
	-- end, { description = "increase the number of master clients", group = "layout" }),
	-- awful.key({ modkey, "Shift" }, "l", function()
	-- 	awful.tag.incnmaster(-1, nil, true)
	-- end, { description = "decrease the number of master clients", group = "layout" }),

	awful.key({ ALT, "Control" }, "h", function()
		awful.tag.incncol(1, nil, true)
	end, { description = "increase the number of columns", group = "layout" }),
	awful.key({ ALT, "Control" }, "l", function()
		awful.tag.incncol(-1, nil, true)
	end, { description = "decrease the number of columns", group = "layout" }),

	-- terminal
	awful.key({ ALT }, "Return", function()
		awful.spawn(terminal)
	end, { description = "open a terminal", group = "launcher" }),

	-- awesome
	awful.key({ ALT, "Shift" }, "r", awesome.restart, { description = "reload awesome", group = "awesome" }),
	awful.key({ ALT, "Shift" }, "q", awesome.quit, { description = "quit awesome", group = "awesome" }),

	-- Menubar
	awful.key({ ALT }, "p", function()
		menubar.show()
	end, { description = "show the menubar", group = "launcher" }),

	awful.key({ ALT }, "t", function(c)
		if awful.layout.getname() == "tile" then
			awful.layout.set(awful.layout.suit.tile.left)
		else
			awful.layout.set(awful.layout.suit.tile)
		end
	end, { description = "Toggle tiling", group = "client" }),

	awful.key({ ALT }, "m", function(c)
		if awful.layout.getname() == "max" then
			awful.layout.set(awful.layout.suit.tile)
		else
			awful.layout.set(awful.layout.suit.max)
		end
	end, { description = "Toggle maximize", group = "client" })
)

clientkeys = gears.table.join(
	awful.key({ ALT }, "q", function(c)
		c:kill()
	end, { description = "close", group = "client" }),

	awful.key({ ALT, "Shift" }, ",", function(c)
		c:move_to_screen()
	end, { description = "move to screen", group = "client" }),

	awful.key({ ALT, "Shift" }, "f", function(c)
		c.fullscreen = not c.fullscreen
		c:raise()
	end, { description = "toggle fullscreen", group = "client" }),

	awful.key({ ALT, "Control" }, "Return", function(c)
		c:swap(awful.client.getmaster())
	end, { description = "move to master", group = "client" })

	-- awful.key({ modkey, "Control" }, "m", function(c)
	-- 	c.maximized_vertical = not c.maximized_vertical
	-- 	c:raise()
	-- end, { description = "(un)maximize vertically", group = "client" }),
	-- awful.key({ modkey, "Shift" }, "m", function(c)
	-- 	c.maximized_horizontal = not c.maximized_horizontal
	-- 	c:raise()
	-- end, { description = "(un)maximize horizontally", group = "client" })

	-- awful.key(
	-- 	{ modkey, "Control" },
	-- 	"space",
	-- 	awful.client.floating.toggle,
	-- 	{ description = "toggle floating", group = "client" }
	-- ),
)

for i = 1, 9 do
	globalkeys = gears.table.join(
		globalkeys,
		-- View tag only.
		awful.key({ ALT }, "#" .. i + 9, function()
			local screen = awful.screen.focused()
			local tag = screen.tags[i]
			if tag then
				tag:view_only()
			end
		end, { description = "view tag #" .. i, group = "tag" }),
		-- Toggle tag display.
		awful.key({ ALT, "Control" }, "#" .. i + 9, function()
			local screen = awful.screen.focused()
			local tag = screen.tags[i]
			if tag then
				awful.tag.viewtoggle(tag)
			end
		end, { description = "toggle tag #" .. i, group = "tag" }),
		-- Move client to tag.
		awful.key({ ALT, "Shift" }, "#" .. i + 9, function()
			if client.focus then
				local tag = client.focus.screen.tags[i]
				if tag then
					client.focus:move_to_tag(tag)
				end
			end
		end, { description = "move focused client to tag #" .. i, group = "tag" }),
		-- Toggle tag on focused client.
		awful.key({ ALT, "Control", "Shift" }, "#" .. i + 9, function()
			if client.focus then
				local tag = client.focus.screen.tags[i]
				if tag then
					client.focus:toggle_tag(tag)
				end
			end
		end, { description = "toggle focused client on tag #" .. i, group = "tag" })
	)
end

clientbuttons = gears.table.join(
	awful.button({}, 1, function(c)
		c:emit_signal("request::activate", "mouse_click", { raise = true })
	end),
	awful.button({ ALT }, 1, function(c)
		c:emit_signal("request::activate", "mouse_click", { raise = true })
		awful.mouse.client.move(c)
	end),
	awful.button({ ALT }, 3, function(c)
		c:emit_signal("request::activate", "mouse_click", { raise = true })
		awful.mouse.client.resize(c)
	end)
)
root.keys(globalkeys)

awful.rules.rules = {
	-- All clients will match this rule.
	{
		rule = {},
		properties = {
			border_width = beautiful.border_width,
			border_color = beautiful.border_normal,
			focus = awful.client.focus.filter,
			raise = true,
			keys = clientkeys,
			buttons = clientbuttons,
			screen = awful.screen.preferred,
			placement = awful.placement.no_overlap + awful.placement.no_offscreen,
		},
	},
	-- Floating clients.
	{
		rule_any = {
			instance = {
				"DTA", -- Firefox addon DownThemAll.
				"copyq", -- Includes session name in class.
				"pinentry",
			},
			class = {
				"Arandr",
				"Blueman-manager",
				"Gpick",
				"Kruler",
				"MessageWin", -- kalarm.
				"Sxiv",
				"Tor Browser", -- Needs a fixed window size to avoid fingerprinting by screen size.
				"Wpa_gui",
				"veromix",
				"xtightvncviewer",

				-- NixOS
				".arandr-wrapped",
			},

			-- Note that the name property shown in xprop might be set slightly after creation of the client
			-- and the name shown there might not match defined rules here.
			name = {
				"Event Tester", -- xev.
			},
			role = {
				"AlarmWindow", -- Thunderbird's calendar.
				"ConfigManager", -- Thunderbird's about:config.
				"pop-up", -- e.g. Google Chrome's (detached) Developer Tools.
			},
		},
		properties = { floating = true },
	},
	{ rule_any = { type = { "normal", "dialog" } }, properties = { titlebars_enabled = false } },
}

-- Signal function to execute when a new client appears.
client.connect_signal("manage", function(c)
	if awesome.startup and not c.size_hints.user_position and not c.size_hints.program_position then
		awful.placement.no_offscreen(c)
	end
end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
	-- buttons for the titlebar
	local buttons = gears.table.join(
		awful.button({}, 1, function()
			c:emit_signal("request::activate", "titlebar", { raise = true })
			awful.mouse.client.move(c)
		end),
		awful.button({}, 3, function()
			c:emit_signal("request::activate", "titlebar", { raise = true })
			awful.mouse.client.resize(c)
		end)
	)
	awful.titlebar(c):setup({
		{ -- Left
			awful.titlebar.widget.iconwidget(c),
			buttons = buttons,
			layout = wibox.layout.fixed.horizontal,
		},
		{ -- Middle
			{ -- Title
				align = "center",
				widget = awful.titlebar.widget.titlewidget(c),
			},
			buttons = buttons,
			layout = wibox.layout.flex.horizontal,
		},
		{ -- Right
			awful.titlebar.widget.floatingbutton(c),
			awful.titlebar.widget.maximizedbutton(c),
			awful.titlebar.widget.stickybutton(c),
			awful.titlebar.widget.ontopbutton(c),
			awful.titlebar.widget.closebutton(c),
			layout = wibox.layout.fixed.horizontal(),
		},
		layout = wibox.layout.align.horizontal,
	})
end)

-- Focus follows mouse
client.connect_signal("mouse::enter", function(c)
	c:emit_signal("request::activate", "mouse_enter", { raise = false })
end)
client.connect_signal("focus", function(c)
	c.border_color = beautiful.border_focus
end)
client.connect_signal("unfocus", function(c)
	c.border_color = beautiful.border_normal
end)

-- awful.util.spawn_with_shell("pgrep -u" .. os.getenv("USER") .. "-x " .. cmd .. " > /dev/null || (" .. cmd .. ")")
-- awful.spawn("nm-applet")
-- awful.spawn("flameshot")
-- awful.spawn("picom --backend glx --vsync -b")
-- awful.spawn("feh --bg-center /home/mx/Downloads/cyberpunk-city-dpqrj66joh42kt7d.jpg")
-- awful.spawn("systemctl --user start ssh-agent.service")
