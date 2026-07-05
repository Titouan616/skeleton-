# Inventra

**Inventra** est une application de gestion de stocks déployée de bout en bout sur AWS à l'aide de Terraform. Le projet couvre l'ensemble de la chaîne : une application web (frontend + API), une base de données managée, et l'infrastructure cloud qui l'héberge, provisionnée entièrement sous forme de code.

## Aperçu

### L'application en production

Interface web d'Inventra, hébergée et fonctionnelle sur AWS :

![Interface du site Inventra](./Site-Inventra.png)

### Les sorties Terraform

Résultat d'un `terraform apply` (adresses, identifiants de ressources, endpoints) :

![Sorties Terraform](./Outputs_TF-Inventra.png)

## Fonctionnalités

- **Gestion des produits** : création, modification, suppression et recherche, avec catégories, SKU, unités et prix.
- **Mouvements de stock** : entrées et sorties, avec contrôle des ruptures.
- **Alertes automatiques** : génération d'alertes lorsqu'un produit passe sous son seuil (avertissement) ou atteint zéro (critique).
- **Tableau de bord** : indicateurs en temps réel (nombre de produits, stocks bas, ruptures, valeur totale du stock).
- **Supervision** : alarmes CloudWatch sur le CPU et les connexions à la base, notifications par e-mail via SNS.

## Architecture

L'infrastructure est découpée en modules Terraform indépendants, chaînés dans `main.tf` selon l'ordre `networking → security → database → compute → monitoring`.

| Module | Rôle |
|------------|------|
| `networking` | VPC, sous-réseaux publics et privés, Internet Gateway, tables de routage, groupe de sous-réseaux RDS |
| `security` | Groupes de sécurité (frontend, backend, RDS) et rôle IAM des instances EC2 |
| `database` | Instance RDS PostgreSQL et stockage de l'URL de connexion dans SSM Parameter Store |
| `compute` | Instances EC2 frontend (Nginx) et backend (API Flask via Gunicorn), configurées par `user_data` |
| `monitoring` | Alarmes CloudWatch, notifications SNS par e-mail et groupe de logs |

### Stack applicative

- **Frontend** : application monopage (HTML / CSS / JavaScript natif) servie par Nginx, qui fait aussi office de reverse proxy vers l'API.
- **Backend** : API REST en Flask + SQLAlchemy, exécutée sous Gunicorn sur le port 5000.
- **Base de données** : PostgreSQL 15 (RDS en production, SQLite en local pour le développement et les tests).

## Structure du projet

```
.
├── main.tf                 # Orchestration des modules
├── providers.tf            # Providers AWS/random et backend distant
├── variables.tf            # Variables d'entrée du projet
├── outputs.tf              # Sorties (IPs, endpoints, ARNs…)
├── terraform.tfvars.example# Modèle de configuration à copier
├── modules/                # Modules réutilisables (networking, security, database, compute, monitoring)
└── inventra-app/inventra/
    ├── frontend/           # index.html, style.css, app.js
    ├── backend/            # app.py, models.py, tests, Dockerfile
    └── scripts/            # seed.py (données de démonstration)
```

## Prérequis

- [Terraform](https://developer.hashicorp.com/terraform/downloads) ≥ 1.7
- Un compte AWS avec des identifiants configurés (`aws configure`)
- Une paire de clés SSH EC2 existante dans la région cible
- Python 3.12 (uniquement pour lancer l'application ou les tests en local)

## Configuration

Copiez le fichier d'exemple, puis renseignez vos valeurs :

```bash
cp terraform.tfvars.example terraform.tfvars
```

```hcl
key_pair_name    = "votre-keypair"       # créée au préalable dans la console EC2
allowed_ssh_cidr = "82.x.x.x/32"         # votre IP publique (curl ifconfig.me)
db_password      = "ChangeMe123!"        # 8 caractères minimum (exigé par RDS)
alert_email      = "titouan.faure49@icloud.com"
```

> ⚠️ Ne committez jamais `terraform.tfvars` : il contient le mot de passe de la base. Il est déjà ignoré via `.gitignore`.

## Déploiement

```bash
# 1. Initialiser Terraform (téléchargement des providers)
terraform init

# 2. Prévisualiser les changements
terraform plan

# 3. Déployer l'infrastructure
terraform apply

# 4. Détruire l'infrastructure lorsqu'elle n'est plus nécessaire
terraform destroy
```

Une fois le déploiement terminé, l'URL du frontend est affichée dans la sortie `frontend_url`. Pensez à confirmer l'abonnement SNS reçu par e-mail pour activer les notifications d'alerte.

## Développement local

L'API fonctionne sans AWS grâce à une base SQLite par défaut :

```bash
cd inventra-app/inventra/backend
pip install -r requirements.txt
python app.py                     # API disponible sur http://localhost:5000

# (optionnel) charger des données de démonstration
python ../scripts/seed.py
```

## Tests

```bash
cd inventra-app/inventra/backend
pytest
```

La suite couvre les endpoints CRUD, les mouvements de stock, la génération et la résolution des alertes, ainsi que les statistiques.
