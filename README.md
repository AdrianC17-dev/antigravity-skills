# Antigravity Skills Backup & Sync

Repositorio privado para mantener sincronizadas todas tus skills globales de **Google Antigravity** (`~/.gemini/config/skills`) entre tu laptop del trabajo y la PC de tu casa.

## Skills incluidas (55)
- **Ponytail** (6 skills)
- **UI UX Pro Max** (7 skills)
- **Graphify** (1 skill)
- **Agent Skills — Addy Osmani** (26 skills)
- **Superpowers** (15 skills, con `superpowers-test-driven-development`)

## Uso en tu PC de casa (descargar e instalar)

```powershell
git clone https://github.com/AdrianC17-dev/antigravity-skills.git "$env:USERPROFILE\.gemini\antigravity-skills-repo"
cd "$env:USERPROFILE\.gemini\antigravity-skills-repo"
.\sync-skills.ps1 -Mode pull
```

## Subir nuevas skills que instales en el futuro

Cada vez que instales o actualices una skill en cualquier PC, ejecuta:

```powershell
cd "$env:USERPROFILE\.gemini\antigravity-skills-repo"
.\sync-skills.ps1 -Mode push
```
