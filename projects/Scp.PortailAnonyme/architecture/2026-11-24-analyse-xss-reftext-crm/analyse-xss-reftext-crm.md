# Analyse — Affichage des reftexts HTML pilotés au CRM et constats XSS Fortify

| | |
|---|---|
| **Projet** | Misa.PortailAnonyme (formulaires web) |
| **Sujet** | Rendu des libellés et messages (reftexts) contenant du HTML |
| **Date** | 2026-11-24 |
| **Statut** | Proposition — décision d'architecture demandée |

---

## 1. Contexte

Les libellés et messages des formulaires web sont gérés dans **Dynamics CRM** sous forme de *reftexts*. Certains contiennent du HTML pour la mise en forme : paragraphes, titres, gras, italique, liens.

Le rapport **Fortify** signale ces affichages comme des vulnérabilités **XSS** (Cross-Site Scripting). Le portail insère en effet du HTML provenant d'une source externe à l'application, avec `@Html.Raw(...)`.

### Exemple de reftext

```html
<h2 panneau>Droits d'accès et de rectification</2>Vous pouvez consulter les renseignements
personnels qui vous concernent, en obtenir une copie ou demander leur correction s'ils sont
inexacts, incomplets ou ambigus. Vous pouvez aussi faire cette demande si leur collecte, leur
communication ou leur conservation ne sont pas autorisées par la *Loi sur l'accès*.
<a href="https://test.ca"><b>Pour plus d'information</b>.</a>
```

Ce reftext illustre aussi un problème de **qualité de saisie** :

- `<h2 …>` est fermé par `</2>` au lieu de `</h2>`, donc tout le paragraphe tombe dans le titre.
- `panneau` est un attribut inventé. Une classe CSS ne devrait pas venir du CRM.
- `*Loi sur l'accès*` est de la syntaxe Markdown, pas du HTML.

## 2. Question posée

> Faut-il découper les reftexts pour éliminer le HTML, ou existe-t-il une meilleure pratique ?

## 3. État actuel dans le code

| Élément | Fichier | Constat |
|---|---|---|
| Nettoyeur HTML | `Misa.PortailAnonyme.Web/Localization/ReferenceTextHtmlSanitizer.cs` | Utilise **Ganss.Xss (HtmlSanitizer)** avec une liste blanche. C'est la bonne base. |
| Liste blanche | idem | `p, br, strong, em, ul, ol, li`. Il manque `a`, `h2`, `b`, `i`, et `AllowedSchemes.Clear()` retire **tous les liens**. |
| Rendu | `Misa.PortailAnonyme.Web/Pages/Index.cshtml` | `@Html.Raw(Translator.T(...).Sanitize())` placé dans un `<p>`, ce qui donne du HTML invalide si le reftext contient un `<p>` ou un `<h2>`. |
| Instance | idem | Un nouveau `HtmlSanitizer` est créé à chaque appel. Une instance partagée suffit. |
| Défense en profondeur | `Program.cs` | Pas d'en-tête **Content-Security-Policy**. |
| Tests | `Misa.PortailAnonyme.Web.Tests/Traductions/ReferenceTextHtmlSanitizerTests.cs` | Présents. À enrichir avec des cas d'attaque. |

**Pourquoi Fortify signale quand même :** l'analyse statique suit la donnée de la source (le CRM) jusqu'à `Html.Raw`. Fortify ne sait pas qu'une librairie tierce comme Ganss.Xss nettoie la donnée. Il faut donc le lui déclarer (voir section 7).

## 4. Pratiques du marché

### 4.1 Recommandations de référence

- **OWASP — XSS Prevention Cheat Sheet** : quand une application doit accepter du HTML, elle doit le passer dans un **nettoyeur reconnu à liste blanche**. HtmlSanitizer pour .NET et DOMPurify pour JS sont cités. L'encodage simple ne s'applique pas dans ce cas.
- **Microsoft — ASP.NET Core** : Razor encode par défaut. `Html.Raw` ne doit être utilisé que sur un contenu **de confiance ou nettoyé**.
- **CSP** : recommandée par OWASP et Mozilla comme **défense en profondeur**, pour bloquer l'exécution de scripts injectés même si un nettoyage échoue.

