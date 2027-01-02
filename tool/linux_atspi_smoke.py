#!/usr/bin/env python3
"""Exercise the native Lernraum bundle on a private AT-SPI session.

Run with /usr/bin/python3 on an interactive Linux desktop with PyGObject,
AT-SPI, gdbus, and dbus-run-session. The optional Orca check only lists apps.
"""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time


def private_session(binary, locked_entry=False):
    if not shutil.which("dbus-run-session") or not shutil.which("gdbus"):
        raise RuntimeError("dbus-run-session and gdbus are required")
    if not os.environ.get("WAYLAND_DISPLAY") and not os.environ.get("DISPLAY"):
        raise RuntimeError("A running Wayland or X11 desktop is required")

    with tempfile.TemporaryDirectory(prefix="lernraum-atspi-") as work:
        paths = {kind: Path(work) / kind.lower() for kind in ("CACHE", "CONFIG", "DATA", "RUNTIME", "STATE")}
        for path in paths.values():
            path.mkdir(mode=0o700)
        env = dict(os.environ)
        wayland = env.get("WAYLAND_DISPLAY")
        if wayland and not Path(wayland).is_absolute():
            env["WAYLAND_DISPLAY"] = str(Path(env["XDG_RUNTIME_DIR"]) / wayland)
        for key in ("AT_SPI_BUS_ADDRESS", "DBUS_SESSION_BUS_ADDRESS"):
            env.pop(key, None)
        env.update({f"XDG_{kind}_HOME" if kind != "RUNTIME" else "XDG_RUNTIME_DIR": str(path)
                    for kind, path in paths.items()})
        env.update(GSETTINGS_BACKEND="memory", GTK_USE_PORTAL="0")
        command = ["dbus-run-session", "--", sys.executable, __file__,
                   "--inside-private-session", str(binary)]
        if locked_entry:
            command.append("--locked-entry")
        return subprocess.run(command, env=env, check=False).returncode


