#!/usr/bin/env python3
# Builds translate/it.po from translate/template.pot with the Italian strings below.
# Usage: python3 translate/make_it.py   (from the project root; see translate/build.sh)
import re
import sys
from pathlib import Path

here = Path(__file__).resolve().parent

IT = {
    "General": "Generale",
    "Quick Actions": "Azioni rapide",
    "Folders": "Cartelle",
    ("Title of the list of folders", "Folders"): "Cartelle",
    "Custom command": "Comando personalizzato",
    "Settings": "Impostazioni",
    "Screenshot": "Screenshot",
    "Do Not Disturb": "Non disturbare",
    "Switch Theme": "Cambia tema",
    "Clipboard": "Appunti",
    "Lock": "Blocca",
    "Sleep": "Sospendi",
    "Log Out": "Esci",
    "Restart": "Riavvia",
    "Shut Down": "Spegni",
    "Favorites": "Preferiti",
    "Collapse Column": "Comprimi colonna",
    "Expand Column": "Espandi colonna",
    "Most used": "Più usate",
    ("How the most used apps are sorted, and how many they are", "frecency · %1"): "frecency · %1",
    "All apps · A–Z": "Tutte le app · A–Z",
    "often used": "usata spesso",
    ("%1 is the path of a file", "%1 · recently opened"): "%1 · aperto di recente",
    "Session action": "Azione di sessione",
    ("Title of a group of search results and how many they are", "%1 · %2"): "%1 · %2",
    "Applications": "Applicazioni",
    "Files and folders": "File e cartelle",
    "Settings and actions": "Impostazioni e azioni",
    "Search results": "Risultati della ricerca",
    ("@info:status", "No matches"): "Nessun risultato",
    "Remove from Favorites": "Rimuovi dai preferiti",
    "Add to Favorites": "Aggiungi ai preferiti",
    "On All Activities": "In tutte le attività",
    "On the Current Activity": "Nell'attività attuale",
    "Show in Favorites": "Mostra nei preferiti",
    "Move Left": "Sposta a sinistra",
    "Move Right": "Sposta a destra",
    "Appearance": "Aspetto",
    "Background opacity:": "Opacità dello sfondo:",
    "Background opacity": "Opacità dello sfondo",
    ("Opacity in percent", "%1%"): "%1%",
    "Blur what is behind the menu": "Sfoca ciò che sta dietro al menu",
    "The blur needs the launcher's plugin, which comes with its package but not with kpackagetool6. Without it, text may be harder to read on a busy wallpaper.": "La sfocatura richiede il plugin del lanciatore, che arriva con il suo pacchetto ma non con kpackagetool6. Senza, su uno sfondo movimentato il testo può leggersi peggio.",
    "Icons on hover:": "Icone al passaggio del mouse:",
    ("No animation", "Still"): "Ferme",
    "Shake": "Scuoti",
    "Bounce": "Rimbalzo",
    "Pop": "Ingrandisci",
    "Spin": "Ruota",
    "Animate the icons when the menu opens": "Anima le icone all'apertura del menu",
    "Search": "Ricerca",
    "Commands:": "Comandi:",
    "Run commands from the search field": "Esegui comandi dal campo di ricerca",
    "Type t: and a command to run it in a terminal, or : to run it without one.": "Scrivi t: e un comando per eseguirlo in un terminale, oppure : per eseguirlo senza.",
    "Terminal:": "Terminale:",
    "Plasma's default terminal": "Il terminale predefinito di Plasma",
    "It has to run what follows -e, as Konsole does.": "Deve eseguire ciò che segue -e, come fa Konsole.",
    "Shell:": "Shell:",
    "Your login shell": "La tua shell di login",
    "Command in a terminal": "Comando nel terminale",
    "Command": "Comando",
    "Type a command": "Scrivi un comando",
    "Runs in a terminal, which stays open until you press Enter": "Si esegue in un terminale, che resta aperto finché non premi Invio",
    "Runs without a terminal": "Si esegue senza terminale",
    ("Shown in the terminal after a command has finished", "[Press Enter to close]"): "[Premi Invio per chiudere]",
    ("Keyboard hint", "↵ run"): "↵ esegui",
    "Pin to Task Manager": "Appunta al gestore applicazioni",
    "Unpin from Task Manager": "Rimuovi dal gestore applicazioni",
    "Move Up": "Sposta in alto",
    "Move Down": "Sposta in basso",
    "Show in \"Most Used\"": "Mostra in «Più usate»",
    "Hide from \"Most Used\"": "Nascondi da «Più usate»",
    "About This System": "Informazioni sul sistema",
    "Search apps, files, settings…": "Cerca app, file, impostazioni…",
    "Clear Search": "Cancella ricerca",
    "Show as List": "Mostra come elenco",
    "Show as Grid": "Mostra come griglia",
    ("Keyboard hint", "↵ open"): "↵ apri",
    ("Keyboard hint", "↑↓ move"): "↑↓ scorri",
    ("Keyboard hint", "Tab next group"): "Tab cambia gruppo",
    ("Keyboard hint", "Esc clear"): "Esc svuota",
    ("The home folder", "Home"): "Home",
    "Documents": "Documenti",
    "Downloads": "Download",
    "Pictures": "Immagini",
    "Edit Applications…": "Modifica applicazioni…",
    "Choose icon": "Scegli l'icona",
    "Move up": "Sposta su",
    "Move down": "Sposta giù",
    "Remove": "Rimuovi",
    "Panel icon:": "Icona nel pannello:",
    "Position and size": "Posizione e dimensioni",
    "Open the menu:": "Apri il menu:",
    "Aligned with the launcher icon": "Allineato all'icona del lanciatore",
    "At the bottom center of the screen": "In basso al centro dello schermo",
    "Favorites and session bar:": "Barra di preferiti e sessione:",
    "On the left": "A sinistra",
    "At the bottom": "In basso",
    "Size:": "Dimensioni:",
    "Width": "Larghezza",
    "Height": "Altezza",
    "Logo": "Logo",
    "Logo:": "Logo:",
    "Logo size:": "Dimensione del logo:",
    "52 × 44, as wide as the bar": "52 × 44, largo quanto la barra",
    "48 × 48, square": "48 × 48, quadrato",
    "Command on click:": "Comando al clic:",
    "Nothing": "Nessuno",
    "Contents": "Contenuti",
    "Most used apps:": "App più usate:",
    ("No most used apps", "None"): "Nessuna",
    "Show again the hidden app": ["Mostra di nuovo l'app nascosta", "Mostra di nuovo le %1 app nascoste"],
    "Show apps as:": "Mostra le app come:",
    "List": "Elenco",
    "Grid": "Griglia",
    "Folders and actions column:": "Colonna di cartelle e azioni:",
    "Shown": "Mostrata",
    "Collapsed": "Compressa",
    "Hidden": "Nascosta",
    "Session controls:": "Controlli di sessione:",
    "Search:": "Ricerca:",
    "Choose What to Search…": "Scegli cosa cercare…",
    "These are the entries at the bottom of the second column. Leave the text empty to use the standard one. Commands run with sh, so pipes and && work.": "Sono le voci in fondo alla seconda colonna. Lascia vuoto il testo per usare quello standard. I comandi sono eseguiti con sh, quindi pipe e && funzionano.",
    "There are %1 quick actions and %2 session controls: with the same number of both, every action lines up with a control.": "Ci sono %1 azioni rapide e %2 controlli di sessione: se sono in numero uguale, ogni azione è in linea con un controllo.",
    "Text": "Testo",
    "Action": "Azione",
    "Command, for example: konsole -e btop": "Comando, per esempio: konsole -e btop",
    "Command": "Comando",
    "Try": "Prova",
    "Runs the command now": "Esegue subito il comando",
    "Add Action": "Aggiungi azione",
    "Restore Defaults": "Ripristina predefinite",
    "Line up with the session controls, when the bar is on the left": "Allinea ai controlli di sessione, quando la barra è a sinistra",
    "Light color scheme:": "Schema di colori chiaro:",
    "Dark color scheme:": "Schema di colori scuro:",
    "\"Switch Theme\" goes from one to the other, and remembers the scheme in use when it leaves it. To do something else, like running Matugen, use a custom command.": "«Cambia tema» passa da uno all'altro e, quando ne lascia uno, ricorda lo schema in uso. Per fare altro, per esempio avviare Matugen, usa un comando personalizzato.",
    "Name": "Nome",
    "Add Folder…": "Aggiungi cartella…",
    "Also show the places I added to Dolphin": "Mostra anche le risorse che ho aggiunto a Dolphin",
}


