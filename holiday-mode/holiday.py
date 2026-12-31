#!/usr/bin/env python3
"""UserPromptSubmit hook: u holiday modu, kad čovjek pošalje poruku, iskoči prozor sa srcem i podsjeti ga na odmor.

Uključeno je dok postoji ~/.claude/holiday/ukljucen. Prozor iskoči na prvu poruku, pa najviše jednom u 45 minuta
za sve sesije zajedno. Radi u WSL-u, prozor crta Windows (prozor.ps1). Poruke su u poruke.txt.
Da vidiš prozor odmah: python3 holiday.py proba
"""
import base64, fcntl, json, os, re, subprocess, sys, time
from pathlib import Path

SKILL = Path(__file__).resolve().parent
FOLDER = Path.home() / ".claude/holiday"
PS = os.environ.get("HOLIDAY_PS", "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe")
RAZMAK = 45 * 60
# Ovako počinju poruke koje u sesiju ne šalje čovjek: završen posao iz pozadine, druga sesija, nastavak poslije limita, /loop.
NIJE_COVJEK = re.compile(r"\s*(<(task-notification|system-reminder|cross-session-message|teammate-message)\b|Another Claude session sent a message"
                         r"|\[Cross-session |# Autonomous loop|# Loop tasks \(from|# /loop tick|Your claude\.ai usage limit has reset)")
GASI = re.compile(r"\bholiday([\s-]mode)?\s+off\b|\b(u?gasi|isklju[čc]i|prekini)\b.{0,20}\bholiday\b|\bvrati(o|la) sam se\b", re.I)  # ko gasi holiday mode, ne treba mu prozor
UPUTSTVO = ("Korisniku je upravo iskočio prozor koji ga podsjeća na odmor. Uradi što traži u ovoj poruci, a uz to učitaj "
            "skill `privodjenje-kraju` i radi po njemu. Ako je privođenje već u toku, samo nastavi.")


def covjek(poruka):
    # `claude -p` i SDK agenti imaju ulaz „sdk-…”, a sesije bez čovjeka ATTENDED=0.
    return not (os.environ.get("CLAUDE_CODE_ENTRYPOINT", "").startswith("sdk")
                or os.environ.get("CLAUDE_CODE_SESSION_ATTENDED") == "0" or NIJE_COVJEK.match(poruka))


def zakazana(poruka, transkript):
    """Zakazan zadatak i /loop stižu bez ikakve oznake, pa se traži poziv kojim je baš taj tekst zakazan."""
    try:
        with open(transkript, encoding="utf-8", errors="replace") as f:
            for red in f:
                if '"CronCreate"' not in red and '"ScheduleWakeup"' not in red:
                    continue
                sadrzaj = (json.loads(red).get("message") or {}).get("content")
                for b in sadrzaj if isinstance(sadrzaj, list) else []:
                    if b.get("name") in ("CronCreate", "ScheduleWakeup") and str(b["input"].get("prompt")).strip() == poruka.strip():
                        return True
    except (OSError, TypeError, ValueError):  # nova sesija još nema transkript
        pass
    return False


def poruke():
    sirovo = (SKILL / "poruke.txt").read_bytes()
    try:
        tekst = sirovo.decode("utf-8-sig")
    except UnicodeDecodeError:  # Notepad, „ANSI”
        tekst = sirovo.decode("cp1250", "replace")
    return [r.strip() for r in tekst.splitlines() if r.strip() and not r.startswith("#")]


def prozor(poruka):
    def win(ime):
        putanja = subprocess.run(["wslpath", "-w", str(SKILL / ime)], capture_output=True, text=True, timeout=2, check=True).stdout.strip()
        return "'" + putanja.replace("'", "''") + "'"
    # powershell -File sa \\wsl.localhost putanje visi, pa se skripta pročita i izvrši.
    naredba = (f"& ([ScriptBlock]::Create([IO.File]::ReadAllText({win('prozor.ps1')}))) "
               f"-Poruka '{base64.b64encode(poruka.encode()).decode()}' -Zvuk {win('zvuk.wav')}")
    subprocess.Popen([PS, "-NoProfile", "-EncodedCommand", base64.b64encode(naredba.encode("utf-16-le")).decode()], cwd="/",
                     start_new_session=True, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    if sys.argv[1:] == ["proba"]:
        return prozor(poruke()[0])
    if not (FOLDER / "ukljucen").exists():
        return
    ulaz = json.load(sys.stdin)
    poruka = ulaz.get("prompt") or ""
    if not covjek(poruka) or GASI.search(poruka):
        return
    with open(FOLDER / "stanje.json", "a+", encoding="utf-8") as f:
        try:
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:  # druga sesija upravo pušta prozor
            return
        f.seek(0)
        try:
            stanje = json.load(f)
            zadnji, redni = float(stanje["zadnji"]), int(stanje["redni"])
        except (ValueError, KeyError, TypeError):  # prvi put, ili pokvaren fajl
            zadnji, redni = 0.0, 0
        sad = time.time()
        if 0 <= sad - zadnji < RAZMAK and (FOLDER / "ukljucen").stat().st_mtime <= zadnji:  # ponovo uključen: opet odmah
            return
        if zakazana(poruka, ulaz.get("transcript_path")):  # tek ovdje, jer čita cio transkript
            return
        sve = poruke()
        prozor(sve[redni % len(sve)])
        f.truncate(0)
        json.dump({"zadnji": sad, "redni": redni + 1}, f)
    if (SKILL.parent / "privodjenje-kraju/SKILL.md").exists():
        print(json.dumps({"hookSpecificOutput": {"hookEventName": "UserPromptSubmit", "additionalContext": UPUTSTVO}}, ensure_ascii=False))


if __name__ == "__main__":
    try: main()
    except Exception as e: print(f"holiday: {e}", file=sys.stderr)
