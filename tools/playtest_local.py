"""Play a Windows checkout with separate, persistent local playtest profiles."""
from datetime import datetime
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SLOTS = ("breve-1", "breve-2", "breve-3", "campagna-1", "campagna-2", "campagna-3")


def main() -> int:
    name = "Godot_v4.7.2-stable_win64_console.exe"
    locations = [ROOT / "tools/godot" / name, Path.home() / "Desktop" / name,
                 Path.home() / "Desktop" / name.removesuffix("_console.exe") / name]
    engine = next((p for p in locations if p.is_file()), None)
    if not engine:
        print("Godot 4.7.2 non trovato in tools/godot o sul Desktop.")
        return 1
    print("GALLICUS   /   Prove locali   /   Windows")
    base = ROOT / "artifacts" / "playtest"
    for n, slot in enumerate(SLOTS, 1):
        state = "già usato" if (base / slot).exists() else "nuovo"
        print(f"{n}   {slot:12}  {state}")
    print("Scegli lo stesso numero per riprendere. Ogni numero ha il proprio profilo.")
    choice = input("Profilo 1-6, invio per uscire > ").strip()
    if not choice:
        return 0
    if choice not in [str(i) for i in range(1, len(SLOTS) + 1)]:
        return 1
    folder = base / SLOTS[int(choice) - 1]
    folder.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, APPDATA=str(folder), LOCALAPPDATA=str(folder), XDG_DATA_HOME=str(folder))
    notes = folder / "osservazioni.md"
    if not notes.exists():
        notes.write_text("# Osservazioni\n\nLingua, risoluzione, input e movimento ridotto\n\n"
                         "Primo dubbio, previsione e risultato della quietanza\n\n"
                         "Aiuti, pause e minuti di lettura del fascicolo\n\n"
                         "Prima ripetizione, ultima scelta ricordata e motivo per continuare\n\n"
                         "Audio, affaticamento e comprensione del finale\n", encoding="utf-8")
    print(folder)
    with (folder / "sessioni.txt").open("a", encoding="utf-8") as log:
        print(datetime.now().isoformat(timespec="seconds"), "avvio", file=log, flush=True)
        result = subprocess.run([engine, "--path", ROOT], cwd=ROOT, env=env)
        print(datetime.now().isoformat(timespec="seconds"), "uscita", result.returncode, file=log)
    data = folder / "Godot/app_userdata/Gallicus/session_log.jsonl"
    if data.is_file():
        report = subprocess.run([sys.executable, "-I", "-X", "utf8", ROOT / "tools/session_timing_report.py", data],
                                capture_output=True, encoding="utf-8", check=True)
        (folder / "tempi.txt").write_text(report.stdout, encoding="utf-8")
        print(report.stdout)
    print("Appunti e tempi locali in", folder)
    if result.returncode == 0:
        input("Invio per chiudere.")
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
