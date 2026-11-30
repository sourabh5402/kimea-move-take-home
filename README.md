# kimia_dashboard

Flutter build of the Kimia Move RTM clinician dashboard (Home UI, per `../DESIGN.md`).

Flutter SDK: `~/development/flutter` (3.50.1 stable).

```
~/development/flutter/bin/flutter run -d chrome   # live dev
~/development/flutter/bin/flutter build web       # build to build/web
~/development/flutter/bin/flutter test
```

- `lib/theme/tokens.dart`: colours and fonts from DESIGN.md
- `lib/widgets/icon.dart`: Iconoir icons from `assets/icons/`
- `lib/main.dart`: navy shell (top bar, sidebar, white sheet); sections to come

## Handoff

Handoff documents and live links: [docs/](docs/README.md)