### 4.2 Comment font les CMS populaires

| Plateforme | Approche |
|---|---|
| **WordPress** | Nettoyeur **KSES** (`wp_kses_post`) à liste blanche. Seuls les rôles de confiance (`unfiltered_html`) y échappent. |
| **Drupal** | **Formats de texte** (Basic HTML, Full HTML) qui définissent les balises permises. Le filtrage se fait **à l'affichage**, pas à la saisie. |
| **Umbraco (.NET)** | Éditeur riche stockant du HTML. Les versions récentes exposent une interface `IHtmlSanitizer`, généralement branchée sur **Ganss.Xss**. |
| **Optimizely / Sitecore (.NET)** | Champs riches HTML (`XhtmlString`…) avec des balises configurées, souvent complétés d'un nettoyage au rendu. |
| **GitHub, Stack Overflow** | **Markdown → HTML → nettoyeur à liste blanche**, avec une CSP stricte. |
| **CMS headless (Contentful, Sanity, Storyblok)** | Texte enrichi stocké en **JSON structuré** (Rich Text, Portable Text), converti en composants. Aucun HTML brut n'est injecté. |

**Conclusion :** l'approche *HTML + nettoyeur à liste blanche côté serveur + CSP* est le standard de l'industrie pour du contenu riche géré par des rédacteurs.

## 5. Options évaluées

### Option A — Découper les reftexts (supprimer le HTML)

| Reftext | Contenu |
|---|---|
| `Mxxx_TITRE` | Droits d'accès et de rectification |
| `Mxxx_TEXTE` | Vous pouvez consulter … autorisées par la `{0}`. `{1}` |
| `Mxxx_LOI` | Loi sur l'accès |
| `Mxxx_LIEN_LIBELLE` | Pour plus d'information |
| `Mxxx_LIEN_URL` | https://test.ca |

| Avantages | Inconvénients |
|---|---|
| Aucun HTML venant du CRM | Explosion du nombre de reftexts (×5 pour un paragraphe) |
| | Mise en forme figée dans le code : chaque changement exige un déploiement |
| | Traduction difficile : l'ordre des mots varie FR/EN et les `{0}` n'ont pas de contexte |
| | **Ne règle pas Fortify** : il faut encore `Html.Raw` pour insérer `<em>` et `<a>` |

### Option B — HTML + nettoyeur à liste blanche *(recommandée)*

On conserve le HTML dans le CRM, on le nettoie au rendu avec Ganss.Xss, et on centralise le rendu dans un composant unique.

| Avantages | Inconvénients |
|---|---|
| Conforme OWASP et aux pratiques des CMS du marché | Fortify doit être configuré (règle ou audit) |
| Base déjà en place dans le code | La qualité du HTML saisi reste à encadrer |
| Aucun impact pour les rédacteurs CRM | |
| Changements de mise en forme sans déploiement | |

### Option C — Markdown + nettoyeur

Les rédacteurs saisissent du Markdown (`**gras**`, `*italique*`, `[lien](https://…)`). Le portail le convertit avec **Markdig** (`DisableHtml()`), puis passe le résultat dans le même nettoyeur.

| Avantages | Inconvénients |
|---|---|
| Plus simple et moins d'erreurs pour les rédacteurs (ils l'utilisent déjà : `*Loi sur l'accès*`) | Migration des reftexts existants |
| Surface d'attaque réduite | Dépendance supplémentaire (Markdig) |
| | Le nettoyeur reste nécessaire : Markdig ne bloque pas `javascript:` dans les liens |

### Option D — Contenu structuré (JSON)

Le texte enrichi est stocké sous forme d'arbre JSON, comme dans les CMS headless.

| Avantages | Inconvénients |
|---|---|
| Le plus sûr : aucun HTML brut | Non supporté par Dynamics pour des reftexts |
| | Format et outil de saisie à développer : disproportionné pour le besoin |

