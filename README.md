# awesome
awesome wm config

# Testing

Run awesome in x window. `Ctrl+Shift` to capture and release the input.

```bash
Xephyr :2 -ac -br -noreset -screen 800x600 &
DISPLAY=:2.0 awesome -c ./rc.lua
```
