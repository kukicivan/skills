# Holiday mode za Claude Code

Radiš, a praznik je. Kad pošalješ poruku Claude-u, iskoči prozor sa srcem, zasvira kratka vesela melodija i podsjeti te da se odmoriš. Ništa ne prekida: ne uzima fokus, a poslije 15 sekundi nestane sam. Dolazi najviše jednom u 45 minuta, i samo dok pišeš.

Treba ti Claude Code u WSL-u na Windowsu i `python3`. Ništa se ne instalira i ništa ne ide na internet.

## Kako se uključuje

1. Raspakuj zip i folder `holiday-mode`, onaj u kojem je ovaj README, kopiraj u `~/.claude/skills/` u WSL-u. Ako folder `skills` ne postoji, napravi ga.
2. Pogledaj prozor odmah: `python3 ~/.claude/skills/holiday-mode/holiday.py proba`
3. Reci Claude-u: „Uključi hook iz skilla holiday-mode, piše u README-u.” Ako želiš sam, ovo ide u `~/.claude/settings.json`. Kad već imaš `hooks` ili `UserPromptSubmit`, dodaj samo ono što fali:

   ```json
   {
     "hooks": {
       "UserPromptSubmit": [
         {"hooks": [{"type": "command", "command": "python3 ~/.claude/skills/holiday-mode/holiday.py", "timeout": 5}]}
       ]
     }
   }
   ```

4. Kad kreneš na odmor, napiši Claude-u „holiday mode”. Kad se vratiš, napiši „holiday off”.

## Po tvom ukusu

- Poruke su u `poruke.txt`, svaka u svom redu. Dopiši svoje i snimi kao UTF-8.
- Razmak od 45 minuta je `RAZMAK` u `holiday.py`, a trajanje prozora `$Sekundi` u `prozor.ps1`.
- Melodiju pravi `zvuk.py`. Promijeni note, pokreni ga i dobiješ svoju.

Lijepo se odmori!
