# Guide développeur — Redis et gestion de session du Portail Anonyme

**Date de rédaction :** 2026-11-17  
**Public cible :** développeurs Web du Portail Anonyme Phase02  
**Périmètre :** usage de Redis pour le cache distribué, session ASP.NET Core et vérifications de disponibilité.

## 1. Objectif et règles de choix

Le portail utilise Redis pour des besoins distincts. Il faut choisir le mécanisme selon la durée de vie et le partage attendus :

| Besoin | Mécanisme | Exemple d’usage |
| --- | --- | --- |
| État temporaire propre à un navigateur pendant un parcours | Session ASP.NET Core (`ISession`) | Progression d’un formulaire multi-étapes |
| Donnée réutilisable par plusieurs requêtes ou visiteurs | Cache distribué MISA (`IMisaDistributedCache`) | Catalogue ou donnée de référence avec durée d’expiration |
| Clés de protection des cookies entre instances Web | Data Protection avec un trousseau partagé et persistant | Déploiement derrière plusieurs instances Web |

Le cache n’est jamais la source de vérité métier. Une donnée absente ou expirée du cache doit pouvoir être relue depuis sa source de référence. La session ne doit pas servir à partager l’état entre plusieurs applications distinctes, notamment entre Web et API.

## 2. Vue d’ensemble

```mermaid
flowchart LR
    Browser["Navigateur<br/>cookie de session"] --> Web["Portail Anonyme Web"]
    Web --> Session["Session ASP.NET Core<br/>ISession"]
    Session --> Distributed["Cache distribué ASP.NET Core<br/>IDistributedCache"]
    App["Services Web<br/>IMisaDistributedCache"] --> MisaCache["Abstraction de cache MISA"]
    MisaCache --> Redis[("Redis")]
    Distributed --> Redis
    Ready["Contrôle readiness<br/>ping Redis"] --> Redis
    Protection["Trousseau Data Protection partagé<br/>à configurer et valider"] -.-> Redis
```

La session Web et le cache applicatif peuvent utiliser la même infrastructure Redis, mais ils ont des responsabilités, des clés et des durées de vie différentes. Le cookie du navigateur sert à retrouver la session côté serveur; il ne faut pas y placer l’état métier du formulaire.

## 3. État de l’implémentation

Les statuts suivants reflètent les éléments vérifiés pour ce guide :

| Capacité | Statut | Conséquence pour les développeurs |
| --- | --- | --- |
| Enregistrement du cache Redis MISA dans l’infrastructure du portail | En place | Utiliser l’abstraction MISA pour le cache applicatif plutôt que créer une connexion Redis ad hoc. |
| Session ASP.NET Core dans l’application Web | En place | Le pipeline appelle `UseSession()` et la session est configurée dans le démarrage de l’application. |
| Essai manuel de session | En place, réservé aux environnements de développement et de test | Il vérifie la lecture et l’écriture d’une valeur simple; ce n’est pas encore le stockage d’un état de demande. |
| Essai du cache distribué | En place, réservé aux environnements de développement et `Unitaire` | Il permet d’observer un miss puis un hit dans Redis. |
| Cache-aside d’un catalogue métier | À raccorder au premier besoin réel | Aucun chargement métier de catalogue n’est établi par les essais techniques actuels. |
| État du wizard de demande en session | À implémenter | Ne pas supposer que les formulaires métier sont déjà conservés par la session. |
| Trousseau Data Protection partagé dans Redis | À valider | La configuration correspondante observée dans le démarrage est commentée; vérifier le stockage effectif avant un déploiement multi-instance. |

## 4. Configuration et démarrage

### 4.1 Enregistrement des services

L’infrastructure du portail enregistre le cache MISA, ses options et le fournisseur Redis. Le Web configure ensuite la session ASP.NET Core. Le middleware de session doit être présent dans le pipeline après le routage et avant l’exécution des pages/endpoints qui utilisent `HttpContext.Session`.

Ordre fonctionnel attendu :

1. enregistrer les services de cache et de session;
2. construire l’application;
3. appliquer le routage;
4. appliquer `UseSession()`;
5. exécuter autorisation et endpoints.

Ne pas créer un `ConnectionMultiplexer` par requête et ne pas contourner les extensions MISA pour ouvrir une deuxième connexion Redis sans décision d’architecture.

### 4.2 Paramètres d’environnement

Les noms de paramètres actuellement documentés par le projet comprennent :

