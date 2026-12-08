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

1. « 50 Mo » signifie-t-il 50 000 000 octets ou 50 MiB (52 428 800 octets, valeur du code actuel)? [Q1]
2. Les cinq fichiers peuvent-ils totaliser jusqu’à 250 Mo/MiB, ou faut-il une limite agrégée inférieure? [Q2]
3. Les formats PDF/JPG/JPEG/PNG/DOC/DOCX sont-ils tous nécessaires? Le traitement des documents Office/PDF nécessite-t-il une désinfection de contenu (CDR)? [Q4, Q16]
4. Quel antivirus approuvé est déjà utilisé par le helper legacy? Quelle est sa politique de timeout, de panne, de faux positif et d’observabilité? [Q15] — *Partiellement répondu :* le contrat d’appel legacy est connu (`ValidationDocumentHelper.ExecuterAntiVirus`, retour `Commun.Base.Message`); le produit et la politique de panne restent inconnus.
5. Le scan peut-il être effectué en arrière-plan? La soumission attend-elle l’état propre ou permet-elle un dossier en traitement qui n’est pas transmis au CRM? — *Résolu par la story :* AC-005 et AC-012 bloquent la transmission pendant tout traitement; le caractère synchrone ou asynchrone du scan reste un choix technique [Q15].
6. Quelle durée de conservation s’applique aux pièces non soumises et aux échecs de session? [Q17]
7. Quel service existant crée le `ContexteDetail` / `IdDocumentGid` consommé par le WCF cible? [Q7, Q11, Q13] — *Partiellement répondu :* dans le legacy, l’application génère les GUID et `IContexteSaisieService` stocke le contenu; le producteur de `IdDocumentGid` et le transport du service de contexte restent inconnus.
8. Quel mécanisme anti-robot protège les téléversements sans réutiliser un jeton Turnstile à usage unique pour plusieurs requêtes? [Q18]
9. Le parcours doit-il rester utilisable sans JavaScript? La maquette et les textes accessibles doivent-ils suivre le sélecteur natif ou une liste de fichiers personnalisée? [Q6]
10. Quel est le contrat d’Ultime (API, identifiant, accusé de dépôt, suppression, rétention) et lequel des options U1 à U3 est retenu? [Q12, Q14]

## Risques principaux

- Déni de service par taille, quantité, concurrence ou stockage temporaire non nettoyé.
- Fichier malveillant consommé avant résultat antivirus, ou scanner indisponible traité par erreur comme succès.
- Contournement des limites navigateur, rejeu d’identifiants ou rattachement d’un document à une autre session anonyme. La route API actuelle accepte déjà des références client non vérifiées (S1).
- Échec de requête par limite HTTP IIS/Kestrel/proxy avant l’application.
- Perte de fichiers si l’envoi final échoue après leur sélection; nécessite une rétention temporaire contrôlée.
- Maquette visuelle non examinée par l’agent; la proposition UX doit faire l’objet d’une revue humaine. Le choix final appartient aux responsables du produit et de la sécurité.
