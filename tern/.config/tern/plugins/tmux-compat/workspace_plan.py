#!/usr/bin/env python3
"""Print a Tern workspace plan matching tmux-bro for a project directory."""

import glob
import json
import os
import shlex
import subprocess
import sys

try:
    import yaml
except ImportError:
    yaml = None

try:
    import tomllib
except ImportError:
    tomllib = None


def load_global_config():
    path = os.path.join(os.path.expanduser("~"), ".config", "tmux-bro.yaml")
    if not os.path.isfile(path) or yaml is None:
        return {}
    try:
        with open(path) as f:
            return yaml.safe_load(f) or {}
    except Exception:
        return {}


def git_root(directory):
    try:
        result = subprocess.run(
            ["git", "rev-parse", "--show-toplevel"],
            check=True,
            capture_output=True,
            text=True,
            cwd=directory,
        )
        return result.stdout.strip()
    except (subprocess.SubprocessError, FileNotFoundError, OSError):
        return None


def load_project_config(directory):
    root = git_root(directory)
    paths = []
    if root:
        paths.append(os.path.join(root, ".tmux-bro.yaml"))
    if not root or os.path.normpath(root) != os.path.normpath(directory):
        paths.append(os.path.join(directory, ".tmux-bro.yaml"))
    for path in paths:
        if not os.path.isfile(path) or yaml is None:
            continue
        try:
            with open(path) as f:
                return yaml.safe_load(f) or {}
        except Exception:
            return {}
    return {}


def _expand_patterns(directory, patterns):
    dirs = []
    for pattern in patterns:
        if not isinstance(pattern, str):
            continue
        if "*" not in pattern:
            path = os.path.join(directory, pattern)
            if os.path.isdir(path):
                dirs.append(path)
            continue
        for path in glob.glob(os.path.join(directory, pattern)):
            if os.path.isdir(path):
                dirs.append(path)
    return dirs or None


def detect_npm_workspace(directory):
    path = os.path.join(directory, "package.json")
    if not os.path.isfile(path):
        return None
    try:
        with open(path) as f:
            data = json.load(f)
        workspaces = data.get("workspaces")
        if isinstance(workspaces, list):
            patterns = workspaces
        elif isinstance(workspaces, dict) and isinstance(
            workspaces.get("packages"), list
        ):
            patterns = workspaces["packages"]
        else:
            return None
        return _expand_patterns(directory, patterns)
    except Exception:
        return None


def detect_pnpm_workspace(directory):
    path = os.path.join(directory, "pnpm-workspace.yaml")
    if not os.path.isfile(path) or yaml is None:
        return None
    try:
        with open(path) as f:
            data = yaml.safe_load(f) or {}
        patterns = data.get("packages")
        if not isinstance(patterns, list):
            return None
        return _expand_patterns(directory, patterns)
    except Exception:
        return None


def detect_cargo_workspace(directory):
    path = os.path.join(directory, "Cargo.toml")
    if not os.path.isfile(path) or tomllib is None:
        return None
    try:
        with open(path, "rb") as f:
            data = tomllib.load(f)
        members = data.get("workspace", {}).get("members")
        if not isinstance(members, list):
            return None
        return _expand_patterns(directory, members)
    except Exception:
        return None


def detect_workspace(directory):
    for detector in (
        detect_pnpm_workspace,
        detect_npm_workspace,
        detect_cargo_workspace,
    ):
        found = detector(directory)
        if found:
            return found
    return None


def detect_package_manager(directory):
    if os.path.exists(os.path.join(directory, "pnpm-lock.yaml")):
        return "pnpm"
    if os.path.exists(os.path.join(directory, "yarn.lock")):
        return "yarn"
    if os.path.exists(os.path.join(directory, "package-lock.json")):
        return "npm"
    if os.path.exists(os.path.join(directory, "Cargo.lock")) or os.path.isfile(
        os.path.join(directory, "Cargo.toml")
    ):
        return "cargo"
    if os.path.exists(os.path.join(directory, "package.json")):
        return "npm"
    return "unknown"


