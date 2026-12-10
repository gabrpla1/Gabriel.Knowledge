# Brainstorm — Téléversement réutilisable avec analyse antivirus

- **SPEC :** SPEC-20261208-televersement-pieces-jointes
- **Date :** 2026-12-08
- **État :** Brouillon — recommandation à valider

## Reformulation du problème

Le nouveau formulaire sait déjà lier une liste de fichiers et présente une zone de sélection, mais il rejette actuellement chaque document comme indisponible et ne transmet aucune pièce à la commande. Le composant doit être partagé entre formulaires, gérer cinq fichiers au plus, la taille maximale demandée, et empêcher toute utilisation d’un contenu tant que l’analyse antivirus ne l’a pas déclaré propre. Le WCF de réception consomme actuellement des références de pièces et non les octets directement.

## Options envisagées

| Option | Description | Avantages | Limites / risques |
| --- | --- | --- | --- |
| A — POST multipart unique à la soumission finale | Le navigateur transmet le formulaire et les fichiers en une seule requête; le serveur valide, scanne puis envoie la demande. | Peu de composants; cohérent avec un formulaire simple. | Cinq fichiers peuvent atteindre environ 250 MiB; contraintes proxy/serveur; reprise réseau et conservation en cas d’erreur difficiles; analyse longue retient la requête; risque de buffering mémoire/disque. |
| B — Téléversement individuel vers une zone temporaire de quarantaine | Le composant transmet chaque fichier séparément; le serveur valide, conserve de façon privée, lance le scan, puis expose seulement un identifiant temporaire propre au formulaire. | Progression, reprise, retrait par fichier; scan avant soumission; réutilisable; correspond au principe legacy d’un téléversement avant le POST final tout en évitant les octets dans la commande. | Nécessite service de dépôt, état de scan, nettoyage TTL, protection des identifiants et intégration au document store/WCF. |
| C — Navigateur vers stockage objet avec URL pré-signée | Le serveur donne une autorisation courte et limitée; le navigateur dépose directement dans le stockage, puis un événement lance le scan. | Décharge le serveur Web et peut mieux absorber de gros volumes. | Dépendance au stockage et à son IAM; exposition des URL temporaires; état/quarantaine événementiels; plus de changements d’infrastructure et de supervision. Non retenu sans architecture stockage confirmée. |

## Recommandation proposée

Retenir **Option B** comme cible à valider. Elle conserve l’expérience de téléversement progressif déjà connue du legacy, mais impose une séparation nette entre réception, quarantaine, analyse et soumission. Le composant UI reste partagé; la politique de sécurité et les limites restent côté serveur. L’option C pourra être réévaluée si la plateforme confirme un stockage objet et un scanner piloté par événements.

## Destination Ultime et bridge

| Option | Description | Avis |
| --- | --- | --- |
| U1 — Ultime seul | Après scan propre, déposer le document dans Ultime; transmettre au CRM la référence retournée (`IdDocumentGID` si confirmé). | Préférée si le CRM accepte la référence Ultime sans contexte legacy; un seul système de référence. |
| U2 — Contexte legacy puis Ultime | Reproduire `IContexteSaisieService.ModifierDetail`, puis laisser le CRM ou un traitement aval déposer dans Ultime. | Seulement si le CRM exige `IDContexteDetail`; risque de double stockage et de cohérence de suppression. |
| U3 — Contexte et Ultime en parallèle | Le portail écrit dans les deux systèmes. | Non recommandée sans décision explicite sur le système de référence, la rétention et la suppression. |

Quelle que soit l’option, la soumission finale réutilise le bridge existant `EnvoiDemandeAnonymeWcf`; il ne transporte pas les octets (`Document.Contenu` non mappé, quotas de 4 MiB). Un adaptateur documentaire distinct est requis, WCF ou non selon le contrat confirmé (preuve P-10).

## Questions à arbitrer