| Paramètre | Rôle |
| --- | --- |
| `MISA_Redis__HostAndPort` | Adresse et port fournis par la configuration de l’environnement |
| `MISA_Redis__EnableSsl` | Active ou non TLS selon l’environnement Redis |
| `MISA_Redis__InstanceName` | Préfixe stable et propre à l’application pour les clés concernées |
| `MISA_Redis__Password` | Secret Redis lorsqu’il est fourni par le mécanisme de configuration autorisé |
| `MISA_Redis__KeyVaultKey` | Nom logique du secret dans le coffre, jamais sa valeur |
| `KEY_VAULT_NAME` | Identifiant de configuration du coffre utilisé par l’environnement |
| `Session__IdleTimeout` | Durée d’inactivité maximale de la session, au format `hh:mm:ss` |
| `MISA_CACHE__SlidingExpiration` | Expiration glissante du cache MISA, en secondes |
| `MISA_CACHE__AbsoluteExpiration` | Expiration absolue du cache MISA, en secondes |

La session utilise actuellement une expiration d’inactivité de 20 minutes par défaut; la valeur peut être surchargée par `Session__IdleTimeout`. Les options globales du cache MISA ont des valeurs locales de développement, mais chaque application doit choisir ses durées selon la donnée mise en cache.

**Sécurité de configuration :**

- Ne jamais inscrire un mot de passe, une clé ou une chaîne de connexion réelle dans le code, la documentation, les paramètres versionnés, un ticket ou une conversation.
- Fournir les valeurs par le mécanisme d’environnement autorisé, par exemple le coffre de secrets ou les variables d’environnement protégées.
- Ne pas journaliser les valeurs de configuration, les chaînes de connexion ou le contenu de session.
- Utiliser TLS pour les connexions Redis des environnements partagés et restreindre les droits du compte applicatif au strict nécessaire.
- Ne pas utiliser un fournisseur factice pour conclure que la session fonctionne entre plusieurs instances.

### 4.3 Installer et démarrer Redis en local sous Windows

**Référence :** [README de Misa.DistributedRedisCache — installation et utilisation locales](../../../../Misa.Phase02/App/Infrastructure/Libraries/DistributedRedisCache/Misa.DistributedRedisCache/Readme.md). Ce lien local suppose que les dépôts Misa.Knowledge et Misa.Phase02 sont clonés côte à côte.

Utiliser une instance Redis réelle pour vérifier le cache, la session et la readiness du portail. Cette procédure est réservée au poste de développement; elle ne s’applique pas aux environnements partagés ni à la production.

