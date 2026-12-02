# TP — InscriBot : agent d'inscription automatisée avec mail de confirmation et rapport d'audit

**Atelier de formation RPA — Université d'Ebolowa, ESTLC (École Supérieure de Transport, de Logistique et de Commerce)**
**Animateur : Dr. NKONJOH NGOMADE Armel**

---

## 1. Objectif du TP

Construire avec **UiPath Studio** un robot, **InscriBot**, qui :

1. lit la liste des candidats au concours (Excel) et le relevé des paiements Mobile Money (CSV) ;
2. contrôle chaque dossier (7 règles métier : nom, e-mail, téléphone, CNI, filière, paiement, âge) ;
3. vérifie que le candidat n'est pas déjà inscrit (recherche par CNI sur la plateforme) ;
4. **crée le compte du candidat** dans la plateforme web d'inscription (Type Into, Select Item, Click, Get Text) ;
5. **envoie un mail de confirmation** personnalisé (matricule, centre, date, paiement) ;
6. **journalise** chaque action (CNI masquée) et produit un **rapport d'audit** Excel envoyé au responsable de la scolarité.

Il reprend la diapositive « Projet : agent d'inscription automatisée » de l'atelier.

## 2. Contenu du projet

```
InscriBot/
├── project.json                      Projet UiPath (Windows, VB.NET)
├── Main.xaml                         Orchestration : Init → boucle candidats → Rapport
├── Workflows/
│   ├── InitConfig.xaml               Data\Config.xlsx (feuille Settings) → dictionnaire Config
│   ├── ChargerDonnees.xaml           candidats.xlsx + releve_paiements_momo.csv → DataTables
│   ├── ValiderCandidat.xaml          7 règles métier → motif de rejet (exception métier)
│   ├── VerifierDoublon.xaml          Recherche de la CNI dans la plateforme
│   ├── CreerCompte.xaml              Saisie du candidat dans la plateforme, lecture du matricule
│   ├── EnvoyerMailConfirmation.xaml  Modèle HTML + Send SMTP Mail Message
│   ├── JournaliserAudit.xaml         Ligne d'audit (DataTable) + journal texte horodaté
│   └── GenererRapportAudit.xaml      Rapport Excel (Synthese + Detail) + mail au responsable
├── Data/
│   ├── Config.xlsx                   Tous les paramètres (aucune valeur en dur dans les workflows)
│   └── Input/
│       ├── candidats.xlsx            30 candidats fictifs dont 8 cas d'anomalie
│       └── releve_paiements_momo.csv Relevé MTN MoMo / Orange Money fictif
├── Templates/
│   ├── confirmation.html             Mail envoyé au candidat
│   └── rapport.html                  Mail envoyé au responsable
├── Plateforme/
│   └── index.html                    Plateforme d'inscription SIMULÉE (application cible du robot)
└── Output/                           Rapport d'audit, journal et captures d'écran (créés à l'exécution)
```

## 3. Pré-requis (poste de chaque apprenant)

| Élément | Détail |
|---|---|
| UiPath Studio | Édition **Community** 2023.10 ou plus récente, profil Studio, projet **Windows** |
| Navigateur | **Google Chrome** + **extension UiPath** (Studio → Home → Tools → Chrome Extension) |
| Accès aux fichiers locaux | Dans `chrome://extensions` → UiPath → **« Autoriser l'accès aux URL de fichier »** |
| Serveur mail de test | **smtp4dev** (gratuit) : il capte les mails sans rien envoyer sur Internet |

Installation de smtp4dev (au choix) :
- télécharger l'exécutable sur https://github.com/rnwood/smtp4dev/releases puis lancer `Rnwood.Smtp4dev.exe` ;
- ou, si le SDK .NET est installé : `dotnet tool install -g Rnwood.Smtp4dev` puis `smtp4dev`.

Les mails reçus s'affichent sur **http://localhost:5000** (SMTP sur le port 25).

## 4. Mise en route