Le registre consolidé et numéroté (Q1 à Q18) figure à la section 11 de la proposition d’architecture; la correspondance est indiquée entre crochets.

1. « 50 Mo » signifie-t-il 50 000 000 octets ou 50 MiB (52 428 800 octets, valeur du code actuel)? [Q1] — *Question historique, tranchée le 2026-12-09 pour le formulaire discuté seulement :* 52 428 800 octets (50 Mio), libellé conforme (ARB-004, P-25); aucune valeur imposée à toutes les policies ou à tous les formulaires.
2. Les cinq fichiers peuvent-ils totaliser jusqu’à 250 Mo/MiB, ou faut-il une limite agrégée inférieure? [Q2]
3. Les formats PDF/JPG/JPEG/PNG/DOC/DOCX sont-ils tous nécessaires? Le traitement des documents Office/PDF nécessite-t-il une désinfection de contenu (CDR)? [Q4, Q16]
4. Quel antivirus approuvé est déjà utilisé par le helper legacy? Quelle est sa politique de timeout, de panne, de faux positif et d’observabilité? [Q15] — *Partiellement répondu :* ICAP est le protocole cible de la tranche, mais le produit/service et la relation éventuelle avec le helper legacy restent inconnus; le contrat d’appel legacy observé est `ValidationDocumentHelper.ExecuterAntiVirus`, avec retour `Commun.Base.Message`.
5. Le scan peut-il être effectué en arrière-plan? — *Cadrage de cette tranche :* la proposition est un appel ICAP attendu avant de retourner le verdict à l’appelant; l’implémentation peut rester asynchrone en I/O (`Task`/annulation) sans file de travaux ni acceptation différée. Cette modalité et son délai restent à valider avec le propriétaire du service [Q15]. Le workflow global de quarantaine demeure une décision séparée.
6. Quelle durée de conservation s’applique aux pièces non soumises et aux échecs de session? [Q17]
7. Quel service existant crée le `ContexteDetail` / `IdDocumentGid` consommé par le WCF cible? [Q7, Q11, Q13] — *Partiellement répondu :* dans le legacy, l’application génère les GUID et `IContexteSaisieService` stocke le contenu; le producteur de `IdDocumentGid` et le transport du service de contexte restent inconnus.
8. Quel mécanisme anti-robot protège les téléversements sans réutiliser un jeton Turnstile à usage unique pour plusieurs requêtes? [Q18]
9. Le parcours doit-il rester utilisable sans JavaScript? La maquette et les textes accessibles doivent-ils suivre le sélecteur natif ou une liste de fichiers personnalisée? [Q6]
10. Quel est le contrat d’Ultime (API, identifiant, accusé de dépôt, suppression, rétention) et lequel des options U1 à U3 est retenu? [Q12, Q14]

## Cadrage du sous-périmètre antivirus (2026-12-09)

Le cadrage demandé retient ICAP comme protocole cible et limite cette tranche à la validation du fichier dans Application et Infrastructure. Le document demeure dans le contexte de saisie par le flux existant; aucune modification de ce flux, du stockage, du composant Web ou d’une API n’est incluse.

