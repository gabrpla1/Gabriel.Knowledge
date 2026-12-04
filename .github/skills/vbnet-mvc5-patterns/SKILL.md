---
name: vbnet-mvc5-patterns
description: >
  Patterns VB.NET spécifiques au projet de migration MVC 5 de l'AMF.
  Utiliser cette skill pour générer des Controllers, ViewModels, Services et vues Razor
  en VB.NET, compatibles MVC 5 et préparés pour la migration .NET 8.
  Déclencher sur : Controller, ViewModel, Service, ActionResult, Razor, .vbhtml,
  conversion code-behind, Page_Load, Button_Click, PostBack, VB.NET.
license: MIT — Usage interne AMF
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `implementation`.
- Compatibilité : ASP.NET WebForms/MVC 2 vers MVC 5 hybride en VB.NET, préparé
    pour .NET 8.
- Activer pour Controllers, ViewModels, Services ou vues Razor en VB.NET/MVC 5.
- Pour une investigation strictement en lecture seule, appliquer les garde-fous
    globaux sans routage préalable. Pour toute écriture ou lecture mémoire,
    valider `project-memory-routing` et ne lire que les conventions ciblées.
    Ne pas activer pour une tâche de gouvernance.

# Skill : Patterns VB.NET + MVC 5 — AMF

## Contexte

Migration ASP.NET WebForms + MVC 2 (VB.NET) vers MVC 5 hybride.
Tout le code généré est en **VB.NET** — jamais en C# avant la Phase 3.
Chaque artefact généré doit être compatible avec la migration future vers .NET 8.

---

## Conventions de Nommage — Ce Projet

| Artefact | Pattern | Emplacement |
|----------|---------|-------------|
| Controller | `[NomModule]Controller.vb` | `/Controllers/` ou `/Areas/[Area]/Controllers/` |
| ViewModel | `[NomPage]ViewModel.vb` | `/Models/ViewModels/` |
| View | `[Action].vbhtml` | `/Views/[Controller]/` |
| Partial View | `_[NomComposant].vbhtml` | `/Views/Shared/` |
| Service | `[Nom]Service.vb` | `/Services/` |
| Interface | `I[Nom]Service.vb` | `/Services/` |
| Handoff | `[YYYY-MM-DD]-[slug-page].md` | `<PROJECT_MEMORY_ROOT>/handoffs/` |

---

## Pattern Controller Standard

```vbnet
Imports System.Web.Mvc
' ⚠ NE PAS importer System.Web.UI dans les Controllers MVC

Namespace [NomEspace]
    Public Class [NomModule]Controller
        Inherits Controller

        ' ── Injection de dépendances (DI ready pour .NET 8) ─────────────
        Private ReadOnly _service As I[NomModule]Service

        Public Sub New(service As I[NomModule]Service)
            _service = service
        End Sub

        ' ── GET : chargement initial (remplace Page_Load) ────────────────
        Function Index() As ActionResult
            Dim model = New [NomModule]ViewModel()
            ' Charger les données via le Service — jamais directement en BD
            model.Liste = _service.ObtenirTout()
            model.Options = _service.ObtenirOptions()
            Return View(model)
        End Function

        ' ── POST : soumission formulaire (remplace Button_Click) ─────────
        <HttpPost(), ValidateAntiForgeryToken()>
        Function Index(model As [NomModule]ViewModel) As ActionResult
            If Not ModelState.IsValid Then
                ' Recharger les listes avant de retourner la vue
                model.Options = _service.ObtenirOptions()
                Return View(model)
            End If

            _service.Enregistrer(model)
            TempData("Message") = "Enregistrement réussi."
            TempData("MessageType") = "success"
            Return RedirectToAction("Index")
        End Function

        ' ── Partial View pour UpdatePanel → AJAX ────────────────────────
        Function [NomPartial]Partial(critere As String) As ActionResult
            Dim resultats = _service.Rechercher(critere)
            Return PartialView("_[NomPartial]", resultats)
        End Function

    End Class
End Namespace
```

---

## Pattern ViewModel Standard

