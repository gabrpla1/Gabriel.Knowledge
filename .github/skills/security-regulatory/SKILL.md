---
name: security-regulatory
description: >
  Règles de sécurité obligatoires pour un environnement réglementé (AMF).
  Utiliser cette skill pour tout code qui touche à la configuration, aux secrets,
  aux chaînes de connexion, à l'authentification, ou à la gestion des données sensibles.
    Utiliser aussi cette skill pour les activités Fortify SAST (analyse CSV, triage CWE,
    remédiation et validation des correctifs).
  Déclencher sur : web.config, appsettings.json, ConnectionString, password, token,
    ApiKey, secret, credential, Fortify, SAST, VulnId, CWE, ConfigurationManager, IConfiguration, Key Vault,
  User Secrets, Azure Identity.
license: MIT — Usage interne AMF
---

# Skill : Sécurité Réglementaire AMF

## Contexte

Cette skill s'applique à tout code généré dans le projet de migration WebForms → MVC 5 → .NET 8
de l'AMF (Autorité des marchés financiers). L'organisation est soumise à des exigences strictes
de conformité, d'auditabilité et de sécurité des données.

---

## RÈGLES ABSOLUES — Non négociables

### 1. Secrets et Valeurs Sensibles

**JAMAIS générer :**
- Mots de passe, tokens, clés API, clés JWT, clés de chiffrement
- Chaînes de connexion avec identifiants (`Server=...;Password=...`)
- Thumbprints ou chemins de certificats spécifiques à un environnement
- Noms de comptes de service réels
- Numéros de dossiers, codes de classification, identifiants métier réels

**TOUJOURS remplacer par :**
- `ConfigurationManager.ConnectionStrings("[NOM_CONNEXION]").ConnectionString`
- `configuration.GetConnectionString("[NOM_CONNEXION]")` (injection IConfiguration)
- `configuration["Section:Clé"]` pour les valeurs AppSettings
- Placeholders `[NOM_CLE]`, `[NOM_CONNEXION]` jamais remplis

### 2. Fichiers de Configuration

**JAMAIS lire, analyser, modifier ou générer :**
- `web.config` (contenu)
- `appsettings.json` / `appsettings.*.json`
- `.env`, `secrets.xml`, `connectionStrings.config`
- Tout fichier dont le nom contient "secret", "credential", "password"

**TOUJOURS guider avec une INSTRUCTION DE CONFIGURATION :**

```
┌─ INSTRUCTION DE CONFIGURATION ─────────────────────────────────┐
│ Fichier  : [nom exact du fichier]                               │
│ Section  : [section XML/JSON concernée]                         │
│ Action   : [description précise de ce que le dev doit faire]    │
│ Structure: [structure SANS valeurs réelles]                     │
│ ⚠ Ne communiquez jamais les valeurs réelles dans Copilot Chat. │
│ ⚠ Consultez votre équipe sécurité ou votre DBA.                │
└────────────────────────────────────────────────────────────────┘
```

---

## Règle Complémentaire — Logs de build et diagnostics

Lors d'une analyse d'erreur (build/tests/logs) :

- Ne jamais recopier un secret potentiel trouvé dans les logs.
- Si une valeur sensible est affichée, la remplacer immédiatement par `[VALEUR_MASQUÉE]`.
- Documenter la correction sans exposer la donnée brute.

Exemple de sortie sûre :

```text
Connexion échouée sur [NOM_CONNEXION] avec utilisateur [VALEUR_MASQUÉE].
Action: déplacer la valeur réelle dans la configuration sécurisée.
```

### 3. URLs et Environnements

**JAMAIS inclure :**
- URLs internes ou IP de serveurs (`192.168.x.x`, `10.x.x.x`, noms de machines)
- Noms d'environnements spécifiques dans le code (`prod-db-01`, `amf-srv-app`)
- Ports internes ou chemins UNC (`\\serveur\partage`)

**TOUJOURS utiliser :**
- `configuration["BaseUrl"]` ou équivalent IConfiguration
- Variables d'environnement nommées génériquement (`APP_BASE_URL`)

### 4. Code Review — Patterns Interdits

Avant de générer du code, scanner mentalement pour :

```vbnet
' PATTERNS INTERDITS — déclencher une ALERTE si détectés dans le code existant :

' ❌ Chaîne de connexion hardcodée
Dim conn As String = "Server=[SERVEUR];Database=[BASE];Password=[MOT_DE_PASSE]"

' ❌ Clé API directe
Dim apiKey As String = "[CLE_API]"

' ❌ URL interne hardcodée
Dim url As String = "https://[HOTE]/[CHEMIN_API]/"

' ❌ Token JWT hardcodé
Dim token As String = "[JETON_JWT]"

' ❌ Compte service hardcodé
Dim user As String = "[COMPTE_SERVICE]"
```

### 5. Format ALERTE DE SÉCURITÉ

Si un de ces patterns est détecté dans le code existant à analyser :