| Élément | Proposition pour cette tranche | Statut |
| --- | --- | --- |
| Politique par composant | `AttachmentUploadPolicy` côté serveur porte `MaxFileSizeBytes` et `AllowedExtensions`. Application applique la taille et l’extension au fichier courant avant le scan. La limite du nombre de pièces exige un état de téléversement : elle a été retirée de la politique le 2026-12-09 et relève du futur formulaire. | Périmètre fourni; valeurs et enforcement cumulatif à valider pour la story ultérieure. |
| Ordre | Application vérifie les contrôles locaux applicables avant l’appel au scanner; aucune extension ou taille venant du navigateur ne constitue une preuve fiable. | Proposition à valider. |
| Contrat | Application dépend d’un port antivirus qui retourne un verdict explicite; Infrastructure fournit l’adaptateur ICAP. Le mapping projet approuvé est `204` → `Clean` sous option explicitement activée après confirmation du service, `200` avec `X-Violations-Found` non vide → `Infected` sous confirmation du marqueur; le reste échoue fermé vers `Unavailable`. | Mapping projet approuvé par l’utilisateur le 2026-12-09; conformité du service concret à valider. |
| Résultat | Seul un verdict documenté « propre » autorise l’acceptation. Infection, panne, timeout ou réponse inconnue ne valent jamais propre. | Fail-closed proposé; politique de reprise à valider. |
| Stockage | Ni le port ni l’adaptateur ne persistent le contenu; le flux de contexte existant reste inchangé. Aucun cache, stockage ou contexte n’est ajouté. | Limite ferme de périmètre. |
| Tests | Application : scanner simulé pour les règles et le fail-closed. Infrastructure : serveur ICAP local simulé pour framing, réponses, timeout, annulation et binding DI en mémoire. Deux tests d’intégration réels opt-in couvrent un contenu bénin et la signature EICAR en mémoire; ils sont ignorés par défaut et n’utilisent qu’un environnement explicitement marqué non-production. | 11 tests Application et 31 tests ICAP simulés réussis; les deux tests d’intégration compilent et sont ignorés par défaut. Aucun service réel appelé; confirmation du contrat et autorisation sécurité/exploitation encore requises. |

Les détails à confirmer avec le propriétaire ICAP sont : produit/service et endpoint, conformité au mapping projet approuvé, erreurs, délai maximal, annulation, règles de retry, tailles acceptées, et méthode d’intégration de test. Les options qui interprètent `204` comme propre et `X-Violations-Found` comme détection restent désactivées tant que cette conformité n’est pas confirmée. Le produit concret et les valeurs de `AttachmentUploadPolicy` restent des paramètres par formulaire; ARB-004 fixe uniquement le seuil du formulaire discuté, sans imposer une valeur à toutes les policies. L’identifiant de session, l’enforcement serveur du nombre agrégé, les limites HTTP et l’intégration Ultime restent hors de cette tranche.

## Risques principaux

- Déni de service par taille, quantité, concurrence ou stockage temporaire non nettoyé.
- Fichier malveillant consommé avant résultat antivirus, ou scanner indisponible traité par erreur comme succès.
- Contournement des limites navigateur, rejeu d’identifiants ou rattachement d’un document à une autre session anonyme. La route API actuelle accepte déjà des références client non vérifiées (S1).
- Échec de requête par limite HTTP IIS/Kestrel/proxy avant l’application.
- Perte de fichiers si l’envoi final échoue après leur sélection; nécessite une rétention temporaire contrôlée.
- Maquette visuelle non examinée par l’agent; la proposition UX doit faire l’objet d’une revue humaine. Le choix final appartient aux responsables du produit et de la sécurité.

## Historique d’approbation — extension documentaire règles/messages (2026-12-09)

Après proposition d’activités règles/messages, l’autorisation humaine explicite **« ok, approuvée »** a été donnée. Le principal a précisé : **mise à jour documentaire seulement, implémentation ultérieure**. Elle couvre exclusivement les quatre documents existants de ce paquet. P-24 dans [traceability.md](traceability.md) capitalise cette approbation et les constats statiques transmis. Aucune nouvelle inspection applicative, création de fichier, modification code/configuration/scanner, exécution de test/build ou activité réseau n’est incluse.