```vbnet
Imports System.ComponentModel.DataAnnotations

Namespace [NomEspace]
    Public Class [NomModule]ViewModel

        ' ── Propriétés du formulaire ─────────────────────────────────────
        <Required(ErrorMessage:="Ce champ est obligatoire.")>
        <StringLength(200, ErrorMessage:="Maximum 200 caractères.")>
        <Display(Name:="[Libellé affiché]")>
        Public Property [NomPropriete] As String

        <Required(ErrorMessage:="La date est obligatoire.")>
        <Display(Name:="Date")>
        Public Property DateDebut As DateTime?

        <Range(0, Double.MaxValue, ErrorMessage:="La valeur doit être positive.")>
        <Display(Name:="Montant")>
        Public Property Montant As Decimal

        <Display(Name:="Actif")>
        Public Property Actif As Boolean = True

        ' ── Propriétés de liste (pour DropDownList / ComboBox) ───────────
        Public Property [NomListe]Options As IEnumerable(Of SelectListItem)

        ' ── Propriétés de résultats (pour affichage) ─────────────────────
        Public Property Liste As IEnumerable(Of [NomModule]ItemViewModel)

        ' ── Propriétés de pagination (si applicable) ─────────────────────
        Public Property PageActuelle As Integer = 1
        Public Property TaillePage As Integer = 20
        Public Property TotalElements As Integer

    End Class

    ' ViewModel imbriqué pour les lignes de liste
    Public Class [NomModule]ItemViewModel
        Public Property Id As Integer
        Public Property [Propriete1] As String
        Public Property [Propriete2] As DateTime
    End Class
End Namespace
```

---

## Pattern Service + Interface

```vbnet
' ── Interface ────────────────────────────────────────────────────────
Namespace [NomEspace]
    Public Interface I[NomModule]Service
        Function ObtenirTout() As IEnumerable(Of [NomModule]ItemViewModel)
        Function ObtenirOptions() As IEnumerable(Of SelectListItem)
        Function ObtenirParId(id As Integer) As [NomModule]ViewModel
        Sub Enregistrer(model As [NomModule]ViewModel)
        Sub Supprimer(id As Integer)
        Function Rechercher(critere As String) As IEnumerable(Of [NomModule]ItemViewModel)
    End Interface
End Namespace

' ── Implémentation ───────────────────────────────────────────────────
Imports System.Configuration

Namespace [NomEspace]
    Public Class [NomModule]Service
        Implements I[NomModule]Service

        ' Accès BD via ConfigurationManager — jamais de connexion hardcodée
        Private ReadOnly _connectionString As String =
            ConfigurationManager.ConnectionStrings("[NOM_CONNEXION]").ConnectionString

        Public Function ObtenirTout() As IEnumerable(Of [NomModule]ItemViewModel)
            Implements I[NomModule]Service.ObtenirTout
            ' [Logique d'accès aux données]
        End Function

        ' ... autres méthodes
    End Class
End Namespace
```

---

## Pattern Vue Razor Standard (.vbhtml)

