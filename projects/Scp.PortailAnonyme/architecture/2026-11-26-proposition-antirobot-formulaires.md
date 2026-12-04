# Proposition — Vérification anti-robot invisible des formulaires (Cloudflare Turnstile)

| | |
|---|---|
| **Projet** | Misa.PortailAnonyme (formulaires web) |
| **Sujet** | Remplacer le captcha visible par une vérification en arrière-plan, sans bloquer les clients qui utilisent le remplissage automatique |
| **Date** | 2026-11-26 |
| **Statut** | Proposition — décision d'architecture demandée |
| **Documents liés** | Analyse legacy du captcha (2026-08-25) et plan d'implémentation captcha (2026-08-25), hors mémoire : `D:\Documentation\Projet\PortailAnonyme\` |

---

## 1. Contexte

Le portail anonyme legacy (`Scp.PortailAnonyme.Web`) protège ses deux formulaires publics avec **Cloudflare Turnstile**, affiché sous forme de widget visible (case « Vérifiez que vous êtes humain »).

Le nouveau portail (`Misa.PortailAnonyme`, ASP.NET Core Razor Pages) doit offrir une protection équivalente. Le client **ne veut plus de captcha visible**.

L'équipe envisage une vérification en arrière-plan. Le risque identifié est le suivant :

> Le formulaire comporte peu de champs. Avec le **remplissage automatique** du navigateur, un client peut avoir terminé sa saisie avant que la vérification soit faite. Si le bouton **Transmettre** est désactivé en attendant, le client se retrouve devant un bouton grisé sans explication.

![À éviter — bouton désactivé](images/antirobot/00-a-eviter-bouton-desactive.svg)

## 2. Questions posées

1. Comment faire la vérification anti-robot sans captcha visible ?
2. Comment éviter de bloquer un client dont le formulaire est rempli avant la fin de la vérification ?
3. Quelles sont les pratiques du marché ?

## 3. État actuel

### 3.1 Legacy (`Scp.PortailAnonyme.Web`)

