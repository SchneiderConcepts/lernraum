# Lernraum development

- This repository serves the installable Android, iOS, Windows, macOS, and Linux app. Keep the browser prototype isolated in prototype/.
- Enforce MVC boundaries. Models own deterministic learning rules. Controllers coordinate application actions. Views own presentation. Services and infrastructure own storage, cryptography, and operating system APIs.
- Keep source identifiers and comments in English. Put user copy in the locale or workshop resources. Austrian German is the initial locale. Limit authored source files to 1,000 lines. Flutter platform scaffolding and the imported JSON dataset are generated inputs.
- Keep runtime capabilities local. Expose only the observation writer to child lessons. Keep guardian keys, report reads, and maintenance in the guardian session. Use fictional test data.
- Run the pinned Flutter toolchain, format checks, analysis, tests and a relevant platform build before publishing changes. Use the public SchneiderConcepts/lernraum repository and keep private test data out of Git. Distribution of app releases and production signing require separate release decisions.
