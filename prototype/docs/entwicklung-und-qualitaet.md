# Entwicklung und Qualität

## Lokal prüfen

Die Anwendung kann aus dem Projektverzeichnis mit `python3 -m http.server 8000 --bind 127.0.0.1` gestartet werden. Ein Browser mit ES-Modulen, localStorage und Service-Worker-Unterstützung ist erforderlich. Für CI und lokale automatisierte Tests Node.js 24 und npm verwenden.

```sh
npm ci
npm run format:check
npm run lint
npm run typecheck
npm run check
npm run build
npm test
npx playwright install chromium
LEARNING_BROWSER_BUILD=1 npm run test:browser
npm audit --audit-level=moderate
```

Der statische Build unter `dist/` enthält die auslieferbaren Dateien und prüft die Syntax der JavaScript-Module. Der TypeScript-Check prüft die JavaScript-Schnittstelle des Zahlenmodells über JSDoc im Strict-Modus. ESLint erfasst die Quell- und Testdateien und prüft ausgewählte MVC-Importgrenzen. Die Formatierungsprüfung erfasst Build- und CI-Dateien. Die Quellenbegrenzung und die Abhängigkeitslizenzen werden im Projektcheck geprüft. Fachliche Konfigurationen werden vom Workshop-Modell validiert und durch Tests ausgeführt. Bei Änderungen an statischen Laufzeitdateien die Assetliste und Cache-Version in `sw.js` aktualisieren und Offline-Neuaufrufe mit dem neuen Build prüfen.

## CI, Sicherheitsmeldungen und Lizenzen

Bei Branch-Push, Pull Request und manuellem Start prüft GitHub Actions den Build sowie Modell-, Integrations-, Browser- und automatisierte Accessibility-Tests. Der Lieferkettenjob prüft zusätzlich montags npm-Advisories ab Schweregrad „moderate“, die Git-Historie mit Gitleaks und erzeugt eine CycloneDX-SBOM als Workflow-Artefakt. GitHub Actions sind auf Commits und das Gitleaks-Archiv auf eine Prüfsumme festgelegt. Die Browser-Testpakete werden nicht ausgeliefert. Die Lizenzliste im Projektcheck bezieht sich auf Entwicklungsabhängigkeiten und erlaubt keine Verwendung des Projektcodes.

Bei einer Sicherheitsmeldung werden Komponente und Version, Advisory, Schweregrad, Anwendbarkeit, Update und mögliche Mitigation in einem privaten Issue festgehalten. Ausnahmen benötigen eine Begründung und ein Ablaufdatum. Aktualisierungen durchlaufen die fachlichen und technischen Prüfungen vor einer Freigabe. Die npm-Prüfung deckt von der Registry gemeldete Paketprobleme ab. Browser und GitHub-Runner werden separat aktualisiert.

## Accessibility-Prüfung

Manuell zusätzlich Tab-Reihenfolge, sichtbaren Fokus, Rückkehr aus Darstellungen, Wiederherstellen eines Profils, Bedienung ohne Zeigepräzision, Textvergrößerung, reduzierte Bewegung, Hochkontrast und Statusansagen prüfen. Prüfergebnisse nach Browser und Hilfsmittel festhalten. Die automatisierten Checks prüfen ausgewählte Regeln und Interaktionen. Ausstehende Prüfungen und normative Bezugspunkte stehen bei den [Fachquellen und Rechtsfragen](fachquellen-und-rechtspruefung.md).