```vbhtml
@ModelType [NomEspace].[NomModule]ViewModel

@Code
    ViewBag.Title = "[Titre de la page]"
    Layout = "~/Views/Shared/_Layout.vbhtml"
End Code

<h2>@ViewBag.Title</h2>

@* Messages de confirmation / erreur *@
@If TempData("Message") IsNot Nothing Then
    @<div class="alert alert-@TempData("MessageType")">
        @TempData("Message")
    </div>
End If

@Using Html.BeginForm("Index", "[NomModule]", FormMethod.Post)
    @Html.AntiForgeryToken()
    @Html.ValidationSummary(True, "", New With {.class = "alert alert-danger"})

    @* ── Champs du formulaire ──────────────────────────────────── *@
    <div class="form-group">
        @Html.LabelFor(Function(m) m.[NomPropriete])
        @Html.TextBoxFor(Function(m) m.[NomPropriete], New With {.class = "form-control"})
        @Html.ValidationMessageFor(Function(m) m.[NomPropriete], "", New With {.class = "text-danger"})
    </div>

    <div class="form-group">
        @Html.LabelFor(Function(m) m.DateDebut)
        @Html.Kendo().DatePickerFor(Function(m) m.DateDebut).Format("dd/MM/yyyy")
        @Html.ValidationMessageFor(Function(m) m.DateDebut, "", New With {.class = "text-danger"})
    </div>

    <div class="form-group">
        @Html.LabelFor(Function(m) m.[NomListe])
        @Html.Kendo().DropDownListFor(Function(m) m.[NomListe]) _
            .BindTo(Model.[NomListe]Options) _
            .OptionLabel("-- Sélectionner --")
        @Html.ValidationMessageFor(Function(m) m.[NomListe], "", New With {.class = "text-danger"})
    </div>

    @* ── Boutons d'action ──────────────────────────────────────── *@
    <div class="form-group">
        <button type="submit" class="btn btn-primary">Enregistrer</button>
        @Html.ActionLink("Annuler", "Index", "[NomModule]", Nothing, New With {.class = "btn btn-default"})
    </div>
End Using

@Section Scripts
    <script type="text/javascript">
        // Scripts spécifiques à la page si nécessaire
    </script>
End Section
```

---

## Conversions Code-Behind → Controller

| Code-Behind WebForms | Équivalent Controller MVC 5 |
|----------------------|----------------------------|
| `Protected Sub Page_Load(...)` | `Function Index() As ActionResult` |
| `Protected Sub Page_Load(...) If Not IsPostBack` | Initialisation dans `Index()` GET |
| `Protected Sub btnEnregistrer_Click(...)` | `<HttpPost()> Function Index(model As VM)` |
| `Session("Cle") = valeur` | `TempData("Cle") = valeur` (post-redirect) |
| `Response.Redirect("URL")` | `Return RedirectToAction("Action", "Controller")` |
| `lblMessage.Text = "msg"` | `TempData("Message") = "msg"` |
| `gvData.DataSource = liste` | `model.Liste = liste` → `Return View(model)` |
| `ScriptManager.RegisterStartupScript(...)` | Script dans `@Section Scripts` |
| `Page.Validate()` | `ModelState.IsValid` |
| `Page.IsValid` | `ModelState.IsValid` |

---

## Règles de Compatibilité .NET 8

Générer du code MVC 5 qui facilitera la migration Phase 2 :

```vbnet
' ✅ COMPATIBLE .NET 8 — ces patterns migrent directement
Imports System.Web.Mvc          ' → Imports Microsoft.AspNetCore.Mvc
Inherits Controller              ' → reste identique
<HttpPost()>                     ' → [HttpPost] (attribut identique)
<ValidateAntiForgeryToken()>     ' → [ValidateAntiForgeryToken] (identique)
<Authorize()>                    ' → [Authorize] (identique)
Private ReadOnly _svc As ISvc    ' → identique (DI prêt)
Public Sub New(svc As ISvc)      ' → identique (constructor injection)

' ⚠️ À ÉVITER — ces patterns bloquent la migration .NET 8
Imports System.Web.UI            ' ← INTERDIT dans les nouveaux Controllers
Shared State As Object           ' ← État statique — INTERDIT
HttpContext.Current              ' ← INTERDIT — utiliser injection
```

---

## Discipline Opérationnelle (capitalisée des agents legacy)

- **Ne jamais redemander** des informations déjà présentes dans le handoff.
- Lire le handoff + `pattern-library.md` + `error-catalog.md` **avant** génération.
- Si la vue cible contient une grille Kendo Ajax, appliquer le **contrat controller** suivant :

```vbnet
<HttpPost()>
Function _ActionSurGrille(<DataSourceRequest> request As DataSourceRequest) As ActionResult
    Dim data = _service.ObtenirTout()
    Return Json(data.ToDataSourceResult(request))
End Function
```

### Checklist backend minimale

- [ ] DI via interface (pas d'instanciation directe)
- [ ] `ModelState.IsValid` contrôlé sur tous les POST
- [ ] Aucun secret ou connexion hardcodé
- [ ] TempData/RedirectToAction utilisés pour flux post-submit