1. Vérifier que Chocolatey est installé et que le [paquet Redis pour Windows](https://community.chocolatey.org/packages/redis) est approuvé pour le poste. Si ce paquet n’est pas approuvé, utiliser la méthode d’installation autorisée par l’équipe. Dans une invite de commandes (`cmd`) ouverte en tant qu’administrateur, exécuter :

    ```bat
    choco install redis
    ```

2. Ouvrir une nouvelle invite de commandes, sans élévation, et démarrer Redis. Garder la fenêtre ouverte pendant les essais. L’option `--bind` limite l’écoute à la boucle locale :

    ```bat
    redis-server.exe --bind 127.0.0.1 --port 6379
    ```

    Si la commande n’est pas reconnue, vérifier le `PATH` ou utiliser le chemin complet. Avec l’emplacement Chocolatey par défaut, si l’exécutable s’y trouve :

    ```bat
    "%ProgramData%\chocolatey\bin\redis-server.exe" --bind 127.0.0.1 --port 6379
    ```

3. Dans une seconde invite, vérifier que l’instance répond :

    ```bat
    redis-cli -h 127.0.0.1 -p 6379 ping
    ```

    La réponse attendue est `PONG`. Si le port est déjà utilisé, vérifier quelle instance répond avant de poursuivre.

### 4.4 Connecter le portail à Redis local

Dans les variables d’environnement du profil de démarrage Web **local** (section `environmentVariables` du fichier `launchSettings.json`), utiliser les valeurs de développement du README :

| Paramètre | Valeur locale | Rôle |
| --- | --- | --- |
| `MISA_Redis__HostAndPort` | `localhost:6379` | Pointe vers l’instance locale démarrée ci-dessus. |
| `MISA_Redis__EnableSsl` | `false` | Désactive TLS uniquement pour cette instance liée à la boucle locale. |
| `MISA_Redis__Password` | `n/a` | Valeur d’exemple non secrète documentée par la bibliothèque pour cette instance locale sans authentification. |

Ne pas reporter ces valeurs dans un profil partagé. Si le profil requiert un coffre de secrets, conserver sa configuration autorisée; ne pas copier un identifiant de coffre d’un autre projet. Redémarrer le portail avec le profil local, puis vérifier sa readiness et lancer les [essais de session et de cache](#81-essais-disponibles). Un `PONG` confirme que Redis répond, pas que le portail utilise cette instance.

### 4.5 Démarrer sans Redis : mode factice (`::fake`)

Pour un essai local qui n’exige pas de serveur Redis, définir `MISA_Redis__HostAndPort` à `::fake` dans le profil de démarrage local, puis relancer le portail. La bibliothèque utilise alors `MemoryDistributedCache`, un cache en mémoire du processus. Redis n’a pas à être installé ni démarré pour utiliser ce fournisseur.

Ce mode ne valide ni une connexion à Redis, ni sa readiness, ni le partage d’état entre instances. Pour ces vérifications, rétablir les paramètres du Redis réel, redémarrer le portail et rejouer les essais.

## 5. Utiliser la session Web

### 5.1 Cookie et durée de vie

Les options actuelles du cookie de session sont :

- nom applicatif dédié;
- `HttpOnly` activé;
- cookie déclaré essentiel;
- `SameSite=Lax`;
- politique `Secure` qui autorise la requête HTTP en développement, mais exige HTTPS hors développement.

Le navigateur conserve le cookie d’identification de session; les valeurs de session sont conservées côté serveur via le cache distribué configuré pour ASP.NET Core. `IdleTimeout` représente une période d’inactivité, pas une durée de vie garantie après laquelle un formulaire métier est automatiquement restauré.

Ne pas changer `SameSite`, `Secure`, le nom ou la durée du cookie sans confirmer les besoins de navigation et les exigences de sécurité. Conserver la protection anti-CSRF des opérations POST; `SameSite` ne remplace pas l’anti-forgery.

### 5.2 Lecture et écriture

Charger la session de façon asynchrone avant d’effectuer les accès réseau, puis transmettre le jeton d’annulation de la requête :

```csharp
var cancellationToken = HttpContext.RequestAborted;
await HttpContext.Session.LoadAsync(cancellationToken);

var previousValue = HttpContext.Session.GetString("PortailAnonyme:Exemple");
HttpContext.Session.SetString("PortailAnonyme:Exemple", value);

await HttpContext.Session.CommitAsync(cancellationToken);
```

Pour les types complexes, la session ASP.NET Core stocke des octets. Choisir une représentation explicite et versionnable, par exemple JSON avec `System.Text.Json`, et centraliser les noms de clés et la sérialisation plutôt que disperser des chaînes magiques dans les pages.

Bonnes pratiques :

- conserver uniquement les données nécessaires pour reprendre le parcours;
- limiter la taille et la durée de conservation des valeurs;
- traiter l’absence de clé comme un cas normal : une session peut expirer ou être supprimée;
- valider les données relues avant de les utiliser;
- éviter secrets, données personnelles non nécessaires et contenus binaires;
- pour de futurs téléversements, conserver en session une référence et les métadonnées nécessaires, pas le fichier lui-même;
- appeler `Clear()` ou retirer les clés concernées lorsque le parcours est terminé ou annulé.

L’implémentation actuelle est un essai technique de session avec une valeur texte. Le stockage des formulaires métier et la gestion complète du wizard restent à réaliser.

## 6. Utiliser le cache applicatif distribué

Utiliser `IMisaDistributedCache` pour des données réutilisables, et non `ISession` pour copier une même liste dans chaque session visiteur.

Patron cache-aside illustratif; adapter la source et les options aux interfaces du cas d’usage :

```csharp
if (_distributedCache.TryGetValue<T>(key, cacheOptions, out var cachedValue)
    && cachedValue is not null)
{
    return cachedValue;
}

var value = await source.LoadAsync(cancellationToken);
await _distributedCache.SetAsync(key, value, cacheOptions, cancellationToken);
return value;
```

Dans cet exemple, `cacheOptions` doit sélectionner Redis et définir explicitement les expirations adaptées au type de donnée; la forme exacte est celle de l’abstraction MISA utilisée par le projet.

Règles pour les clés et l’expiration :

- utiliser un préfixe propre au domaine et un nom stable;
- versionner les clés quand la forme sérialisée ou la sémantique change;
- ne pas inclure de donnée personnelle ou de secret dans les clés;
- choisir une expiration absolue et/ou glissante cohérente avec la fraîcheur métier;
- prévoir le miss, l’expiration et l’indisponibilité du cache;
- ne jamais considérer une valeur Redis comme l’unique copie d’une donnée métier durable;
- invalider uniquement les clés concernées au moyen des opérations supportées; ne pas lancer de purge globale (`FLUSHDB`) depuis le code applicatif.

Les clés de cache partagé doivent être indépendantes de l’identifiant de session, sauf besoin explicitement justifié. L’essai du cache du portail utilise une clé de test dérivée d’une empreinte de la valeur saisie et une clé auxiliaire propre à la session pour retrouver la dernière valeur testée; ce mécanisme est un outil de validation, pas un modèle à reprendre pour les données métier.

## 7. Data Protection et déploiement multi-instance

Les cookies ASP.NET Core sont protégés par Data Protection. Si plusieurs instances Web doivent lire les cookies générés par les autres, elles doivent partager un trousseau de clés stable et être configurées avec une identité d’application cohérente. Le trousseau doit également survivre aux redémarrages et aux remplacements d’instances.

Le partage Data Protection via Redis apparaît dans la documentation de développement, mais le bloc correspondant est commenté dans le démarrage examiné. Il faut donc vérifier la configuration réellement active dans chaque environnement avant de déclarer ce besoin satisfait. La persistance de Redis seule ne prouve pas que le Web utilise effectivement Redis pour le trousseau.

Ne pas supprimer ou renouveler les clés Data Protection sans procédure de rotation et d’impact : les cookies protégés antérieurement pourraient devenir illisibles.

## 8. Vérifier le fonctionnement

### 8.1 Essais disponibles

- L’essai de session est affiché en développement et en environnement `Testing`. Saisir une valeur puis la soumettre à nouveau dans le même navigateur pour vérifier sa relecture.
- L’essai de cache est disponible en développement et en environnement `Unitaire`. Une première soumission identique doit produire un miss; une répétition doit produire un hit tant que la valeur n’a pas expiré.
- L’endpoint de readiness vérifie Redis par un ping avec un délai maximal de cinq secondes. Un échec indique que l’application ne peut pas confirmer la disponibilité de Redis.

Ces essais valident le chemin technique ciblé, pas le comportement métier du futur wizard. Les tests unitaires actuels utilisent des doubles/fakes pour la session, le cache et le multiplexeur; ils ne démontrent pas à eux seuls le fonctionnement d’un Redis réel ni le partage de session entre processus Web.

### 8.2 Diagnostic rapide

| Symptôme | Vérifications non sensibles |
| --- | --- |
| Readiness Redis en échec | Disponibilité réseau, résolution de configuration, TLS et accès Redis; ne pas afficher les secrets dans les journaux. |
| La session semble neuve à chaque requête | Le navigateur accepte et renvoie le cookie, le nom du cookie est cohérent, HTTPS correspond à la politique `Secure`, `UseSession()` est dans le pipeline et Redis est joignable. |
| Fonctionne sur une instance, pas sur plusieurs | Vérifier le même Redis, le même nom d’application, la configuration et la persistance du trousseau Data Protection. |
| Le cache retourne régulièrement un miss | Vérifier la clé et sa version, le préfixe d’instance, le TTL, les options cache et la source de données. |
| Le test ne prouve pas le partage Redis | Confirmer que le profil n’utilise pas un cache factice et effectuer un essai contrôlé avec les ressources de l’environnement autorisé. |

Pour toute investigation, masquer les valeurs de configuration et ne jamais copier une chaîne de connexion dans un rapport.

## 9. Décisions restant à valider

Avant d’utiliser Redis pour un wizard métier ou un déploiement multi-instance, confirmer :

1. la durée d’inactivité cible de la session, par rapport à la valeur actuelle par défaut;
2. les besoins de navigation qui pourraient justifier une autre politique `SameSite`;
3. l’activation et le stockage effectif du trousseau Data Protection partagé et persistant;
4. l’isolation de l’instance Redis, des capacités et des droits d’accès entre session et cache applicatif;
5. les données métier exactes conservées dans le futur état de wizard, leur taille, leur format et leur stratégie d’effacement;
6. les expirations et règles d’invalidation des futurs catalogues mis en cache.

Tant qu’un point n’est pas validé, le traiter comme une décision ouverte et ne pas le présenter comme une convention déjà adoptée.
