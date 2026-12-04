---
name: dotnet8-migration
description: >
  Patterns de compatibilité et de migration vers .NET 8 en VB.NET.
  Utiliser cette skill pour préparer ou exécuter la migration Phase 2 (.NET 8).
  Déclencher sur : Program.vb, .csproj SDK-style, IConfiguration, DI container,
  AddDbContext, EF Core, builder.Services, WebApplication.CreateBuilder,
  System.Web à remplacer, async/await .NET 8, middleware pipeline.
license: MIT — Usage interne AMF
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `architecture` pour
    cadrage, `implementation` pour une migration effective.
- Compatibilité : .NET Framework 4.x/MVC 5 VB.NET vers .NET 8 VB.NET.
- Activer seulement pour une compatibilité ou migration .NET 8 en VB.NET.
- Pour une investigation strictement en lecture seule, appliquer les garde-fous
    globaux sans routage préalable. Pour toute écriture ou lecture mémoire,
    valider `project-memory-routing` et lire seulement les décisions et patterns
    ciblés. Ne pas activer pour une tâche de gouvernance.

# Skill : Migration .NET 8 — Patterns VB.NET

## Contexte

Phase 2 du projet de migration AMF : passage de .NET Framework 4.x (MVC 5)
vers .NET 8, en conservant VB.NET. Les Controllers et ViewModels générés en Phase 1
sont déjà préparés pour cette migration (pas de System.Web, DI ready, async ready).

---

## Changements Principaux MVC 5 → .NET 8 VB.NET

| Élément | MVC 5 (.NET Framework) | .NET 8 VB.NET |
|---------|----------------------|---------------|
| Fichier projet | `packages.config` + `.csproj` classique | SDK-style `.csproj` |
| Point d'entrée | `Global.asax.vb` | `Program.vb` |
| DI Container | Ninject / Unity (optionnel) | `Microsoft.Extensions.DependencyInjection` (natif) |
| Configuration | `ConfigurationManager` | `IConfiguration` (injection) |
| Controller base | `System.Web.Mvc.Controller` | `Microsoft.AspNetCore.Mvc.Controller` |
| Routing | `RouteConfig.vb` + `MapRoute` | `MapControllerRoute` dans `Program.vb` |
| Bundling | `System.Web.Optimization` | LibMan ou assets natifs |
| HttpContext | `HttpContext.Current` | `IHttpContextAccessor` (injection) |
| Session | `Session["cle"]` | `ISession` via injection |
| Logging | Log4Net / NLog | `Microsoft.Extensions.Logging` |

---

## Pattern .csproj SDK-Style .NET 8

```xml
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <RootNamespace>[NomApplication]</RootNamespace>
    <AssemblyName>[NomApplication]</AssemblyName>
    <Nullable>enable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <!-- VB.NET ne supporte pas ImplicitUsings — laisser disable -->
  </PropertyGroup>

  <ItemGroup>
    <!-- Kendo UI for ASP.NET Core (mêmes helpers qu'en MVC 5) -->
    <PackageReference Include="Telerik.UI.for.AspNet.Core" Version="[VERSION]" />
    <!-- EF Core -->
    <PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="8.*" />
    <PackageReference Include="Microsoft.EntityFrameworkCore.Design" Version="8.*">
      <PrivateAssets>all</PrivateAssets>
    </PackageReference>
    <!-- Azure Identity (Key Vault, Managed Identity) -->
    <PackageReference Include="Azure.Identity" Version="1.*" />
    <PackageReference Include="Azure.Extensions.AspNetCore.Configuration.Secrets" Version="1.*" />
  </ItemGroup>
</Project>
```

---

## Pattern Program.vb (.NET 8 Host Builder — VB.NET)

```vbnet
Imports Microsoft.AspNetCore.Builder
Imports Microsoft.Extensions.DependencyInjection
Imports Microsoft.Extensions.Hosting
Imports Microsoft.Extensions.Configuration
Imports Microsoft.EntityFrameworkCore
Imports Kendo.Mvc.Extensions
Imports Azure.Identity

' ── Configuration de base ────────────────────────────────────────────
Dim builder = WebApplication.CreateBuilder(args)

' ── Secrets : ne jamais hardcoder — lire depuis la configuration ─────
' Développement : User Secrets (dotnet user-secrets)
' Production    : Azure Key Vault
If builder.Environment.IsProduction() Then
    builder.Configuration.AddAzureKeyVault(
        New Uri($"https://{builder.Configuration("KeyVaultName")}.vault.azure.net/"),
        New DefaultAzureCredential()
    )
End If

' ── Services ─────────────────────────────────────────────────────────
builder.Services.AddControllersWithViews()
builder.Services.AddKendo()

' Base de données via IConfiguration — jamais de chaîne hardcodée
builder.Services.AddDbContext(Of AppDbContext)(Function(options)
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("[NOM_CONNEXION]"),
        Sub(sql) sql.CommandTimeout(30)
    )
End Function)

' Enregistrement des Services de l'application (DI)
' Ajouter une ligne par Service extrait par ServiceLayerAgent
builder.Services.AddScoped(Of I[Nom]Service, [Nom]Service)()
' builder.Services.AddScoped(Of I[Autre]Service, [Autre]Service)()

' Session (si nécessaire pour migration legacy)
builder.Services.AddDistributedMemoryCache()
builder.Services.AddSession(Sub(options)
    options.IdleTimeout = TimeSpan.FromMinutes(30)
    options.Cookie.HttpOnly = True
    options.Cookie.IsEssential = True
End Sub)

' ── Pipeline ─────────────────────────────────────────────────────────
Dim app = builder.Build()

If Not app.Environment.IsDevelopment() Then
    app.UseExceptionHandler("/Home/Error")
    app.UseHsts()
End If

app.UseHttpsRedirection()
app.UseStaticFiles()
app.UseRouting()
app.UseSession()            ' Si migration Session legacy
app.UseAuthentication()
app.UseAuthorization()

app.MapControllerRoute(
    name:="default",
    pattern:="{controller=Home}/{action=Index}/{id?}")

app.Run()
```

