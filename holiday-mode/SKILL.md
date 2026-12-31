---
name: holiday-mode
description: Praznični režim - dok je uključen, usred rada iskoči veseo prozor sa srcem koji te podsjeti da se odmaraš, a Claude javlja samo važno. Trigger - 'holiday mode', 'praznični režim', 'na odmoru sam', 'usporavamo', 'holiday off', 'vratio sam se'.
---

# Holiday mode

Podsjeća na odmor, ništa ne zabranjuje: sesija može da radi koliko hoćeš.

## Uključivanje i isključivanje

- „Holiday mode”: `mkdir -p ~/.claude/holiday && [ -f ~/.claude/holiday/ukljucen ] || date +%F > ~/.claude/holiday/ukljucen`, pa potvrdi jednom rečenicom.
- „Holiday off” ili „vratio sam se”: `rm -f ~/.claude/holiday/ukljucen`, pa u do pet redova reci šta je završeno i šta čeka.

## Prozor

- Iskoči kad korisnik pošalje poruku: prvi put odmah, pa najviše jednom u 45 minuta za sve sesije zajedno. Zatvori se sam poslije 15 sekundi.
- Pušta ga hook `holiday.py` iz ovog foldera. Ako ga nema u `~/.claude/settings.json`, uključi ga kako piše u `README.md`.
- „Pokaži prozor”: `python3 ~/.claude/skills/holiday-mode/holiday.py proba`. Poruke su u `poruke.txt`, jedna u redu.
- Uz prozor sesija dobije uputstvo da učita skill `privodjenje-kraju`, ako je instaliran.

## Dok traje

- Ne predlaži nove poslove i ne podsjećaj na ono što čeka.
- Javi samo: posao je završen, veza je pukla i vraćena, produkcija ne radi, ili nešto ima rok koji ističe.
- Slanje, objave, novac, commit, produkcija i brisanje čekaju korisnika.
