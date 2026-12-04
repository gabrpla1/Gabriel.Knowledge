---
name: telerik-to-kendo
description: >
  Mapping complet Telerik UI for ASP.NET AJAX → Kendo UI MVC Extensions pour Razor VB.NET.
  Utiliser cette skill dès qu'un fichier .aspx contient des contrôles Telerik,
  ou quand une vue Razor doit remplacer un contrôle Telerik existant.
  Déclencher sur : telerik:RadGrid, telerik:RadDatePicker, telerik:RadComboBox,
  RadNumericTextBox, RadUpload, RadEditor, RadTabStrip, RadTreeView, RadWindow,
  RadAjaxPanel, ScriptManager, UpdatePanel, ObjectDataSource avec Telerik.
license: MIT — Usage interne AMF
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `implementation`.
- Compatibilité : Telerik UI for ASP.NET AJAX vers Kendo UI MVC pour Razor
    VB.NET, avec coexistence legacy pendant la migration.
- Activer lorsqu'un contrôle Telerik AJAX doit être mappé vers Kendo UI MVC.
- Pour une investigation strictement en lecture seule, appliquer les garde-fous
    globaux sans routage préalable. Pour toute écriture ou lecture mémoire,
    valider `project-memory-routing` et lire seulement les éléments ciblés.
    Ne pas activer pour une tâche de gouvernance.

# Skill : Mapping Telerik AJAX → Kendo UI

## Contexte

Migration de Telerik UI for ASP.NET AJAX vers Telerik MVC Extensions (Kendo UI)
dans les vues Razor `.vbhtml`. Le fichier `.aspx` original reste intact et continue
de fonctionner pendant la migration (coexistence Phase 1).

**Règle fondamentale :** Les contrôles Telerik AJAX restent dans les `.aspx` existants.
Les nouvelles vues Razor utilisent exclusivement Kendo UI via `Html.Kendo()` helpers.

---

## Table de Mapping Complète

| Contrôle Telerik AJAX | Kendo UI Helper (VB.NET Razor) | Complexité |
|----------------------|-------------------------------|-----------|
| `RadGrid` | `Html.Kendo().Grid(Of T)()` | ⚠️ Élevée |
| `RadDatePicker` | `Html.Kendo().DatePicker()` | ✅ Simple |
| `RadDateTimePicker` | `Html.Kendo().DateTimePicker()` | ✅ Simple |
| `RadTimePicker` | `Html.Kendo().TimePicker()` | ✅ Simple |
| `RadComboBox` | `Html.Kendo().ComboBox()` | ✅ Moyenne |
| `RadDropDownList` | `Html.Kendo().DropDownList()` | ✅ Simple |
| `RadListBox` | `Html.Kendo().ListBox()` | ✅ Simple |
| `RadNumericTextBox` | `Html.Kendo().NumericTextBox()` | ✅ Simple |
| `RadMaskedTextBox` | `Html.Kendo().MaskedTextBox()` | ✅ Simple |
| `RadTextBox` | `Html.TextBoxFor()` | ✅ Simple |
| `RadButton` | `Html.Kendo().Button()` ou `<button>` | ✅ Simple |
| `RadCheckBox` | `Html.CheckBoxFor()` | ✅ Simple |
| `RadRadioButtonList` | `Html.Kendo().RadioGroup()` | ✅ Moyenne |
| `RadTabStrip` | `Html.Kendo().TabStrip()` | ✅ Moyenne |
| `RadPanelBar` | `Html.Kendo().PanelBar()` | ✅ Moyenne |
| `RadMenu` | `Html.Kendo().Menu()` | ✅ Simple |
| `RadTreeView` | `Html.Kendo().TreeView()` | ⚠️ Moyenne |
| `RadSplitter` | `Html.Kendo().Splitter()` | ✅ Simple |
| `RadUpload` / `RadAsyncUpload` | `Html.Kendo().Upload()` | ✅ Moyenne |
| `RadEditor` | `Html.Kendo().Editor()` | ✅ Moyenne |
| `RadWindow` | `Html.Kendo().Window()` | ✅ Moyenne |
| `RadNotification` | `Html.Kendo().Notification()` | ✅ Simple |
| `RadTooltip` | `Html.Kendo().Tooltip()` | ✅ Simple |
| `RadScheduler` | `Html.Kendo().Scheduler(Of T)()` | ⚠️ Élevée |
| `RadCalendar` | `Html.Kendo().Calendar()` | ✅ Simple |
| `RadChart` / `RadHtmlChart` | `Html.Kendo().Chart(Of T)()` | ⚠️ Élevée |
| `RadGauge` | `Html.Kendo().LinearGauge()` | ✅ Moyenne |
| `RadMap` | `Html.Kendo().Map()` | ✅ Moyenne |
| `RadAjaxPanel` / `UpdatePanel` | jQuery AJAX + Partial View | ⚠️ Refactoring |
| `RadAjaxManager` | `$.ajax()` / `fetch()` | ⚠️ Refactoring |
| `ScriptManager` | `BundleConfig.vb` | ✅ Suppression |
| `ObjectDataSource` | Action Controller retournant JSON | ⚠️ Refactoring |