---

## Migration Namespace Controller (MVC 5 → .NET 8)

Changement unique dans chaque `Controller.vb` :

```vbnet
' AVANT (MVC 5) :
Imports System.Web.Mvc

' APRÈS (.NET 8) :
Imports Microsoft.AspNetCore.Mvc

' Le reste du Controller reste IDENTIQUE si Phase 1 a été bien faite :
' - Inherits Controller          ✅ identique
' - <HttpPost()>                 ✅ identique
' - <ValidateAntiForgeryToken()> ✅ identique
' - <Authorize()>                ✅ identique
' - Constructor injection        ✅ identique
' - Return View(model)           ✅ identique
' - TempData("Message")          ✅ identique
```

---

## Migration IConfiguration (web.config → appsettings.json)

```vbnet
' AVANT (MVC 5 — ConfigurationManager) :
Imports System.Configuration

Dim conn = ConfigurationManager.ConnectionStrings("[NOM_CONNEXION]").ConnectionString
Dim cle  = ConfigurationManager.AppSettings("[NOM_CLE]")

' APRÈS (.NET 8 — IConfiguration injectée) :
Imports Microsoft.Extensions.Configuration

Public Class [Nom]Service
    Private ReadOnly _config As IConfiguration

    Public Sub New(configuration As IConfiguration)
        _config = configuration
    End Sub

    Private Function GetConn() As String
        Return _config.GetConnectionString("[NOM_CONNEXION]")
    End Function

    Private Function GetCle() As String
        Return _config("[Section]:[NOM_CLE]")
    End Function
End Class
```

---

## Pattern EF Core DbContext (VB.NET .NET 8)

```vbnet
Imports Microsoft.EntityFrameworkCore

Public Class AppDbContext
    Inherits DbContext

    Public Sub New(options As DbContextOptions(Of AppDbContext))
        MyBase.New(options)
    End Sub

    ' Un DbSet par entité
    Public Property [Entites] As DbSet(Of [Entite])

    Protected Overrides Sub OnModelCreating(modelBuilder As ModelBuilder)
        MyBase.OnModelCreating(modelBuilder)
        ' Configuration Fluent API — jamais de secrets ici
        modelBuilder.Entity(Of [Entite])(Sub(e)
            e.HasKey(Function(x) x.Id)
            e.Property(Function(x) x.Nom).HasMaxLength(200).IsRequired()
        End Sub)
    End Sub
End Class
```

---

## Incompatibilités à Détecter et Corriger

```vbnet
' ── BLOQUANT : System.Web résiduel ───────────────────────────────────
' ❌ AVANT :
Imports System.Web                  ' → Supprimer
Imports System.Web.UI               ' → Supprimer
Dim ctx = HttpContext.Current       ' → Injecter IHttpContextAccessor

' ── BLOQUANT : État statique ─────────────────────────────────────────
' ❌ AVANT :
Shared _cache As Dictionary(Of String, Object)  ' → Injecter IMemoryCache

' ── BLOQUANT : Thread.Sleep ──────────────────────────────────────────
' ❌ AVANT :
Thread.Sleep(1000)                  ' → Await Task.Delay(1000)

' ── BLOQUANT : .Result sur Task ──────────────────────────────────────
' ❌ AVANT :
Dim result = _service.GetAsync().Result  ' → Dim result = Await _service.GetAsync()

' ── AVERTISSEMENT : ConfigurationManager ─────────────────────────────
' ⚠️ AVANT :
ConfigurationManager.AppSettings("cle")  ' → _config["Section:cle"]

' ── AVERTISSEMENT : FormsAuthentication ─────────────────────────────
' ⚠️ Remplacer par ASP.NET Core Identity ou politique personnalisée
```

---

## Commandes EF Core (Package Manager Console ou Terminal)

```bash
# Créer la migration initiale
dotnet ef migrations add InitialCreate

# Appliquer les migrations
dotnet ef database update

# Ces commandes lisent appsettings.json automatiquement
# Elles ne nécessitent pas que la chaîne soit dans le code
```

---

## Triage de Validation .NET 8 (hérité des diagnostics legacy)

Pour chaque erreur/warning, classifier et traiter dans cet ordre :

1. `SYSTEM.WEB` résiduel (bloquant)
2. état statique (`Shared`) en web request (bloquant)
3. anti-pattern async (`.Result`, `.Wait`, `Thread.Sleep`) (bloquant)
4. configuration legacy (`ConfigurationManager`, `WebConfigurationManager`) (warning)
5. auth legacy (`FormsAuthentication`, Membership) (warning)

### Checklist de clôture

- [ ] Catégorie et sévérité documentées pour chaque problème
- [ ] Correctif compilable proposé
- [ ] `error-catalog.md` enrichi si nouveau cas
- [ ] `pattern-library.md` enrichi si pattern réutilisable
