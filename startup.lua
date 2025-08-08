local awful = require("awful")
local utils = require("utils")

awful.spawn.with_shell(utils.pgrep_wrap("nm-applet"))
awful.spawn.with_shell(utils.pgrep_wrap("flameshot"))
awful.spawn.with_shell(utils.pgrep_wrap("picom --backend glx --vsync -b"))
awful.spawn.with_shell(utils.pgrep_wrap("systemctl --user start ssh-agent.service"))
awful.spawn.with_shell(utils.pgrep_wrap("feh --bg-center ./wallpaper"))