def check_bundle(binary, locked_entry=False):
    try:
        import gi
        gi.require_version("Atspi", "2.0")
        from gi.repository import Atspi, GLib
    except (ImportError, ValueError) as error:
        raise RuntimeError("Install the system PyGObject and AT-SPI bindings") from error

    status_call = ["gdbus", "call", "--session", "--dest", "org.a11y.Bus",
                   "--object-path", "/org/a11y/bus", "--method"]
    for prop in ("IsEnabled", "ScreenReaderEnabled"):
        subprocess.run(
            [*status_call, "org.freedesktop.DBus.Properties.Set",
             "org.a11y.Status", prop, "<true>"],
            check=True, stdout=subprocess.DEVNULL, timeout=8,
        )
    status = subprocess.check_output(
        [*status_call, "org.freedesktop.DBus.Properties.GetAll", "org.a11y.Status"],
        text=True, timeout=8,
    ).strip()
    print(f"Private AT-SPI session: {status}", flush=True)

    # Role names are localized and differ across AT-SPI versions.
    buttons = (Atspi.Role.PUSH_BUTTON,)
    text_fields = (Atspi.Role.TEXT, Atspi.Role.ENTRY)
    listener = Atspi.EventListener.new(lambda _event: None)
    listener.register("object:children-changed")
    listener.register("object:state-changed:focused")
    context = GLib.MainContext.default()

    def children(node):
        for index in range(node.get_child_count()):
            try:
                child = node.get_child_at_index(index)
            except GLib.Error:
                # The accessibility tree can change while a route is opening.
                continue
            if child is not None:
                yield child

    def tree(node, depth=0):
        yield node
        if depth < 40:
            for child in children(node):
                yield from tree(child, depth + 1)

    def await_node(description, search, *, refresh=None):
        deadline = time.monotonic() + 16
        refresh_at = time.monotonic() + 1
        last_error = None
        while time.monotonic() < deadline:
            if process.poll() is not None:
                raise RuntimeError(f"Lernraum exited with status {process.returncode} while locating {description}")
            while context.pending():
                context.iteration(False)
            try:
                match = next(search(), None)
            except GLib.Error as error:
                last_error = error
                match = None
            if match is not None:
                return match
            if refresh is not None and time.monotonic() >= refresh_at:
                # Retry a missing subtree without disabling the cache for every
                # role and state read. Each uncached read is a D-Bus round trip.
                refresh()
                refresh_at = time.monotonic() + 1
            time.sleep(.075)
        details = f" ({last_error.message})" if last_error else ""
        raise RuntimeError(f"AT-SPI could not locate {description}{details}")

    def control(label, roles, *, state=None):
        return await_node(
            label,
            lambda: (
                node for node in tree(application)
                if label in (node.get_name() or "")
                and node.get_role() in roles
                and (state is None or node.get_state_set().contains(state))
            ),
            refresh=application.clear_cache,
        )

    def activate(label):
        if not control(label, buttons, state=Atspi.StateType.ENABLED).do_action(0):
            raise RuntimeError(f"AT-SPI could not activate {label}")

    # The binary and all temporary application settings belong to this session.
    process = subprocess.Popen(
        [str(binary)],
        env=dict(os.environ, GTK_MODULES="atk-bridge", NO_AT_BRIDGE="0"),
    )
    application = None
    try:
        application = await_node("the Lernraum process", lambda: (
            node for node in children(Atspi.get_desktop(0))
            if node.get_process_id() == process.pid
        ))
        if locked_entry:
            control("Profilzugang freigeben", buttons, state=Atspi.StateType.ENABLED)
            for node in tree(application):
                if node.get_role() in text_fields or any(
                    label in (node.get_name() or "")
                    for label in ("Lernprofil anlegen", "Profilkennung", "Mathematik üben")
                ):
                    raise RuntimeError("Protected controls exposed before approval")
            print("AT-SPI found the locked German entry without profile or lesson controls.")
            return 0
        control("Lernprofil anlegen", buttons)
        if shutil.which("orca"):
            apps = subprocess.run(
                ["orca", "--list-apps"], capture_output=True, text=True,
                check=True, timeout=8,
            )
            if "lernraum" not in apps.stdout.lower():
                raise RuntimeError("Orca did not list the Lernraum process")
            print("Orca lists Lernraum.", flush=True)

        activate("Lernprofil anlegen")
        entry = control("Fantasiename", text_fields, state=Atspi.StateType.EDITABLE)
        if not entry.set_text_contents("Wolke"):
            raise RuntimeError("AT-SPI could not fill in the fictional profile")
        activate("Speichern")
        activate("Mathematik üben")
        activate("Los geht’s")
        for label in ("Vorlesen", "Prüfen", "Pause machen"):
            control(label, buttons)
        print("AT-SPI created a temporary profile and found the three mathematics controls.")
    except (RuntimeError, GLib.Error):
        if application is not None and process.poll() is None:
            try:
                roles = {}
                names = []
                for node in tree(application):
                    role = node.get_role()
                    roles[role.value_nick] = roles.get(role.value_nick, 0) + 1
                    if len(names) < 30 and (name := node.get_name()):
                        names.append(f"{role.value_nick}: {name!r}")
                print(f"AT-SPI roles in Lernraum: {roles}", file=sys.stderr)
                print(f"AT-SPI named nodes in Lernraum: {', '.join(names) or '(none)'}",
                      file=sys.stderr)
            except GLib.Error as error:
                print(f"AT-SPI tree unavailable for diagnostics: {error.message}", file=sys.stderr)
        raise
    finally:
        if process.poll() is None:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()
        listener.deregister("object:children-changed")
        listener.deregister("object:state-changed:focused")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "binary", nargs="?", type=Path,
        default=Path(__file__).resolve().parents[1] / "build/linux/x64/release/bundle/lernraum",
    )
    parser.add_argument("--inside-private-session", action="store_true", help=argparse.SUPPRESS)
    parser.add_argument("--locked-entry", action="store_true",
                        help="Check only the German pre-approval surface, without device authentication")
    args = parser.parse_args()
    binary = args.binary.resolve()
    try:
        if not binary.is_file() or not os.access(binary, os.X_OK):
            raise RuntimeError(f"Build or supply the executable Linux bundle: {binary}")
        if args.inside_private_session:
            if os.environ.get("GSETTINGS_BACKEND") != "memory":
                raise RuntimeError("This smoke test requires the private, in-memory settings backend")
            return check_bundle(binary, args.locked_entry)
        return private_session(binary, args.locked_entry)
    except (RuntimeError, subprocess.SubprocessError) as error:
        print(error, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