### Synthèse

| Critère | A — Découpage | B — HTML + nettoyeur | C — Markdown | D — JSON |
|---|:---:|:---:|:---:|:---:|
| Sécurité | Bonne | Bonne | Très bonne | Excellente |
| Règle Fortify | Non | Avec config | Avec config | Oui |
| Effort | Élevé | **Faible** | Moyen | Très élevé |
| Autonomie des rédacteurs | Faible | **Élevée** | Élevée | Moyenne |
| Traduction | Difficile | **Simple** | Simple | Moyenne |
| Pratique du marché | Rare | **Standard** | Courante | Tendance headless |

## 6. Architecture recommandée (option B)

```mermaid
flowchart LR
    CRM[(Dynamics CRM<br/>reftexts HTML)] --> Cache[Catalogue de traductions<br/>ITranslator]
    Cache --> TH["Tag Helper &lt;reftext&gt;<br/>(point de rendu unique)"]
    TH -->|riche=false| Enc[Encodage Razor]
    TH -->|riche=true| San[ReferenceTextHtmlSanitizer<br/>Ganss.Xss — liste blanche]
    San --> Page[Page HTML]
    Enc --> Page
    Page --> CSP[En-tête CSP<br/>script-src 'self']
    CSP --> Nav[Navigateur]
```

### 6.1 Liste blanche proposée

| Catégorie | Permis |
|---|---|
| Balises | `p`, `br`, `h2`, `h3`, `strong`, `b`, `em`, `i`, `ul`, `ol`, `li`, `a` |
| Attributs | `href` uniquement |
| Schémas d'URL | `https`, `mailto` |
| CSS / `style` / `class` | Aucun |
| Post-traitement | Ajout automatique de `rel="noopener noreferrer"` sur les liens |

Tout le reste est retiré : `<script>`, `on*=`, `javascript:`, `<iframe>`, `style`, etc.

### 6.2 Nettoyeur

```csharp
public static class ReferenceTextHtmlSanitizer
{
    private static readonly HtmlSanitizer Sanitizer = Create();

    private static HtmlSanitizer Create()
    {
        var sanitizer = new HtmlSanitizer();
        sanitizer.AllowedTags.Clear();
        sanitizer.AllowedTags.UnionWith(["p", "br", "h2", "h3", "strong", "b", "em", "i", "ul", "ol", "li", "a"]);
        sanitizer.AllowedAttributes.Clear();
        sanitizer.AllowedAttributes.Add("href");
        sanitizer.AllowedCssProperties.Clear();
        sanitizer.AllowedSchemes.Clear();
        sanitizer.AllowedSchemes.UnionWith(["https", "mailto"]);
        sanitizer.PostProcessNode += (_, e) =>
        {
            if (e.Node is IHtmlAnchorElement a)
            {
                a.SetAttribute("rel", "noopener noreferrer");
            }
        };
        return sanitizer;
    }

    public static string Sanitize(this string html) => Sanitizer.Sanitize(html);
}
```

### 6.3 Point de rendu unique (Tag Helper)

```csharp
[HtmlTargetElement("reftext", Attributes = "code")]
public sealed class RefTextTagHelper(ITranslator translator) : TagHelper
{
    public required string Code { get; set; }
    public bool Riche { get; set; }

    public override void Process(TagHelperContext context, TagHelperOutput output)
    {
        output.TagName = "div";
        var texte = translator.T(Code);
        if (Riche) output.Content.SetHtmlContent(texte.Sanitize());
        else output.Content.SetContent(texte);
    }
}
```

```cshtml
<reftext code="@ReferenceTextCodes.HomeInstruction" riche="true" />
```

Effets :
- `Html.Raw` disparaît des vues. Il n'y a **qu'un seul** endroit à auditer.
- Par défaut le texte est **encodé**. Le HTML n'est permis que si on le demande explicitement (`riche="true"`).
- Le conteneur `<div>` évite les imbrications invalides (`<p><h2>`).