---

## Patterns de Conversion Détaillés

### RadGrid → Kendo Grid (AJAX Binding)

**AVANT (ASPX) :**
```aspx
<telerik:RadGrid ID="grdDonnees" runat="server"
    AllowPaging="True" PageSize="20"
    AllowSorting="True" AllowFilteringByColumn="True"
    DataSourceID="dsSource">
  <MasterTableView AutoGenerateColumns="False">
    <Columns>
      <telerik:GridBoundColumn DataField="Id" HeaderText="ID" SortExpression="Id"/>
      <telerik:GridBoundColumn DataField="Nom" HeaderText="Nom" SortExpression="Nom"/>
      <telerik:GridDateTimeColumn DataField="DateCreation" HeaderText="Date"
          DataFormatString="{0:dd/MM/yyyy}"/>
      <telerik:GridButtonColumn CommandName="Edit" Text="Modifier"/>
    </Columns>
  </MasterTableView>
</telerik:RadGrid>
```

**APRÈS (Razor .vbhtml — AJAX Binding) :**
```vbhtml
@(Html.Kendo().Grid(Of [NomViewModel])() _
    .Name("grdDonnees") _
    .Columns(Sub(cols)
        cols.Bound(Function(m) m.Id).Title("ID").Width(80)
        cols.Bound(Function(m) m.Nom).Title("Nom")
        cols.Bound(Function(m) m.DateCreation).Title("Date").Format("{0:dd/MM/yyyy}").Width(120)
        cols.Command(Sub(cmd) cmd.Edit()).Title("Actions").Width(100)
    End Sub) _
    .Pageable(Sub(p) p.PageSizes({10, 20, 50})) _
    .PageSize(20) _
    .Sortable() _
    .Filterable() _
    .DataSource(Sub(ds)
        ds.Ajax() _
            .Model(Sub(m) m.Id(Function(x) x.Id)) _
            .Read(Sub(r) r.Action("ObtenirDonnees", "[NomController]")) _
            .PageSize(20)
    End Sub)
)
```

**Action Controller requise :**
```vbnet
<HttpPost>
Function ObtenirDonnees(<DataSourceRequest> request As DataSourceRequest) As ActionResult
    Dim donnees = _service.ObtenirTout()
    Return Json(donnees.ToDataSourceResult(request))
End Function
```

---

### RadDatePicker → Kendo DatePicker

**AVANT (ASPX) :**
```aspx
<telerik:RadDatePicker ID="dpDateDebut" runat="server"
    MinDate="01/01/2000" DateInput-DateFormat="dd/MM/yyyy"/>
```

**APRÈS (Razor .vbhtml) :**
```vbhtml
@Html.Kendo().DatePickerFor(Function(m) m.DateDebut) _
    .Min(New DateTime(2000, 1, 1)) _
    .Format("dd/MM/yyyy") _
    .HtmlAttributes(New With {.class = "form-control"})
```

---

### RadComboBox → Kendo ComboBox

**AVANT (ASPX) :**
```aspx
<telerik:RadComboBox ID="cboStatut" runat="server"
    DataSourceID="dsStatuts"
    DataTextField="Libelle" DataValueField="Code"
    EmptyMessage="Sélectionner un statut..."/>
```

**APRÈS (Razor .vbhtml — liste depuis ViewModel) :**
```vbhtml
@Html.Kendo().ComboBoxFor(Function(m) m.StatutCode) _
    .DataTextField("Libelle") _
    .DataValueField("Code") _
    .Placeholder("Sélectionner un statut...") _
    .BindTo(Model.StatutsOptions)
```

**Propriété ViewModel requise :**
```vbnet
Public Property StatutsOptions As IEnumerable(Of SelectListItem)
```

---

### RadNumericTextBox → Kendo NumericTextBox

```vbhtml
@Html.Kendo().NumericTextBoxFor(Function(m) m.Montant) _
    .Format("N2") _
    .Min(0) _
    .Decimals(2) _
    .HtmlAttributes(New With {.class = "form-control"})
```

---

### RadUpload → Kendo Upload