def has_package_json_dev_script(directory):
    path = os.path.join(directory, "package.json")
    if not os.path.isfile(path):
        return False
    try:
        with open(path) as f:
            data = json.load(f)
        scripts = data.get("scripts")
        return isinstance(scripts, dict) and "dev" in scripts
    except Exception:
        return False


def ratio_of(value, default=0.5):
    if isinstance(value, str):
        value = value.strip()
        if value.endswith("%"):
            try:
                return max(0.05, min(0.95, float(value[:-1]) / 100.0))
            except ValueError:
                return default
        try:
            number = float(value)
            if 0.0 < number <= 1.0:
                return number
        except ValueError:
            pass
    elif isinstance(value, (int, float)) and 0.0 < value <= 1.0:
        return float(value)
    return default


def stay_open_command(parts, shell):
    return "; ".join(parts + [f"exec {shlex.quote(shell)} -l"])


def pane_commands(directory, editor, package_manager, dev_command, shell):
    activate = os.path.join(directory, "venv", "bin", "activate")
    source = []
    if os.path.isfile(activate):
        source.append(f"source {shlex.quote(activate)}")

    panes = [{"role": "editor", "command": stay_open_command(source + [editor], shell)}]
    has_dev = has_package_json_dev_script(directory) or dev_command is not None
    if has_dev:
        if dev_command:
            run = dev_command
        elif package_manager == "npm":
            run = "npm run dev"
        else:
            run = f"{package_manager} dev"
        panes.append(
            {"role": "dev", "command": stay_open_command(source + [run], shell)}
        )
    panes.append(
        {
            "role": "shell",
            "command": stay_open_command(source, shell) if source else None,
        }
    )
    return panes


def build_plan(directory):
    directory = os.path.abspath(os.path.expanduser(directory))
    if not os.path.isdir(directory):
        raise SystemExit(f"not a directory: {directory}")

    global_config = load_global_config()
    project_config = load_project_config(directory)
    layout = project_config.get("layout", global_config.get("layout", "main-vertical"))
    main_width = project_config.get(
        "main_pane_width", global_config.get("main_pane_width", "50%")
    )
    main_height = project_config.get(
        "main_pane_height", global_config.get("main_pane_height", "50%")
    )
    ratio = ratio_of(main_height if layout == "main-horizontal" else main_width)

    editor = os.environ.get("EDITOR") or "helix"
    shell = os.environ.get("SHELL") or "/usr/bin/fish"
    package_dirs = detect_workspace(directory)
    package_manager = detect_package_manager(directory)
    default_dev = project_config.get("dev_command")
    package_configs = project_config.get("packages") or {}
    tabs = []

    if package_dirs:
        for package_dir in package_dirs:
            package_name = os.path.basename(package_dir)
            package_config = package_configs.get(package_name) or {}
            if isinstance(package_config, dict) and "dev_command" in package_config:
                dev_command = package_config.get("dev_command")
            else:
                dev_command = default_dev
            tabs.append(
                {
                    "name": package_name,
                    "cwd": package_dir,
                    "layout": layout,
                    "ratio": ratio,
                    "panes": pane_commands(
                        package_dir, editor, package_manager, dev_command, shell
                    ),
                }
            )
    else:
        tabs.append(
            {
                "name": None,
                "cwd": directory,
                "layout": layout,
                "ratio": ratio,
                "panes": pane_commands(
                    directory, editor, package_manager, default_dev, shell
                ),
            }
        )

    return {
        "session": os.path.basename(directory.rstrip("/")) or directory,
        "tabs": tabs,
    }


def main():
    if len(sys.argv) != 2:
        raise SystemExit("usage: workspace_plan.py DIR")
    try:
        plan = build_plan(sys.argv[1])
    except SystemExit:
        raise
    except Exception as error:
        raise SystemExit(str(error))
    print(json.dumps(plan))


if __name__ == "__main__":
    main()