| Élément | Constat |
|---|---|
| Widget | `<div class="cf-turnstile" data-sitekey="…">` en rendu implicite, sans option d'apparence : **toujours visible**. HTML dupliqué dans `Identification.aspx` et `_SoumettreDemande.ascx`. |
| Validation serveur | `CaptchaValidatorAttribute` → `ValidationTurnstile.Validate` → `siteverify`. Vérifie seulement `success`, pas `hostname` ni `action`. Appels bloquants (`.Result`). |
| Échec | Refus de la soumission (*fail-closed*) avec le message générique `M002_CAPTCHA_NON_VALIDE` (`M000068`). |
| Secret | Résolu par un pont WCF vers `Commun.AzureKeyVault.Services` (détails dans l'analyse du 2026-08-25). |

### 3.2 Nouveau portail (`Misa.PortailAnonyme.Web`)

| Élément | Fichier | Constat |
|---|---|---|
| Formulaire | `Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml` | POST classique (`<form method="post">`) avec `<misa-button type="submit">`. Aucune vérification anti-robot. |
| Traitement | `Etape1/Index.cshtml.cs` → `OnPostAsync` | Vérifie `ModelState.IsValid`, puis envoie `EnvoyerDemandeInformationGeneraleCommand`. |
| Anti-falsification | Razor Pages | Jeton antiforgery **validé automatiquement** sur les POST. |
| Champs | `Partials/_Coordonnees.cshtml` | Attributs `autocomplete` présents (`given-name`, `email`, `tel`, `postal-code`…) : le remplissage automatique est **encouragé**, ce qui est une bonne pratique. |
| Script de la page | `Assets/ts/forms/demande-information-generale.ts` | Compteur de caractères seulement. |
| Limitation de débit | `Program.cs` | Absente. |
| CSP | `Program.cs` | Absente (déjà signalée dans l'analyse XSS). |
| Endpoint API | `Endpoints/DemandeInformationGenerale` (`POST /api/demandes-anonymes`) | Exposé seulement en `Development`/`Unitaire`. **Ne doit pas être exposé en production sans anti-robot.** |

## 4. Pratiques du marché

### 4.1 Recommandations de référence

- **Cloudflare Turnstile** : trois modes de widget. *Managed* affiche une case seulement si nécessaire. *Non-interactive* affiche une barre de progression sans interaction. *Invisible* n'affiche jamais rien. L'option `appearance: "interaction-only"` masque complètement le widget tant qu'aucune interaction n'est requise. La documentation impose une **validation côté serveur** (`siteverify`) : un jeton est valide **300 secondes** et **ne peut servir qu'une fois**.
- **OWASP — Automated Threats to Web Applications** : un captcha seul ne suffit pas. Il faut le combiner avec une **limitation de débit**, une validation serveur et une journalisation.
- **Accessibilité** : le **GOV.UK Design System** déconseille les boutons désactivés (contraste faible, aucune explication). Le critère **WCAG 2.1 — 4.1.3 Messages d'état** demande que les changements d'état soient annoncés aux technologies d'assistance (`role="status"`, `aria-live`).

### 4.2 Solutions utilisées

| Solution | Fonctionnement | Visible pour l'utilisateur | Remarques |
|---|---|---|---|
| **Cloudflare Turnstile** | Défis exécutés dans le navigateur, sans pistage publicitaire | Non (Invisible) ou rarement (Managed + `interaction-only`) | Gratuit. **Déjà utilisé à l'AMF**. |
| **Google reCAPTCHA v3 / Enterprise** | Score de 0 à 1 calculé à partir du comportement | Non | Données envoyées à Google : point sensible avec la **Loi 25**. Seuil de score à ajuster. |
| **hCaptcha** (mode passif) | Score invisible | Non | Mode passif réservé à l'offre Enterprise payante. |
| **Friendly Captcha** | Preuve de travail (*proof-of-work*) calculée par le navigateur | Non (barre discrète) | Payant, hébergé dans l'UE. |
| **ALTCHA** | Preuve de travail, open source, auto-hébergeable | Non (barre discrète) | Aucun tiers. Moins efficace contre des robots qui exécutent du JavaScript. |
| **Champ piège + délai minimal** | Champ caché que seuls les robots remplissent ; refus des soumissions trop rapides | Non | Peu coûteux, mais facile à contourner. Le **remplissage automatique peut remplir le champ piège** et soumettre en moins de 2 secondes : à utiliser comme **signal**, jamais comme blocage. |

### 4.3 Le motif à éviter : désactiver le bouton

La plupart des intégrations qui posent problème ont deux défauts :

1. le bouton **Transmettre** reste désactivé tant que le jeton n'est pas prêt ;
2. la vérification démarre à la **saisie** (`input`, `focus`), alors que le remplissage automatique ne déclenche pas toujours ces événements. La vérification peut alors ne **jamais** démarrer.

Les grandes plateformes procèdent à l'inverse : la vérification démarre **au chargement de la page**, le bouton reste **toujours actif**, et un clic trop rapide **attend** le jeton (en général moins de 2 secondes) au lieu d'être refusé.

## 5. Options évaluées

### Option A — Conserver le widget visible (statu quo legacy)

| Avantages | Inconvénients |
|---|---|
| Comportement connu | **Refusé par le client** |
| Aucun changement côté client | Friction pour tous les utilisateurs |

### Option B — Turnstile en mode *Invisible*

| Avantages | Inconvénients |
|---|---|
| Jamais rien d'affiché | Un client légitime jugé suspect (VPN, navigateur très restrictif) est **refusé sans recours** |
| | Aucun moyen pour le client de prouver qu'il est humain |

### Option C — Turnstile *Managed* + `interaction-only` + bouton toujours actif *(recommandée)*

| Avantages | Inconvénients |
|---|---|
| Invisible pour la grande majorité des clients | Une case peut apparaître dans de rares cas |
| Solution de repli pour les cas douteux : jamais de blocage sans recours | Un peu de logique côté client (attente du jeton) |
| Fournisseur et secret déjà en place à l'AMF | Dépendance à Cloudflare (déjà le cas) |
| Compatible avec le remplissage automatique | |

### Option D — Sans service tiers (champ piège + délai + limitation de débit)

| Avantages | Inconvénients |
|---|---|
| Aucune dépendance externe, aucune donnée transmise à un tiers | Contourné facilement par un robot ciblé |
| | Faux positifs avec le remplissage automatique |
| | Protection insuffisante pour un formulaire public de l'AMF |

### Option E — Preuve de travail auto-hébergée (ALTCHA)

| Avantages | Inconvénients |
|---|---|
| Aucun tiers, open source | Nouveau composant à intégrer, maintenir et faire auditer |
| Invisible | Moins efficace contre des navigateurs automatisés |
| | Abandonne un fournisseur déjà en place |

### Synthèse

| Critère | A — Visible | B — Invisible | **C — Managed + interaction-only** | D — Sans tiers | E — ALTCHA |
|---|:---:|:---:|:---:|:---:|:---:|
| Protection contre les robots | Bonne | Bonne | **Bonne** | Faible | Moyenne |
| Expérience client | Faible | Très bonne | **Très bonne** | Très bonne | Très bonne |
| Recours pour un client jugé suspect | Oui | **Non** | **Oui** | Non | Oui |
| Compatible remplissage automatique | Oui | Oui (avec attente) | **Oui (avec attente)** | Risque de faux positifs | Oui (avec attente) |
| Effort | Nul | Faible | **Faible** | Faible | Moyen |
| Dépendance tierce | Cloudflare | Cloudflare | **Cloudflare (existant)** | Aucune | Aucune |

## 6. Architecture recommandée (option C)

```mermaid
flowchart LR
    subgraph Navigateur
        P[Page Razor<br/>chargement] --> W[Widget Turnstile<br/>Managed + interaction-only]
        W -->|jeton| H[Champ caché<br/>cf-turnstile-response]
        B[Bouton Transmettre<br/>toujours actif] --> S{Jeton prêt ?}
        S -->|oui| POST
        S -->|non| A[Attente ≤ 15 s<br/>message aria-live]
        A -->|jeton reçu| POST
        A -->|délai dépassé| E[Message + reset]
    end
    POST[POST formulaire<br/>+ antiforgery + jeton] --> RL[Limitation de débit<br/>par IP]
    RL --> F["Filtre de page<br/>[VerifierAntiRobot]"]
    F --> V[IVerificationAntiRobot<br/>TurnstileVerificationAntiRobot]
    V -->|siteverify| CF[(Cloudflare)]
    V --> KV[(Azure Key Vault<br/>clé secrète)]
    F -->|valide| PM[OnPostAsync<br/>→ MediatR → WCF]
    F -->|refusé| R[Page réaffichée<br/>+ bandeau d'erreur]
```

### 6.1 Séquence complète

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Nav as Navigateur
    participant CF as Cloudflare Turnstile
    participant Web as Misa.PortailAnonyme.Web
    participant KV as Azure Key Vault

    Client->>Nav: Ouvre la page
    Nav->>CF: Charge api.js et exécute le défi (arrière-plan)
    Client->>Nav: Remplissage automatique puis clic sur Transmettre
    alt Jeton déjà disponible
        Nav->>Web: POST formulaire + jeton
    else Jeton pas encore disponible
        Nav->>Nav: Bouton occupé + message « Vérification en cours… »
        CF-->>Nav: Jeton (callback)
        Nav->>Web: POST formulaire + jeton (automatique)
    end
    Web->>KV: Clé secrète (mise en cache)
    Web->>CF: siteverify (secret, jeton, IP, idempotency_key)
    CF-->>Web: success, hostname, action, error-codes
    alt Valide (success + hostname + action)
        Web-->>Client: Page de confirmation
    else Refusé ou Cloudflare injoignable
        Web-->>Client: Page réaffichée, données conservées, bandeau d'erreur
    end
```

### 6.2 Configuration du widget

| Paramètre | Valeur | Raison |
|---|---|---|
| Mode (tableau de bord Cloudflare) | **Managed** | Case affichée seulement si Cloudflare a un doute |
| `render` | **explicite** (`api.js?render=explicit`) | Contrôle du moment du rendu et accès à l'identifiant du widget |
| Démarrage | **au chargement de la page** | Indépendant des événements de saisie, donc du remplissage automatique |
| `appearance` | `interaction-only` | Widget invisible sauf si une interaction est requise |
| `action` | une valeur par formulaire (ex. `demande-information-generale`) | Vérifiée côté serveur : un jeton d'un autre formulaire est refusé |
| `refresh-expired` | `auto` | Renouvelle le jeton après 300 s (page laissée ouverte) |
| `retry` | `auto` | Nouvel essai automatique en cas d'erreur transitoire |
| `language` | langue de la page (`fr` / `en`) | Cohérence avec le portail |
| Clé publique (`sitekey`) | `data-sitekey`, lue depuis la configuration | **Publique**, peut figurer dans le HTML. La clé secrète ne quitte jamais le serveur. |

### 6.3 Comportement du bouton Transmettre

```mermaid
stateDiagram-v2
    [*] --> Actif
    Actif --> Soumission : clic + jeton prêt
    Actif --> Attente : clic + jeton absent
    Attente --> Attente : 2e clic ignoré
    Attente --> Soumission : jeton reçu
    Attente --> DefiAffiche : Cloudflare demande une interaction
    DefiAffiche --> Soumission : case cochée
    Attente --> Actif : 15 s écoulées (message + reset)
    Soumission --> [*]
```

Règles :

- le bouton n'a **jamais** l'attribut `disabled` ;
- en attente, il porte `aria-busy="true"` et un indicateur visuel ;
- le message d'état est placé dans une zone `role="status"` (lue par les lecteurs d'écran) ;
- le délai de 15 secondes est **suspendu** quand Cloudflare demande une interaction.

### 6.4 Côté client (TypeScript)

Vue Razor : configuration passée par attributs `data-*`, sans script inline (compatible CSP).

```cshtml
<div data-antirobot
     data-sitekey="@Model.AntiRobot.SiteKey"
     data-action="demande-information-generale"
     data-msg-attente="@Translator.T(AntiRobotTextCodes.Attente)"
     data-msg-defi="@Translator.T(AntiRobotTextCodes.Defi)"
     data-msg-echec="@Translator.T(AntiRobotTextCodes.Indisponible)"></div>
<p data-antirobot-statut role="status"></p>
<noscript><p class="text-danger">@Translator.T(AntiRobotTextCodes.JavaScriptRequis)</p></noscript>

@section PageScripts {
    <script src="~/dist/js/demandeInformationGenerale.js" asp-append-version="true"></script>
    <script src="https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit&onload=onTurnstileLoad" defer></script>
}
```

`Assets/ts/antirobot.ts` :

```ts
interface TurnstileApi {
    render(container: HTMLElement, options: Record<string, unknown>): string;
    getResponse(widgetId: string): string | undefined;
    reset(widgetId: string): void;
}

declare global {
    interface Window {
        turnstile?: TurnstileApi;
        onTurnstileLoad?: () => void;
    }
}

const DELAI_MAX_ATTENTE_MS = 15_000;

export function initialiserAntiRobot(form: HTMLFormElement): void {
    const conteneur = form.querySelector<HTMLElement>('[data-antirobot]');
    const statut = form.querySelector<HTMLElement>('[data-antirobot-statut]');
    const bouton = form.querySelector<HTMLButtonElement>('button[type="submit"]');
    if (!conteneur || !statut || !bouton) return;

    let widgetId: string | undefined;
    let enAttente = false;
    let minuterie: number | undefined;

    const afficher = (message = '') => { statut.textContent = message; };
    const arreterAttente = () => {
        enAttente = false;
        bouton.removeAttribute('aria-busy');
        window.clearTimeout(minuterie);
    };

    window.onTurnstileLoad = () => {
        widgetId = window.turnstile!.render(conteneur, {
            sitekey: conteneur.dataset.sitekey,
            action: conteneur.dataset.action,
            language: document.documentElement.lang,
            appearance: 'interaction-only',
            'refresh-expired': 'auto',
            retry: 'auto',
            callback: () => {
                if (!enAttente) return;
                arreterAttente();
                afficher();
                form.requestSubmit(bouton);          // relance la soumission native
            },
            'before-interactive-callback': () => {
                window.clearTimeout(minuterie);      // le client interagit : pas de délai
                afficher(conteneur.dataset.msgDefi);
            },
        });
    };

    form.addEventListener('submit', (event) => {
        const jeton = widgetId ? window.turnstile?.getResponse(widgetId) : undefined;
        if (jeton) return;                           // jeton prêt : soumission normale

        event.preventDefault();
        if (enAttente) return;                       // double clic ignoré

        enAttente = true;
        bouton.setAttribute('aria-busy', 'true');
        afficher(conteneur.dataset.msgAttente);
        minuterie = window.setTimeout(() => {
            arreterAttente();
            afficher(conteneur.dataset.msgEchec);
            if (widgetId) window.turnstile?.reset(widgetId);
        }, DELAI_MAX_ATTENTE_MS);
    });
}
```

Notes :

- `requestSubmit()` relance la validation HTML et l'événement `submit`. Comme le jeton est maintenant présent, la soumission part normalement, avec le jeton antiforgery et le champ `cf-turnstile-response`.
- Si le script Cloudflare est bloqué, `window.turnstile` n'existe pas. Le délai de 15 secondes affiche alors le message du scénario 5.

### 6.5 Côté serveur

**Contrat** (`Misa.PortailAnonyme.Application`) : la vérification anti-robot est un besoin technique de l'application, pas une règle du domaine.

```csharp
public enum ResultatAntiRobot { Valide, Refuse, ServiceIndisponible }

public interface IVerificationAntiRobot
{
    Task<ResultatAntiRobot> VerifierAsync(
        string? jeton, string actionAttendue, string? adresseIp, CancellationToken ct);
}
```

**Implémentation** (`Misa.PortailAnonyme.Infrastructure`) :

```csharp
public sealed class AntiRobotOptions
{
    public required string SiteKey { get; init; }                 // publique
    public required string NomSecret { get; init; }               // NOM du secret dans Key Vault, jamais la valeur
    public required string[] HostnamesAutorises { get; init; }
}

internal sealed class TurnstileVerificationAntiRobot(
    HttpClient http,
    ITurnstileSecretProvider secrets,                             // Key Vault via Misa.AzureClient, mis en cache
    IOptions<AntiRobotOptions> options,
    ILogger<TurnstileVerificationAntiRobot> logger) : IVerificationAntiRobot
{
    public async Task<ResultatAntiRobot> VerifierAsync(
        string? jeton, string actionAttendue, string? adresseIp, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(jeton) || jeton.Length > 2048)
            return ResultatAntiRobot.Refuse;

        var champs = new Dictionary<string, string>
        {
            ["secret"] = await secrets.ObtenirAsync(ct),
            ["response"] = jeton,
            ["idempotency_key"] = Guid.NewGuid().ToString()       // permet un nouvel essai sans "jeton déjà utilisé"
        };
        if (adresseIp is not null) champs["remoteip"] = adresseIp;

        try
        {
            using var reponse = await http.PostAsync("siteverify", new FormUrlEncodedContent(champs), ct);
            if (!reponse.IsSuccessStatusCode) return ResultatAntiRobot.ServiceIndisponible;

            var resultat = await reponse.Content.ReadFromJsonAsync<SiteVerifyResponse>(ct);
            if (resultat is { Success: true }
                && resultat.Action == actionAttendue
                && options.Value.HostnamesAutorises.Contains(resultat.Hostname, StringComparer.OrdinalIgnoreCase))
            {
                return ResultatAntiRobot.Valide;
            }

            // Journaliser les codes d'erreur, jamais le jeton ni le secret.
            logger.LogWarning("Vérification anti-robot refusée. Codes: {Codes}, Action: {Action}",
                string.Join(',', resultat?.ErrorCodes ?? []), resultat?.Action);
            return ResultatAntiRobot.Refuse;
        }
        catch (Exception ex) when (ex is HttpRequestException or JsonException
                                   || (ex is TaskCanceledException && !ct.IsCancellationRequested))
        {
            logger.LogError(ex, "Service de vérification anti-robot injoignable.");
            return ResultatAntiRobot.ServiceIndisponible;
        }
    }
}
```

Enregistrement :

```csharp
services.AddOptions<AntiRobotOptions>().BindConfiguration("AntiRobot").ValidateOnStart();
services.AddHttpClient<IVerificationAntiRobot, TurnstileVerificationAntiRobot>(client =>
{
    client.BaseAddress = new Uri("https://challenges.cloudflare.com/turnstile/v0/");
    client.Timeout = TimeSpan.FromSeconds(10);
});
```

**Point d'application unique** (`Misa.PortailAnonyme.Web`) : un filtre de page, équivalent moderne du `CaptchaValidatorAttribute` legacy.

```csharp
[AttributeUsage(AttributeTargets.Class)]
public sealed class VerifierAntiRobotAttribute(string action) : Attribute, IAsyncPageFilter
{
    public const string ChampJeton = "cf-turnstile-response";

    public Task OnPageHandlerSelectionAsync(PageHandlerSelectedContext context) => Task.CompletedTask;

    public async Task OnPageHandlerExecutionAsync(
        PageHandlerExecutingContext context, PageHandlerExecutionDelegate next)
    {
        var http = context.HttpContext;
        if (!HttpMethods.IsPost(http.Request.Method))
        {
            await next();
            return;
        }

        var verification = http.RequestServices.GetRequiredService<IVerificationAntiRobot>();
        var resultat = await verification.VerifierAsync(
            http.Request.Form[ChampJeton],
            action,
            http.Connection.RemoteIpAddress?.ToString(),
            http.RequestAborted);

        if (resultat != ResultatAntiRobot.Valide)
        {
            context.ModelState.AddModelError(string.Empty, resultat == ResultatAntiRobot.Refuse
                ? AntiRobotTextCodes.Refuse
                : AntiRobotTextCodes.Indisponible);
            context.Result = new PageResult();       // page réaffichée avec les données saisies
            return;
        }

        await next();
    }
}
```

```csharp
[VerifierAntiRobot("demande-information-generale")]
public sealed class IndexModel : PageModel { /* inchangé */ }
```

Effets :

- la vérification a lieu **avant** `OnPostAsync` : aucune demande n'est envoyée au CRM sans jeton valide ;
- un **seul** endroit à auditer, réutilisable pour le formulaire *Demande d'assistance* ;
- les erreurs passent par `ModelState`, comme les autres validations de la page ; il faut ajouter un **bandeau d'erreur général** à la page (absent aujourd'hui).

### 6.6 Défenses complémentaires

| Mesure | Détail | Statut |
|---|---|---|
| **Antiforgery** | Automatique avec Razor Pages | Déjà en place |
| **Limitation de débit** | `AddRateLimiter` sur les POST des formulaires, par IP (valeurs à calibrer, ex. 5 soumissions / 10 min). Nécessite `ForwardedHeaders` si le portail est derrière un proxy ou un répartiteur. | À ajouter |
| **CSP** | `script-src 'self' https://challenges.cloudflare.com; frame-src https://challenges.cloudflare.com` (à fusionner avec la CSP proposée dans l'analyse XSS) | À ajouter |
| **Validation serveur des champs** | Déjà en place (`ModelState`) | Déjà en place |
| **Champ piège** | Optionnel. Nom non sémantique, `tabindex="-1"`, `aria-hidden="true"`, `autocomplete="off"`. **Journalisé comme signal, pas bloquant.** | Optionnel |
| **Journalisation** | Codes d'erreur Cloudflare, action, résultat. Jamais le jeton ni le secret. | À ajouter |

Exemple de limitation de débit :

```csharp
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(contexte =>
        HttpMethods.IsPost(contexte.Request.Method)
        && contexte.Request.Path.StartsWithSegments("/DemandeInformationGenerale")
            ? RateLimitPartition.GetFixedWindowLimiter(
                contexte.Connection.RemoteIpAddress?.ToString() ?? "inconnue",
                _ => new FixedWindowRateLimiterOptions { PermitLimit = 5, Window = TimeSpan.FromMinutes(10) })
            : RateLimitPartition.GetNoLimiter("aucune"));
});

// après app.UseRouting()
app.UseRateLimiter();
```

## 7. Comportements attendus (maquettes)

> Maquettes indicatives. Le rendu final suivra le système de design Misa (`<misa-button>`, couleurs, typographie). Les textes sont des propositions à faire valider (section 8).

### Scénario 1 — Parcours normal

La vérification est terminée avant le clic. Le client ne voit rien.

![Scénario 1 — Parcours normal](images/antirobot/01-parcours-normal.svg)

### Scénario 2 — Clic avant la fin de la vérification (remplissage automatique)

Le client clique 2 secondes après l'ouverture de la page. Le bouton n'est pas grisé : il passe en état « occupé », un message explique l'attente, et la demande part automatiquement dès que le jeton arrive.

![Scénario 2 — Clic avant le jeton](images/antirobot/02-clic-avant-jeton.svg)

### Scénario 3 — Vérification supplémentaire requise (cas rare)

Cloudflare a un doute. Le widget apparaît avec une case à cocher. Une fois la case cochée, la soumission en attente reprend automatiquement.

![Scénario 3 — Vérification requise](images/antirobot/03-verification-requise.svg)

### Scénario 4 — Jeton refusé par le serveur

Le jeton est expiré, déjà utilisé, ou ne correspond pas au domaine ou à l'action. La page est réaffichée avec les données saisies, un bandeau d'erreur, et un nouveau jeton est obtenu automatiquement.

![Scénario 4 — Jeton refusé](images/antirobot/04-jeton-refuse.svg)

### Scénario 5 — Vérification impossible

Aucun jeton après 15 secondes (bloqueur de contenu, pare-feu d'entreprise, Cloudflare indisponible). Message clair, moyen de contact alternatif, nouvel essai possible sans perdre la saisie.

![Scénario 5 — Vérification impossible](images/antirobot/05-verification-impossible.svg)

### 7.1 Cas limites

| Cas | Comportement attendu |
|---|---|
| Double clic sur Transmettre | Le 2e clic est ignoré pendant l'attente. Une seule demande est envoyée. |
| Page ouverte plus de 5 minutes | `refresh-expired: auto` renouvelle le jeton. Aucun impact pour le client. |
| Retour arrière après confirmation | La page est rechargée, un nouveau jeton est obtenu. L'ancien jeton (déjà utilisé) n'est jamais réutilisé. |
| JavaScript désactivé | Message `<noscript>` affiché dès l'ouverture : la soumission n'est pas possible. |
| Pièces jointes + refus serveur | Les fichiers doivent être sélectionnés de nouveau (limite d'un POST classique). Le bandeau le précise si des pièces jointes étaient présentes. |
| Lecteur d'écran | Messages d'attente et d'erreur annoncés (`role="status"`, `role="alert"`). Focus placé sur le bandeau d'erreur. |
| Trop de soumissions depuis une IP | Réponse 429 avec une page explicative (pas une page d'erreur technique). |

## 8. Messages proposés (reftexts à créer au CRM)

| Code proposé | Français | Anglais |
|---|---|---|
| `AntiRobotAttente` | Vérification de sécurité en cours… Votre demande sera transmise automatiquement dans un instant. | Security check in progress… Your request will be submitted automatically in a moment. |
| `AntiRobotDefi` | Une vérification supplémentaire est requise. Veuillez cocher la case ci-dessous. | An additional check is required. Please tick the box below. |
| `AntiRobotRefuse` | La vérification de sécurité n'a pas été confirmée. Vos renseignements sont conservés. Veuillez cliquer de nouveau sur Transmettre. | The security check could not be confirmed. Your information has been kept. Please click Submit again. |
| `AntiRobotIndisponible` | Nous n'avons pas pu effectuer la vérification de sécurité. Vérifiez votre connexion Internet ou désactivez tout bloqueur de contenu pour ce site, puis réessayez. Si le problème persiste, communiquez avec le Centre d'information. | We were unable to complete the security check. Check your Internet connection or disable any content blocker for this site, then try again. If the problem persists, please contact the Information Centre. |
| `AntiRobotJavaScriptRequis` | JavaScript doit être activé pour transmettre ce formulaire. | JavaScript must be enabled to submit this form. |
| `AntiRobotMention` | Ce formulaire est protégé par une vérification de sécurité automatique. | This form is protected by an automatic security check. |

Le message legacy `M002_CAPTCHA_NON_VALIDE` n'est plus adapté : le client ne voit plus de captcha.

## 9. Écarts avec le plan du 2026-08-25

| Plan du 2026-08-25 | Proposition | Raison |
|---|---|---|
| Widget en rendu implicite (`<div class="cf-turnstile">`) | Rendu **explicite**, `appearance: interaction-only` | Le rendu implicite affiche le widget en permanence |
| Rien sur le bouton ni le remplissage automatique | Bouton toujours actif + attente du jeton (section 6.3) | Besoin principal du client |
| Validation de `success` et `error-codes` seulement | Validation de `success`, **`hostname`** et **`action`** | Empêche la réutilisation d'un jeton obtenu sur un autre site ou formulaire |
| Nouvel essai Polly sur `siteverify` | Possible seulement avec `idempotency_key` | Sans clé, le 2e appel échoue (« jeton déjà utilisé ») |
| `ICaptchaValidator` dans le **Domain** | `IVerificationAntiRobot` dans l'**Application** | Besoin technique, pas une règle métier |
| `CaptchaValidationBehavior` MediatR + `IRequireCaptcha` sur les commandes | **Filtre de page** `[VerifierAntiRobot]` | Le jeton est une donnée de transport. Les commandes actuelles (`EnvoyerDemandeInformationGeneraleCommand`) portent un objet du domaine. Les projets `.Api`, `.Contracts` et `.ContractMappers` n'existent pas. |
| `turnstile.render(...)` à chaque échec (comme `RecreerCaptcha()`) | `turnstile.reset(widgetId)` côté client ; nouveau rendu automatique quand la page est réaffichée | Plus simple, recommandé par Cloudflare |
| Comportement en cas de panne de Cloudflare non précisé | Décision demandée (section 12) | Choix sécurité / service à la clientèle |
| Tests unitaires seulement | Tests unitaires + **Playwright** (déjà configuré dans le projet) | Les scénarios 2 à 5 se testent de bout en bout |

## 10. Tests

| Niveau | Cas |
|---|---|
| Unitaires — `TurnstileVerificationAntiRobot` (`HttpMessageHandler` simulé) | Jeton vide ; jeton > 2048 caractères ; `success=false` ; mauvaise `action` ; mauvais `hostname` ; HTTP 500 ; délai dépassé ; JSON invalide ; cas valide |
| Unitaires — `VerifierAntiRobotAttribute` | GET non vérifié ; POST refusé → `PageResult` + erreur ; POST indisponible → message distinct ; POST valide → `OnPostAsync` appelé |
| Playwright | Avec les **clés de test officielles Cloudflare** (toujours accepté, toujours refusé, interaction forcée) : scénarios 1, 3, 4 |
| Playwright — scénario 2 | Retarder `challenges.cloudflare.com` avec `page.route(...)`, remplir puis cliquer immédiatement : la demande part une fois le jeton reçu, sans 2e clic |
| Playwright — scénario 5 | Bloquer `challenges.cloudflare.com` avec `route.abort()` : message affiché après 15 s, données conservées |
| Accessibilité | Bouton jamais `disabled` ; message annoncé (`role="status"`) ; focus sur le bandeau d'erreur |

## 11. Plan d'action

| # | Action | Responsable |
|---|---|---|
| 1 | Configurer un widget Turnstile en mode **Managed** pour le nouveau portail (hostnames par environnement) | Plateforme / Sécurité |
| 2 | Provisionner la clé secrète dans Key Vault (dev, test, prod) et fixer `AntiRobot:NomSecret` | Plateforme |
| 3 | Créer `IVerificationAntiRobot`, `TurnstileVerificationAntiRobot` et `ITurnstileSecretProvider` (patron `Misa.AzureClient`) | Équipe dev |
| 4 | Créer le filtre `[VerifierAntiRobot]` et le bandeau d'erreur général | Équipe dev |
| 5 | Créer `antirobot.ts` et l'intégrer au formulaire *Demande d'information générale* | Équipe dev |
| 6 | Ajouter la limitation de débit et la CSP | Équipe dev / Architecture |
| 7 | Créer les reftexts FR/EN (section 8) | Équipe fonctionnelle CRM |
| 8 | Mettre à jour l'avis de confidentialité (traitement par Cloudflare) | Juridique / Responsable de la protection des renseignements personnels |
| 9 | Tests unitaires et Playwright (section 10) | Équipe dev |
| 10 | Réutiliser pour le formulaire *Demande d'assistance* | Équipe dev |

## 12. Décisions demandées à l'architecture

1. Valider l'**option C** (Turnstile *Managed* + `interaction-only` + bouton toujours actif).
2. Choisir le comportement si **Cloudflare est injoignable côté serveur** :
   - **refuser** la demande (*fail-closed*, comme le legacy) — recommandé ;
   - ou **accepter** la demande sous surveillance (*fail-open*), avec limitation de débit renforcée et journalisation.
3. Valider l'emplacement de la vérification : **filtre de page** dans le Web plutôt qu'un comportement MediatR.
4. Valider la **limitation de débit** (seuils) et la configuration `ForwardedHeaders` selon l'infrastructure réseau.
5. Valider l'introduction de la **CSP** (commune avec l'analyse XSS).
6. Se prononcer sur le **champ piège** (signal journalisé uniquement, ou non retenu).
7. Confirmer le **délai maximal d'attente** côté client (15 s proposé).

## 13. Références

- Cloudflare Turnstile — Modes de widget : <https://developers.cloudflare.com/turnstile/concepts/widget/>
- Cloudflare Turnstile — Configuration côté client (rendu explicite, `appearance`, `refresh-expired`) : <https://developers.cloudflare.com/turnstile/get-started/client-side-rendering/>
- Cloudflare Turnstile — Validation côté serveur (`siteverify`, `idempotency_key`) : <https://developers.cloudflare.com/turnstile/get-started/server-side-validation/>
- Cloudflare Turnstile — Clés de test : <https://developers.cloudflare.com/turnstile/troubleshooting/testing/>
- OWASP — Automated Threats to Web Applications : <https://owasp.org/www-project-automated-threats-to-web-applications/>
- GOV.UK Design System — Button (boutons désactivés) : <https://design-system.service.gov.uk/components/button/>
- W3C — WCAG 2.1, critère 4.1.3 Messages d'état : <https://www.w3.org/WAI/WCAG21/Understanding/status-messages.html>
- Microsoft — Limitation de débit dans ASP.NET Core : <https://learn.microsoft.com/aspnet/core/performance/rate-limit>
- Microsoft — Filtres de page Razor Pages : <https://learn.microsoft.com/aspnet/core/razor-pages/filter>