```vbhtml
@Html.Kendo().Upload() _
    .Name("fichiers") _
    .Multiple(False) _
    .Async(Sub(a)
        a.Save("TelechargerFichier", "[NomController]")
        a.Remove("SupprimerFichier", "[NomController]")
        a.AutoUpload(True)
    End Sub) _
    .Validation(Sub(v)
        v.AllowedExtensions({"pdf", "xlsx", "docx"})
        v.MaxFileSize(10485760) ' 10 MB
    End Sub)
```

---

### UpdatePanel / RadAjaxPanel → Partial View + jQuery AJAX

**AVANT (ASPX) :**
```aspx
<asp:UpdatePanel ID="upResultats" runat="server">
  <ContentTemplate>
    <asp:GridView ID="gvResultats" runat="server" .../>
  </ContentTemplate>
  <Triggers>
    <asp:AsyncPostBackTrigger ControlID="btnRechercher"/>
  </Triggers>
</asp:UpdatePanel>
```

**APRÈS — 3 éléments nécessaires :**

**1. Partial View `_Resultats.vbhtml` :**
```vbhtml
@ModelType IEnumerable(Of [Nom]ViewModel)
@(Html.Kendo().Grid(Of [Nom]ViewModel)(Model) _
    .Name("grdResultats") _
    .Columns(Sub(c) ...)
)
```

**2. Dans la vue principale :**
```vbhtml
<button id="btnRechercher" class="btn btn-primary">Rechercher</button>
<div id="resultats-container">
    @Html.Partial("_Resultats", Model.Resultats)
</div>

@Section Scripts
<script>
    $("#btnRechercher").click(function() {
        $.ajax({
            url: "@Url.Action("RechercherPartial", "[NomController]")",
            data: { critere: $("#Critere").val() },
            success: function(html) {
                $("#resultats-container").html(html);
            }
        });
    });
</script>
End Section
```

**3. Action Controller :**
```vbnet
Function RechercherPartial(critere As String) As ActionResult
    Dim resultats = _service.Rechercher(critere)
    Return PartialView("_Resultats", resultats)
End Function
```

---

### ScriptManager → Suppression (BundleConfig gère tout)

Le `ScriptManager` n'est pas nécessaire dans les vues MVC 5.
Les scripts Kendo UI sont inclus via `BundleConfig.vb` et le layout `_Layout.vbhtml`.

**AVANT (ASPX) :**
```aspx
<asp:ScriptManager ID="sm1" runat="server">
    <Scripts>
        <asp:ScriptReference Path="~/Scripts/jquery-3.x.js"/>
        <asp:ScriptReference Path="~/Scripts/kendo/kendo.all.min.js"/>
    </Scripts>
</asp:ScriptManager>
```

**APRÈS :** Ne rien ajouter dans la vue Razor.
Vérifier que `_Layout.vbhtml` inclut les bundles :
```vbhtml
@Scripts.Render("~/bundles/jquery")
@Scripts.Render("~/bundles/kendo")
```

---

## Règle de Compatibilité .NET 8

Les helpers `Html.Kendo()` générés pour MVC 5 sont **identiques** dans Kendo UI for ASP.NET Core.
La migration Phase 2 → Phase 3 ne nécessite pas de réécriture des vues Kendo.
Seul le namespace du package NuGet change :
- Phase 1 : `Telerik.UI.for.AspNet.Mvc5`
- Phase 2 : `Telerik.UI.for.AspNet.Core`

---

## Retours d'Expérience Legacy (à appliquer systématiquement)

Ces garde-fous proviennent des migrations déjà réalisées (agents legacy) et doivent
être appliqués sur toute nouvelle conversion Top8 :

- **ERR-011** : `PageSizes` en VB.NET doit utiliser `New Integer() {10, 20, 50}`.
- **ERR-012** : sur layout legacy, charger explicitement les assets Kendo avant init.
- **ERR-013** : endpoint Kendo Ajax en `POST` côté controller.
- **ERR-014** : `onKendoGridError(e)` doit transmettre `e.xhr`.
- **ERR-016** : éviter l'ambiguïté `GridSortMode` en double stack Telerik/Kendo.
- **ERR-017** : éviter `.OrderBy(...)` dans `Sortable(...)` Kendo VB.
- **ERR-018** : définir `DataSource.Model.Id(...)` si sélection/état de ligne.
- **ERR-020/024** : respecter l'ordre de chargement scripts et handlers JS.

### Vérification minimale avant livraison

- [ ] Plus aucun `data('tGrid')` dans la vue migrée (utiliser `data('kendoGrid')`)
- [ ] Aucun template Telerik `<#= ... #>` (utiliser syntaxe Kendo `#= ... #`)
- [ ] Aucune classe CSS `.t-*` résiduelle pour les composants migrés
- [ ] Action Ajax controller compilable avec `DataSourceRequest` + `ToDataSourceResult`