L’approbation valide le cadrage documentaire de TASK-20261209-08, pas une liste de caractères interdits inconnue, ni un ordre d’erreurs décidé implicitement, ni des textes inventés, ni la publication reftext. Les sept textes FR et cinq EN fournis sont confirmés comme entrées exactes; les deux EN absents restent à valider. Catalogue unique MSG-001 à MSG-007, références de taille et autres textes manquants : [specification.md](specification.md#123-catalogue-fourni--codes-logiques-documentaires-seulement). Ces MSG sont des codes logiques documentaires, pas des codes reftext réels.

### Décision actuelle — tableau confirmé le 2026-12-09

L’autorisation utilisateur exacte **« ok »** confirme uniquement les cinq arbitrages ci-dessous, après intention annoncée de les consigner dans la SPEC, aucun code. Preuve [P-25](traceability.md#p-25), décision canonique dans [specification.md](specification.md#arbitrages-confirmés-le-2026-12-09--décision-actuelle). P-24 et ses inconnues restent historiques; portée/ordre/unité sont désormais tranchés dans le périmètre ci-dessous.

| ID | Arbitrage confirmé | Traçabilité |
| --- | --- | --- |
| ARB-001 | Toute occurrence de `..` dans le nom refusée, quelle que soit sa position. | BR-014; AC-030 / SC-024 |
| ARB-002 | Contenu vide → caractères interdits → point initial → point final → `_` initial → `..` → taille → extension → antivirus. | BR-018; AC-035 / SC-029, AC-042 / SC-036 |
| ARB-003 | Première erreur par fichier, mais validation des autres fichiers poursuivie. | BR-018; AC-035 / SC-029; TASK-09 et future orchestration TASK-11 |
| ARB-004 | 52 428 800 octets (50 Mio), avec libellé conforme à cette unité, pour le formulaire discuté seulement, pas toutes les policies/formulaires. | BR-002 / AC-003 historiques, AC-036 / SC-030 actuels |
| ARB-005 | Message d’indisponibilité antivirus distinct de l’infection, sans détails techniques. | AC-037 / SC-031 |

**Non-décisions :** aucune liste de caractères interdits fournie; inconnue et bloquante pour l’implémentation complète du nom, jamais un ensemble vide. EN manquants, textes exacts/codes reftext/publication de catalogue, allowlist et stockage ne sont pas approuvés. MSG-002 fourni « au milieu » reste une entrée historique exacte, à mettre en conformité avec ARB-001 avant publication; aucun nouveau texte FR/EN n’est inventé. Aucune implémentation autorisée.

### Faits transmis et hypothèses séparés

- **Confirmé dans la conversation, sans nouvelle lecture applicative ici :** `ValidateDocuments` vérifie 5 fichiers, 50 MiB et les extensions, puis ajoute toujours `PiecesJointesIndisponibles`; aucun appel de `ValidateAttachmentCommand`. Le résultat actuel comporte seulement `Status` (`Empty`, `FileTooLarge`, `ExtensionNotAllowed`, `Accepted`, `Infected`, `ScannerUnavailable`, `UnknownVerdict`); pas de contrôle du nom.
- **Confirmé :** `ITranslator.T` traduit avant `ModelState`, puis `error.ErrorMessage` est transmis à `misa-ref-texte`, qui traduit encore. **À valider :** effet visuel de cette double traduction et solution de rendu, avec tests futurs, pas une correction supposée déjà faite.
- **Historique conservé :** dernier état de tests 11 Application / 31 ICAP simulés (P-23); aucune nouvelle exécution. Les preuves antérieures conservent leurs nombres et leur date.

### Options règles/messages — état après arbitrages partiels

| Sujet | Proposition documentaire | Limite / décision ouverte |
| --- | --- | --- |
| Règles de nom | Caractères interdits, toute occurrence de `..`, point début/fin, soulignement début (BR-013 à BR-017); ARB-001/002 confirment portée et priorité. | Liste EXACTE des caractères inconnue, bloquante, pas un ensemble vide. Texte MSG-002 « au milieu » à mettre en conformité. Ne pas ajouter noms réservés, doubles extensions ou signature de contenu. |
| Ordre et erreurs multiples | Ordre exact ARB-002 ci-dessus; première erreur par fichier, validation des autres fichiers poursuivie (ARB-003 / BR-018). | Décisions confirmées le 2026-12-09 (P-25), pas de preuve de réalisation. Liste interdite encore nécessaire pour l’implémentation complète et les assertions. |
| Résultat Application | Statut structuré et paramètres neutres minimaux; pas de texte localisé ni de code reftext réel (BR-019). | Contrat futur à cadrer : les refus de nom/paramètres n’existent pas dans le résultat actuel. Pas de modification scanner. |
| Messages Web | Résultat → référence reftext approuvée → `ITranslator` → paramètres → `ModelState`; un seul passage de traduction, rendu texte encodé (BR-020). ARB-004 : libellé conforme à 50 Mio pour le formulaire discuté; ARB-005 : indisponibilité distincte de l’infection sans détails techniques. | Publication/correspondances à valider, textes taille FR/EN exacts non inspectés; EN MSG-006/007 et textes `Empty`/indisponible/inconnu manquants. Distinction confirmée sans approbation de textes absents. Aucune valeur imposée aux autres policies/formulaires. |
| Données affichées | Seulement nom affiché et caractères invalides nécessaires aux placeholders, sans chemins/contenu/hôte, sans log des noms ni détails ICAP (BR-021). | Vérifier les paramètres et le rendu avec données synthétiques hostiles; pas d’HTML brut ou de seconde traduction. |
| Raccordement | Différer le formulaire jusqu’au cycle complet; `Accepted` = validation, pas stockage/disponibilité (BR-022, INV-010). | Ne pas retirer `PiecesJointesIndisponibles` avant prise en charge complète; empêcher perte des pièces. Respecter AC-015 : refus définitif non joint et non bloquant sans transitoire, pas erreur permanente `ModelState` comme design final. |

### Séparation des tranches et plan documentaire

Les [cartes détaillées](tasks.md) sont la référence, sans duplication ici :

1. **TASK-20261209-07 inchangée :** validation Application/Infrastructure existante, sans Web; aucune extension rétroactive de TASK-07 ou DOC-AC-004 par les nouveaux AC.
2. **TASK-20261209-08 :** cadrage règles/catalogue, état **En cours — arbitrages partiellement obtenus** (ARB-001 à ARB-005, P-25); cadrage documentaire Validée par P-24 conservé, pas Réussi. Liste exacte/reftext/traductions restent à valider.
3. **TASK-20261209-09 :** Application noms/résultats/tests futurs, état À faire, cadrage À valider après TASK-08 et autorisation code distincte.
4. **TASK-20261209-10 :** correspondance Web, `ITranslator`, paramètres, `ModelState`, tests FR/EN et rendu encodé sans double traduction, sans raccordement formulaire; À faire, cadrage À valider.
5. **TASK-20261209-11 :** raccordement formulaire différé; À faire, cadrage À valider, dépend des précédentes, de TASK-03 et d’une décision de cycle des pièces avec conservation/rattachement sans perte.

Les réalisations des scénarios SC-023 à SC-036 et AC-029 à AC-042 restent **À valider**, preuves futures non exécutées : cas positifs/négatifs de nom, aucun scanner si nom invalide, ordre exact ARB-002 et première erreur avec poursuite des autres fichiers ARB-003, frontières taille ARB-004 et extension, infection/panne/inconnu distincts dont ARB-005, FR/EN/placeholders, encodage hostile, absence de double traduction, refus non bloquant et conservation des autres pièces. Les invariants INV-008 à INV-010 restent à démontrer. Prochains blocages : liste exacte des caractères interdits non fournie, EN manquants et catalogue/références/textes à valider, puis cadrages et autorisation code sur périmètre précis. Portée, ordre et unité du formulaire discuté ne sont plus ouverts; allowlist et stockage ne sont pas approuvés. Pour TASK-11, confirmer aussi le cycle complet. Reprise via le [checkpoint Specify/Plan](specification.md#126-checkpoint-inline--futur-lot-règlesmessages), sans nouveau fichier checkpoint.
