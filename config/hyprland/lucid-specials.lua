-- written by Lucid Settings > Workspaces, and rewritten on every change there
return {
    keep = true,
    hide_on_switch = false,
    dim = 0.2,
    blur = false,
    gaps = 0,
    workspaces = {
        special = { enabled = true, apps = {} },
        music = { enabled = true, apps = {} },
        comms = { enabled = true, apps = {} },
        todo = { enabled = true, apps = {} },
        sysmon = { enabled = true, apps = {
            { name = "htop", cmd = "if command -v wezterm >/dev/null 2>&1; then exec wezterm start --class 'lucid.htop' -- 'htop'; elif command -v kitty >/dev/null 2>&1; then exec kitty --class 'lucid.htop' -e 'htop'; elif command -v foot >/dev/null 2>&1; then exec foot --app-id='lucid.htop' 'htop'; elif command -v alacritty >/dev/null 2>&1; then exec alacritty --class 'lucid.htop' -e 'htop'; elif command -v ghostty >/dev/null 2>&1; then exec ghostty --class='lucid.htop' -e 'htop'; fi", class = { "lucid.htop" } },
        } },
    },
}