1. Copier le dossier `InscriBot` sur le poste (chemin sans caractères spéciaux de préférence, ex. `C:\RPA\InscriBot`).
2. Lancer **smtp4dev**.
3. Ouvrir `project.json` dans UiPath Studio. Au premier chargement, Studio restaure les paquets
   (`UiPath.System`, `UiPath.UIAutomation`, `UiPath.Excel`, `UiPath.Mail`). Si un paquet manque,
   le restaurer via **Manage Packages**.
4. Ouvrir une fois `Plateforme\index.html` dans Chrome pour vérifier que la page s'affiche, puis **fermer l'onglet** (le robot l'ouvre lui-même).
5. Exécuter **Main.xaml** (Run File / F5).

> **Mode serveur web (recommandé si « Impossible de naviguer vers l'URL spécifiée »)** : double-cliquer sur
> `Plateforme\demarrer_serveur.bat` (aucune installation requise, la fenêtre doit rester ouverte), puis mettre
> `UrlPlateforme = http://localhost:8080/index.html` dans `Data\Config.xlsx`. Le navigateur n'a plus besoin
> d'accéder aux fichiers locaux. Si Open Browser échoue malgré tout, `Main.xaml` lance Chrome directement sur la
> plateforme et poursuit ; l'extension UiPath reste toutefois indispensable pour la saisie (Attach Browser).

## 5. Résultat attendu

| Statut | Nombre | Candidats (ligne) |
|---|---|---|
| INSCRIT (mail envoyé) | **22** | toutes les lignes valides |
| REJETE | **7** | 5 e-mail invalide · 8 téléphone fixe · 11 filière inconnue · 14 paiement introuvable · 17 montant incorrect · 20 hors limite d'âge · 23 CNI manquante |
| DOUBLON | **1** | 2 (même CNI que la ligne 1) |
| ERREUR_SYSTEME | 0 | (voir scénario de panne §6) |

À vérifier après l'exécution :
- **Plateforme** : 22 candidats dans le tableau « Candidats inscrits », matricules `CC27-GI-00001`, `CC27-LT-00001`… ;
- **smtp4dev** : 22 mails de confirmation + 1 mail « Rapport d'audit InscriBot » avec 2 pièces jointes ;
- **Output\Rapport_Audit_InscriBot_*.xlsx** : feuilles `Synthese` et `Detail` ;
- **Output\Journal_InscriBot_*.log** : une ligne DEBUT, une ligne par candidat, une ligne FIN.

Extrait de journal :
```
2027-06-02 08:00:01  DEBUT          Robot=InscriBot v1.0  Compte=etudiant  Machine=PC-LABO-12
2027-06-02 08:00:09  INSCRIT        CNI=1118..45  Mat=CC27-GI-00001    Mail=OK
2027-06-02 08:00:12  DOUBLON        CNI=1118..45  Mat=-                DOUBLON_CNI : CNI déjà inscrite sur la plateforme
2027-06-02 08:00:31  REJETE         CNI=1104..71  Mat=-                EMAIL_INVALIDE
2027-06-02 08:02:47  FIN            Traités=30 Inscrits=22 Rejets=7 Doublons=1 Erreurs=0 Durée=166s
```

## 6. Scénarios à tester

| Scénario | Manipulation | Comportement attendu |
|---|---|---|
| Ré-exécution | Relancer Main sans réinitialiser | Les 22 candidats passent en **DOUBLON** (la plateforme les connaît déjà) |
| Réinitialisation | Bouton « Réinitialiser la base » de la plateforme | Retour à l'état initial |
| Exception système | `UrlPlateforme = Plateforme\index.html?panne=30` | Nouvelles tentatives (max. 3) ; en cas d'échec : capture d'écran dans `Output\Captures` + statut ERREUR_SYSTEME, puis candidat suivant |
| SMTP indisponible | Arrêter smtp4dev | Compte créé, statut INSCRIT avec `Mail=ECHEC (...)` dans le rapport : le robot ne s'arrête pas |

> Pour l'URL avec `?panne=30` en mode fichier, utiliser la variante serveur web (`http://localhost:8080/index.html?panne=30`).

## 7. Passer à un vrai serveur SMTP (Gmail, serveur de l'établissement)

1. Dans Orchestrator (Automation Cloud Community), créer un **Asset de type Credential** nommé `InscriBot_SMTP`
   (adresse + mot de passe d'application).
2. Dans `Config.xlsx` : `SMTP_Serveur = smtp.gmail.com`, `SMTP_Port = 587`, `SMTP_Authentification = Oui`,
   `Expediteur` = l'adresse du compte.
3. **Ne jamais** écrire le mot de passe dans `Config.xlsx` ni dans un workflow.
4. Les adresses des candidats du jeu de test sont en `@exemple.cm` (fictives) : utiliser vos propres adresses pour un essai réel.

## 8. Si un sélecteur ne fonctionne pas

Les activités d'interface utilisent des sélecteurs basés sur l'attribut `id` des champs de la plateforme
(ex. `<webctrl id='nom' tag='INPUT' />`) à l'intérieur d'un **Attach Browser** dont le sélecteur est lu dans
`Config.xlsx` (`SelecteurNavigateur`).
- Ouvrir la plateforme, puis dans l'activité concernée : **Indicate on screen** ou **UI Explorer** pour régénérer la cible.
- Avec **Edge** : remplacer `chrome.exe` par `msedge.exe` dans `SelecteurNavigateur` et choisir `Edge` dans la propriété *BrowserType* de l'activité *Open Browser* (Main.xaml).

Le projet utilise volontairement les activités UI « classiques » (Open/Attach Browser, Type Into, Click, Get Text),
dont les sélecteurs se lisent en clair. Exercice bonus : migrer `CreerCompte.xaml` vers les activités modernes
(**Use Application/Browser**).

## 9. Correspondance avec les notions de l'atelier

| Notion (diapositives) | Où la retrouver dans le projet |
|---|---|
| Déclenchement, lecture des données | `Main.xaml` (Init), `ChargerDonnees.xaml` |
| Exceptions métier | `ValiderCandidat.xaml` (Invoke Code) → statut REJETE, le robot continue |
| Exceptions système, nouvelles tentatives | `Main.xaml` : boucle *While* + *Try Catch*, capture d'écran |
| Intégration web (sélecteurs) | `VerifierDoublon.xaml`, `CreerCompte.xaml` |
| E-mail (SMTP) | `EnvoyerMailConfirmation.xaml` |
| Sécurité : coffre-fort, compte dédié | *Get Credential* (Asset Orchestrator), aucune donnée sensible en dur |
| Traçabilité, audit | `JournaliserAudit.xaml` (CNI masquée), `GenererRapportAudit.xaml` |
| Configuration externalisée | `Data\Config.xlsx` |

## 10. Travail demandé aux apprenants (binômes)

**Partie A — Analyse (30 min)** : dessiner le flowchart du processus manuel puis du processus robotisé ;
classer les 8 anomalies du jeu de test en exceptions métier / système.

**Partie B — Réalisation (2 h 30)** : à partir du squelette fourni par l'animateur (ou en reconstruisant les workflows) :
1. compléter `ValiderCandidat` (règles téléphone, paiement, âge) ;
2. réaliser `CreerCompte` avec les sélecteurs de la plateforme ;
3. réaliser l'envoi du mail de confirmation ;
4. produire le journal et le rapport d'audit.

**Partie C — Restitution (30 min)** : démonstration, présentation du rapport d'audit, réponses aux questions :
- Pourquoi la CNI est-elle masquée dans le journal ?
- Que se passe-t-il si la plateforme change l'`id` d'un champ ?
- Combien d'heures de travail le robot a-t-il évitées (feuille Synthese) ?

**Barème indicatif (/20)** : analyse et modélisation 4 · inscription fonctionnelle 5 · mail de confirmation 3 ·
gestion des exceptions 3 · rapport et journal d'audit 3 · sécurité (Asset, compte dédié) 2.

**Pour aller plus loin** : OCR d'une CNI scannée (Document Understanding), file d'attente Orchestrator
(*Add Queue Item* / *Get Transaction Item*) à la place de la boucle *For Each Row*, migration vers le **REFramework**.

---
*Toutes les données (noms, CNI, téléphones, références de paiement, adresses e-mail) sont fictives.*
