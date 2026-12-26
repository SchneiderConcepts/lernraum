# Development instructions

This subdirectory holds the static Lernraum prototype. Keep any production implementation separate. Use its Git tracking remote for repository updates and verify visibility before publishing. See ../LICENSE.md for the code and content licenses and additional permission.

- Run `npm ci` with Node.js 24 or newer. The browser application itself must have no npm runtime dependencies or external service calls by default.
- Keep domain rules in `src/model`, orchestration in `src/controller`, rendering in `src/view`, cross-cutting application behavior in `src/services` and platform adapters in `src/infrastructure`. A view may read projections without owning domain decisions.
- Author technical identifiers, comments, errors and test descriptions in English. Put new user-facing workshop copy in locale resources, with Austrian German as the default. Keep the product name configurable and open competency data to reviewed curriculum revisions.
- Keep self-authored source files under or equal to 1,000 lines. `package-lock.json` is generated dependency metadata. Keep generated build and test outputs out of version control.
- Preserve historical profile data on upgrades. Restrict local data to the active profile, including when restoring saved sessions. Guard against accidental transfer or collection of children's data. Use fictional profiles for development.
- Ensure the main learning actions work with native controls and keyboard input. Validate numbers and assessment deterministically. Keep exploratory play, voluntary pauses, accessibility preferences and curriculum recommendations independent of scored performance.
- Update the affected documentation and exercise the normal route in the browser after changing interactions. Run the checks in the [quality guide](docs/entwicklung-und-qualitaet.md).