### 6.4 Défense en profondeur — CSP

```
Content-Security-Policy: default-src 'self'; script-src 'self'; object-src 'none'; base-uri 'self'; frame-ancestors 'none'
```

À ajuster selon les besoins réels du portail (Vite, polices, analytique).

### 6.5 Structure vs contenu

- Les **titres de section** deviennent des reftexts séparés. Le `<h2>` et la classe CSS (ex. `panneau`) sont gérés dans Razor.
- La **mise en forme dans le texte** (gras, italique, liens) reste dans le reftext et passe par le nettoyeur.

## 7. Traitement des constats Fortify

| Approche | Description | Recommandation |
|---|---|---|
| **Règle de nettoyage personnalisée** (*Custom Cleanse Rule*) | Déclarer `ReferenceTextHtmlSanitizer.Sanitize` comme fonction de nettoyage XSS. Fortify cesse alors de signaler les flux qui y passent. | **À privilégier**, en collaboration avec l'équipe AppSec |
| **Audit dans SSC** | Marquer les constats *Not an Issue* ou *Mitigated*, avec une justification : nettoyeur à liste blanche, tests unitaires, CSP, point de rendu unique. | Solution transitoire ou en l'absence de règle |

Grâce au point de rendu unique (Tag Helper), l'audit ou la règle ne porte que sur **un seul emplacement**.

## 8. Gouvernance du contenu CRM

Le nettoyeur protège contre les attaques, mais **ne corrige pas un HTML mal formé** (exemple de la section 1). Mesures proposées :

1. **Guide de rédaction** pour les gestionnaires de reftexts : balises permises et exemples.
2. **Test automatisé** sur le catalogue de reftexts : signaler tout reftext dont le contenu est modifié par le nettoyeur (balises interdites, HTML invalide).
3. **Droits CRM** : restreindre la modification des reftexts aux rôles autorisés.
4. **À moyen terme (optionnel)** : envisager le Markdown (option C) si les erreurs de saisie persistent.

## 9. Plan d'action

| # | Action | Responsable |
|---|---|---|
| 1 | Élargir la liste blanche et utiliser une instance partagée du nettoyeur | Équipe dev |
| 2 | Créer le Tag Helper `<reftext>` et remplacer les `Html.Raw` | Équipe dev |
| 3 | Ajouter les tests unitaires d'attaque (`<script>`, `onerror`, `javascript:`, `<iframe>`…) | Équipe dev |
| 4 | Ajouter l'en-tête CSP | Équipe dev / Architecture |
| 5 | Déclarer la règle de nettoyage Fortify ou documenter l'audit SSC | AppSec / Architecture |
| 6 | Séparer les titres en reftexts distincts et corriger les reftexts mal formés | Équipe fonctionnelle CRM |
| 7 | Rédiger le guide de rédaction des reftexts | Équipe fonctionnelle CRM |

## 10. Décisions demandées à l'architecture

1. Valider l'**option B** (HTML + nettoyeur à liste blanche) comme standard pour les reftexts riches.
2. Valider la **liste blanche** proposée (section 6.1).
3. Valider l'introduction d'une **CSP** sur le portail.
4. Choisir le mode de traitement **Fortify** : règle de nettoyage personnalisée ou audit SSC.
5. Se prononcer sur l'éventuelle évolution vers le **Markdown** (option C).

## 11. Références

- OWASP — Cross Site Scripting Prevention Cheat Sheet : <https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html>
- OWASP — Content Security Policy Cheat Sheet : <https://cheatsheetseries.owasp.org/cheatsheets/Content_Security_Policy_Cheat_Sheet.html>
- Microsoft — Prévenir le XSS dans ASP.NET Core : <https://learn.microsoft.com/aspnet/core/security/cross-site-scripting>
- Ganss.Xss (HtmlSanitizer) : <https://github.com/mganss/HtmlSanitizer>
- WordPress — `wp_kses_post` : <https://developer.wordpress.org/reference/functions/wp_kses_post/>
