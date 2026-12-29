#!/usr/bin/env python3
"""Compact status provider for Herdr tab_bar_right (Cyberpunk-Neon experiment)."""
import json
import os
import subprocess
import sys


def main() -> None:
    herdr = os.environ.get("HERDR_BIN_PATH") or "herdr"
    try:
        res = subprocess.run(
            [herdr, "api", "snapshot"],
            capture_output=True,
            text=True,
            timeout=1.5,
        )
        if res.returncode != 0:
            return
        snap = json.loads(res.stdout)["result"]["snapshot"]
    except Exception:
        return

    ws_id = snap.get("focused_workspace_id")
    tab_id = snap.get("focused_tab_id")
    pane_id = snap.get("focused_pane_id")

    ws_label = ""
    for ws in snap.get("workspaces", []):
        if ws.get("workspace_id") == ws_id:
            ws_label = ws.get("label") or ws_id or ""
            break

    pane_count = 0
    for tab in snap.get("tabs", []):
        if tab.get("tab_id") == tab_id:
            pane_count = int(tab.get("pane_count") or 0)
            break

    cwd = ""
    for pane in snap.get("panes", []):
        if pane.get("pane_id") == pane_id:
            cwd = pane.get("foreground_cwd") or pane.get("cwd") or ""
            break

    branch = ""
    if cwd and os.path.isdir(cwd):
        try:
            g = subprocess.run(
                ["git", "-C", cwd, "rev-parse", "--abbrev-ref", "HEAD"],
                capture_output=True,
                text=True,
                timeout=0.5,
            )
            if g.returncode == 0:
                branch = g.stdout.strip()
        except Exception:
            pass

    parts = []
    if ws_label:
        parts.append(ws_label)
    if branch:
        parts.append(f"⎇ {branch}")
    if pane_count > 0:
        parts.append(f"{pane_count} {'pane' if pane_count == 1 else 'panes'}")

    sys.stdout.write(" │ ".join(parts))


if __name__ == "__main__":
    main()
