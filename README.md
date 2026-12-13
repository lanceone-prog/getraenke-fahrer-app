# getraenke_zustellung

A new Flutter project.

Die Leergut-Erfassung verwendet einen lokalen Standard-Pfandkatalog aus der
Leergut-App. Änderungen an deren Stammdaten werden nicht automatisch übernommen.
Die Pfandverwaltung ist im Login und im Dashboard erreichbar. Beim ersten
Aufruf muss der Administrator auf dem Gerät ein Passwort einrichten; dieser
erste Zugriff muss entsprechend geschützt sein. Die Daten und das Passwort
gelten nur für dieses Gerät und werden nicht mit Softdrink2000 synchronisiert.
Bereits im Auftrag erfasste Pfandwerte bleiben bei späteren Änderungen erhalten.
Bei Lieferscheinen zeigt die App Liefer- und Rückpfand an; daraus wird kein
sofort zu zahlender Rechnungsbetrag berechnet.

Auf jedem Fahrergerät muss ein Administrator unter „Fahrerprofil“ die
Mitarbeiternummer, den Namen, die Telefonnummer und eine vierstellige PIN
einrichten. Auch eine gespeicherte Tour wird erst nach der Anmeldung wieder
angezeigt. Nach fünf fehlgeschlagenen Versuchen ist der Zugang für fünf Minuten
gesperrt. Das Fahrerprofil gilt nur für dieses Gerät; die PIN ist kein Ersatz
für die Gerätesperre und schützt JSON-Dateien oder die Gerätedatenbank nicht vor
direktem Zugriff. Die PIN kann durch einen Administrator neu gesetzt werden.

Der Offline-Import erwartet eine Tour, deren Mitarbeiternummer dem Fahrerprofil
entspricht. Die App akzeptiert `softdrink2000_v2` nur für unterstützte,
geprüfte Rechnungen; alte Softdrink-Dateien, Lieferscheine, Sammelrechnungen
und nicht eindeutig berechenbare Steuerfälle werden abgelehnt. Der V2-Export
enthält den Pfandkatalog als Snapshot, Netto- und Steuerangaben sowie bereits
gebuchtes Leergut. Neue Rückgaben werden getrennt erfasst; vorhandene Rückgaben
werden nicht erneut abgezogen.

Die App berechnet bei Mengenänderungen und neuen Rückgaben einen Kontrollbetrag.
Dieser ist **keine Zahlungsaufforderung und keine geprüfte Rechnungskorrektur**.
Der Ausdruck ist nur eine Lieferbestätigung. Vor einer Abrechnung müssen die
Änderungen und die steuerlich korrekte Belegkorrektur in Softdrink2000 geprüft
und dort separat bearbeitet werden. Die Berechnung wurde nur für begrenzte
Steuerfälle und anhand von sieben Originalbelegen geprüft; sie ist nicht für
alle Steuerfälle freigegeben.

Der Tagesabschluss teilt eine JSON-Rückmeldung und einen Text-Kontrollbericht,
keine Verbuchung. Die Tour bleibt gespeichert, wenn das Teilen abgebrochen wird
oder der Fahrer den Empfang nicht ausdrücklich als geprüft bestätigt.
Das Teilen selbst beweist keinen Empfang. Der Bericht kann in der aktuellen
PRG mit `DO fahrer_ausgabe_import.prg WITH "VORSCHAU"` ausgewählt und
schreibgeschützt angezeigt werden. Die Vorschau liest den Bericht, validiert
ihn aber nicht gegen die FoxPro-Tabellen. Diese werden nicht verändert.

Im PRG-Quelltext wurde der tabellenändernde Rückimport entfernt. Ein altes FXP
oder eine bestehende EXE kann weiterhin den alten schreibenden Rückimport
enthalten und darf hierfür nicht verwendet werden. Die geänderte PRG wirkt
nicht automatisch in einer bestehenden EXE; die eingesetzte Fassung muss vor
der Bereitstellung geprüft und neu kompiliert werden. Bereits erzeugte Tourdateien
ändern sich nicht automatisch. Während des Exports müssen andere Schreiber ruhen
oder ein konsistenter Snapshot verwendet werden.
Für eine neue V2-Datei kann nach Prüfung und Bereitstellung der PRG ein eigener,
noch nicht verwendeter Transferordner angegeben werden, z. B.:
`DO fahrer_ausgabe_import.prg WITH "EXPORT", 4000, {^2026-10-09}, "C:\softdrink2000\app_transfer\v2_neu"`.
Der Export benötigt unter anderem den geöffneten Alias `pfand`. Eine bereits
vorhandene Datei für denselben Fahrer und Tag im Zielordner kann überschrieben
werden. Die alte Tourdatei ist kein V2-Export und wird nicht automatisch
aktualisiert.

Der lokale Standard-Pfandkatalog stammt aus der Leergut-App; seine Nummern
entsprechen nicht notwendigerweise den Softdrink2000-Pfandnummern. Vor einer
Rückmeldung müssen die Stammdaten und die steuerliche Bedeutung der Preise
zuverlässig abgeglichen werden.

Nach Prüfung und Bereitstellung der aktuellen PRG-Fassung kann der
Softdrink2000-Pfandstamm aus dem geöffneten FoxPro-System getrennt exportiert
werden: `DO fahrer_ausgabe_import.prg WITH "PFAND_EXPORT"`. Ein altes FXP kann
statt der geänderten PRG ausgeführt werden; die tatsächlich verwendete
kompilierte Fassung muss daher vorher aktualisiert werden. Der Alias `pfand`
muss geöffnet sein. Die Datei
`app_transfer\pfand_softdrink2000.json` wird im Adminbereich über die
Import-Schaltfläche ausgewählt. Erst nach Bestätigung ersetzt sie den gesamten
lokalen Katalog einschließlich manueller Änderungen. Bereits erfasste Rückgaben
behalten ihre gespeicherten Werte. Der Export liest `PFAND.ARTNR`, `BEZEICH`
und `PREIS`; er ändert keine FoxPro-Tabellen.

Bei mehr als zehn offenen Stopps versucht die App nach einer Warnung die
Übergabe aller Adressen über den älteren Google-Maps-Link. Google Maps kann
Stopps begrenzen oder auslassen; die Route muss dort kontrolliert werden. Links
über 2048 Zeichen werden nicht geöffnet. Der WhatsApp-Button öffnet die
installierte App ohne vorgewählten Chat; die Zentrale muss dort ausgewählt werden.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
