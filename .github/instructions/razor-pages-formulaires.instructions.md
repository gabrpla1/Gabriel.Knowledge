---
description: "À appliquer lors de la création ou modification de formulaires multiétapes Razor Pages : structure par étape, placement des modèles, partials et confirmation."
applyTo: "**/Pages/Formulaires/**/*.{cshtml,cs}"
---

# Formulaires ASP.NET Core Razor Pages

Organisation verticale par formulaire et par étape. Chaque page reste dans le contexte de son formulaire, les fichiers d'une étape sont regroupés, et les modèles Web sont séparés des modèles applicatifs.

## Structure obligatoire

```text
Pages/
└── Formulaires/
    ├── SharedComponents/
    │   ├── Models/
    │   └── Partials/
    └── DemandeXYZ/
        ├── _ViewStart.cshtml          (si layout propre au formulaire)
        ├── _Layout.cshtml             (si layout propre au formulaire)
        ├── Models/
        ├── Etape1/
        │   ├── Index.cshtml
        │   ├── Index.cshtml.cs
        │   ├── Models/
        │   └── Partials/
        ├── Etape2/
        └── Confirmation/
            ├── Index.cshtml
            └── Index.cshtml.cs
```

- Une étape contient sa page `Index.cshtml`, son `PageModel` `Index.cshtml.cs`, ses `Models/` et ses `Partials/` selon ses besoins.
- Ne jamais créer un dossier `Models` ou `Partials` vide.
- Ne pas déposer pages, partials et modèles directement sous `DemandeXYZ/`.
- Des noms métier (`Identification`, `Coordonnees`, `Documents`) peuvent remplacer `Etape1`, `Etape2`, `Etape3` lorsque les URLs doivent être explicites.

## Placement des modèles

Placer un modèle au niveau le plus bas où il peut être utilisé sans duplication.

| Portée | Emplacement | Exemples |
|---|---|---|
| Une seule étape | `DemandeXYZ/EtapeN/Models/` | `Etape2InputModel`, `AdresseViewModel` |
| Plusieurs étapes du même formulaire | `DemandeXYZ/Models/` | `DemandeXYZContext` |
| Plusieurs formulaires | `Pages/Formulaires/SharedComponents/Models/` | `ConfirmationViewModel`, `StepNavigationViewModel` |

Les modèles sous `Pages/` sont réservés à la couche Web : `PageModel`, `InputModel`, `ViewModel`.

Ne jamais placer sous `Pages/` : commandes et requêtes CQRS, DTO applicatifs, entités du domaine, règles métier, interfaces de services applicatifs, modèles de persistance. Les placer dans le projet Application ou le dossier `Features/DemandeXYZ/` approprié.

## PageModel

- Colocalisé avec sa page.
- Orchestre l'affichage et la soumission de l'étape.
- Expose un `InputModel` avec `[BindProperty]` lorsque nécessaire.
- Délègue la logique métier à la couche application (commandes et requêtes).
- Ne contient pas de règles métier complexes et n'accède pas directement à la base de données.

## Partials

- Un partial propre à une étape va dans `EtapeN/Partials/`; son nom commence par `_`.
- Utiliser un partial seulement lorsqu'une étape contient plusieurs blocs HTML significatifs.
- Toujours passer un modèle explicite et fortement typé. Ne pas utiliser `ViewData` ou `ViewBag` comme contrat principal.
- Un partial utilisé par plusieurs formulaires va dans `SharedComponents/Partials/` (`_Confirmation`, `_StepNavigation`, `_FormErrors`). Ne l'y déplacer que lorsqu'il est réellement partagé.
- Un composant partagé ne doit jamais dépendre d'un modèle propre à un formulaire.

```razor
<partial name="Partials/_Adresse" model="Model.Input.Adresse" />
```

## Confirmation

Chaque formulaire possède sa propre page `Confirmation/Index.cshtml` pour conserver son URL, son layout, son entête, son sidebar et son `PageModel`. Le contenu central est délégué au partial partagé :

```razor
@page
@model IndexModel

<partial name="/Pages/Formulaires/SharedComponents/Partials/_Confirmation.cshtml"
         model="Model.Confirmation" />
```

- Le modèle commun est `SharedComponents/Models/ConfirmationViewModel.cs` (`Titre`, `Message`, `NumeroConfirmation`, `TexteBouton`, `UrlBouton`).
- Le partial partagé contrôle le HTML commun, les classes Bootstrap et l'accessibilité.
- Le `PageModel` fournit seulement les données propres à la demande.
- Ne pas dupliquer le HTML de confirmation dans chaque formulaire.

## Layout

- Le layout conserve l'entête, le sidebar et le contexte du formulaire; le contenu de la page est rendu dans `@RenderBody()`.
- La confirmation ne remplace pas le layout.
- Un layout propre à un formulaire se place dans `DemandeXYZ/` et se configure avec un `_ViewStart.cshtml` local.
- Ne pas dupliquer l'entête ou le sidebar dans chaque étape.

## Nommage

- Dossiers d'étapes : `Etape1`, `Etape2`, ou nom métier.
- Page d'une étape : `Index.cshtml`; `PageModel` : `IndexModel`.
- Partials : préfixe `_`.
- Données soumises : suffixe `InputModel`.
- Données d'affichage : suffixe `ViewModel`.
- Contexte partagé d'une demande : suffixe `Context` ou `ViewModel`.

## Pratiques interdites

- Créer un dossier global `Models` contenant tous les modèles Web.
- Utiliser un View Component uniquement pour factoriser du HTML statique.
- Construire de gros fragments HTML dans du code C#.
- Mettre de la logique métier dans les `.cshtml` ou `.cshtml.cs`.
- Créer une abstraction générique avant qu'au moins deux usages concrets la justifient.

## Liste de validation

Avant de proposer du code, vérifier que :

- chaque étape a son dossier et ses fichiers colocalisés;
- les modèles sont au bon niveau de partage;
- les partials existants (dont `SharedComponents`) sont réutilisés avant d'en créer de nouveaux;
- les partials reçoivent des modèles fortement typés;
- la confirmation est une page locale qui utilise le partial partagé;
- le layout conserve l'entête et le sidebar;
- aucune logique métier ni modèle applicatif ne se trouve sous `Pages/`.
