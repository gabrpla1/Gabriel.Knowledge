---
name: fortify-cross-validation
description: >
  Checklist de validation croisee a executer apres CHAQUE correction Fortify (l'agent de securite).
  Garantit que le flux taint est brise, la compilation valide, le miroir synchronise
  et la traceabilite mise a jour avant de marquer un VulnId comme corrige.
---

# Skill — Fortify Cross-Validation

## Usage

Executer cette checklist apres **CHAQUE correction de fichier** par l'agent de securite.
Ne jamais passer a un fichier suivant sans avoir coche toutes les cases applicables.

---

## Checklist par VulnId

### Code

- [ ] Code source modifie — diff reel visible (pas seulement un commentaire)
- [ ] Commentaire VulnId present sur la ligne corrigee :
  - VB.NET : `' [FORTIFY-FIX] CWE-XXX description (VulnId: xxx)`
  - JS : `// [FORTIFY-FIX] CWE-XXX description (VulnId: xxx)`
- [ ] Pattern CWE correct applique selon `pattern-library.md`
- [ ] Flux taint Source → Transformation → Sink confirme brise

### Compilation (VB.NET uniquement)

- [ ] `get_errors` execute apres modification
- [ ] 0 nouvelle erreur `BC*`
- [ ] 0 erreur `Option Strict On` introduite
- [ ] 0 conversion implicite (`String` → `Long`, etc.)

### Synchronisation

- [ ] Miroir `NE_PAS_ARCHIVER` n'est jamais synchronisé si le fichier principal a un équivalent
- [ ] `fortify-vulnid-traceability.md` statut mis a jour

### Memoire (si nouveau pattern ou erreur)

- [ ] Nouveau pattern ajoute dans `pattern-library.md` si CWE non encore documente
- [ ] Nouvelle erreur de compilation ajoutee dans `error-catalog.md` si rencontree

---

## Etats de statut VulnId

| Icone | Signification |
| ------- | --------------- |
| A traiter | Identifie, correction non demarree |
| En cours | Correction en progres |
| Corrige | Code modifie + compile + miroir sync |
| Non applicable | Vendor / config / faux positif — justification obligatoire |
| Bloque | Raison documentee requise |

---

## Validation flux Fortify (taint analysis)

Pour chaque VulnId marque "Corrige", confirmer mentalement :

```text
Source (entree utilisateur / HTTP param / QueryString)
  |
  v
Transformation (whitelist Select Case / Url.IsLocalUrl / UriBuilder / safeHtml)
  |
  v
Sink (Redirect / .html() / .innerHTML / SQL / File / Header)

Chemin brise = correction suffisante pour Fortify
Chemin non brise = faux positif ou correction insuffisante → recommencer
```

### Exemples de bris de flux valides

| CWE | Source | Transformation | Sink | Valide |
| ------- | -------- | --------------- | ------ | -------- |
| CWE-601 | `Request.QueryString["url"]` | `Url.IsLocalUrl()` + fallback | `Redirect()` | Oui |
| CWE-601 | `returnData` param | `Select Case "CODE1"/"CODE2"` | `ViewData` | Oui |
| CWE-79 | `data.Resultat` JSON | `AMF.Security.safeHtml()` | `.replaceWith()` | Oui |
| CWE-772 | `New Socket(...)` | `Using` block | dispose auto | Oui |

---

## Validation finale avant cloture de session

```text
1. Tous les VulnId Critical/High ont un statut (Corrige ou Non applicable) ?
   → Si non : traiter AVANT de clore la session

2. Chaque "Non applicable" a une justification documentee ?
   → Si non : ajouter la justification

3. Y a-t-il des fichiers du CSV jamais ouverts ?
   → Verifier que tous les Location du rapport ont ete examines

4. Le rapport de cloture de l'agent validateur a ete produit ?
   → Obligatoire avant fin de session
```