def esc(text):
    return text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def unesc(text):
    return re.sub(r'\\(.)', lambda m: "\n" if m.group(1) == "n" else m.group(1), text)


pot = (here / "template.pot").read_text(encoding="utf-8")
blocks = pot.split("\n\n")
out = ['''msgid ""
msgstr ""
"Project-Id-Version: org.moissanite.blackbird.launcher\\n"
"Language: it\\n"
"MIME-Version: 1.0\\n"
"Content-Type: text/plain; charset=UTF-8\\n"
"Content-Transfer-Encoding: 8bit\\n"
"Plural-Forms: nplurals=2; plural=(n != 1);\\n"''']
missing = []
for block in blocks[1:]:
    if not block.strip():
        continue
    ctx = re.search(r'^msgctxt "(.*)"$', block, re.M)
    # A text with line breaks is split: msgid "" and then one quoted line each
    parts = re.search(r'^msgid ((?:"(?:.*)"\n?)+)', block, re.M).group(1)
    msgid = unesc("".join(re.findall(r'^"(.*)"$', parts, re.M)))
    plural = re.search(r'^msgid_plural "(.*)"$', block, re.M)
    key = (unesc(ctx.group(1)), msgid) if ctx else msgid
    tr = IT.get(key)
    if tr is None:
        missing.append(key)
        continue
    lines = []
    if ctx:
        lines.append(f'msgctxt "{ctx.group(1)}"')
    lines.append(f'msgid "{esc(msgid)}"')
    if plural:
        lines.append(f'msgid_plural "{plural.group(1)}"')
        forms = tr if isinstance(tr, list) else [tr, tr]
        lines += [f'msgstr[{i}] "{esc(f)}"' for i, f in enumerate(forms)]
    else:
        lines.append(f'msgstr "{esc(tr)}"')
    out.append("\n".join(lines))

(here / "it.po").write_text("\n\n".join(out) + "\n", encoding="utf-8")
if missing:
    print("Untranslated:", *missing, sep="\n  ", file=sys.stderr)