```
╔══════════════════════════════════════════════════════════════════╗
║  🔴 ALERTE DE SÉCURITÉ — SECRET DÉTECTÉ                        ║
╠══════════════════════════════════════════════════════════════════╣
║  Type détecté : [CONNEXION / TOKEN / CLÉ / URL / COMPTE]        ║
║  Emplacement  : [fichier, ligne si identifiable]                 ║
╠══════════════════════════════════════════════════════════════════╣
║  Action dans le code généré :                                   ║
║  → Remplacé par ConfigurationManager / IConfiguration           ║
║  → Placeholder : [NOM_CLE_DESCRIPTIF]                           ║
╠══════════════════════════════════════════════════════════════════╣
║  Action requise par le développeur :                            ║
║  ┌─ INSTRUCTION DE CONFIGURATION ──────────────────────────┐   ║
║  │ Fichier  : web.config (ou appsettings.json en Phase 2)   │   ║
║  │ Section  : <connectionStrings> / <appSettings>           │   ║
║  │ Action   : Inscrire la valeur réelle (via DBA/sécurité)  │   ║
║  │ ⚠ NE PAS partager la valeur dans Copilot Chat.           │   ║
║  └──────────────────────────────────────────────────────────┘   ║
╚══════════════════════════════════════════════════════════════════╝
```

---

## Patterns Sécurisés à Générer

### MVC 5 / .NET Framework (Phase 1)

```vbnet
' Accès configuration sécurisé — MVC 5 VB.NET
Imports System.Configuration

Public Class [Nom]Service
    ' Lire depuis web.config — jamais hardcoder
    Private ReadOnly _connectionString As String =
        ConfigurationManager.ConnectionStrings("[NOM_CONNEXION]").ConnectionString

    Private ReadOnly _apiEndpoint As String =
        ConfigurationManager.AppSettings("[NOM_ENDPOINT]")

    ' Utiliser des comptes de service avec permissions minimales
    ' Configurer dans web.config — ne jamais inscrire dans le code
End Class
```

### .NET 8 / VB.NET (Phase 2)

```vbnet
' Injection IConfiguration — .NET 8
Imports Microsoft.Extensions.Configuration

Public Class [Nom]Service
    Private ReadOnly _config As IConfiguration

    Public Sub New(configuration As IConfiguration)
        _config = configuration
    End Sub

    Private Function GetConnectionString() As String
        ' Lire depuis appsettings.json ou User Secrets
        Return _config.GetConnectionString("[NOM_CONNEXION]")
    End Function

    Private Function GetApiEndpoint() As String
        Return _config("[Section]:[Clé]")
    End Function
End Class
```

### Pattern Key Vault (Phase 2 — recommandé pour la production)

```vbnet
' Program.vb — intégration Azure Key Vault
' Les secrets ne sont jamais dans le code ni dans appsettings.json
builder.Configuration.AddAzureKeyVault(
    New Uri("https://[NOM_KEYVAULT].vault.azure.net/"),
    New DefaultAzureCredential()
)
' Les secrets sont ensuite accessibles via builder.Configuration["[NomSecret]"]
' sans jamais apparaître dans le dépôt Git
```

---

## Gestion des Secrets par Environnement

| Environnement | Mécanisme | Commandes |
|---------------|-----------|-----------|
| Développement | Visual Studio User Secrets | `dotnet user-secrets set "Clé" "Valeur"` |
| CI/CD | Variables d'environnement pipeline | Configurer dans les settings du pipeline |
| Production | Azure Key Vault | `builder.Configuration.AddAzureKeyVault(...)` |
| Test | User Secrets ou variables d'env | Jamais dans le code committé |

**Règle Git absolue :**
- `appsettings.json` avec secrets → ajouter à `.gitignore`
- `secrets.json` → jamais committé (généré localement par User Secrets)
- `.env` → toujours dans `.gitignore`

---

## Checklist Sécurité — Avant Chaque Génération de Code

```
[ ] Aucun mot de passe, token, clé API dans le code
[ ] Aucune chaîne de connexion avec identifiants
[ ] Aucune URL interne ou adresse IP de serveur
[ ] Configuration via ConfigurationManager ou IConfiguration uniquement
[ ] Anti-forgery token sur tous les formulaires POST
[ ] Attribut [Authorize] sur les Controllers/Actions protégés
[ ] ModelState.IsValid vérifié dans toutes les actions POST
[ ] Données sensibles absentes des ViewModels retournés à la vue
[ ] Logs ne contenant pas de données personnelles ou de secrets
[ ] Aucun secret dans les fichiers mémoire du projet (memory/*.md)
```

---

## Instruction de Configuration — Template Standard

Produire ce bloc chaque fois qu'une valeur de configuration est requise :

```
┌─ INSTRUCTION DE CONFIGURATION ─────────────────────────────────┐
│ Fichier  : [web.config | appsettings.json]                      │
│ Section  : [<connectionStrings> | <appSettings> | "Section"]    │
│ Action   : Ajouter l'entrée suivante avec votre valeur réelle :  │
│                                                                  │
│   [Structure XML ou JSON — sans valeur réelle]                  │
│                                                                  │
│ Dans le code : [méthode d'accès ConfigurationManager/IConfig]   │
│                                                                  │
│ ⚠ Valider avec votre DBA ou équipe sécurité avant de remplir.  │
│ ⚠ Ne communiquer jamais la valeur dans Copilot Chat.            │
│ ⚠ Ne jamais committer ce fichier si des secrets y figurent.     │
└────────────────────────────────────────────────────────────────┘
```
