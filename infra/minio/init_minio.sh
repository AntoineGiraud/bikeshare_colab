#!/bin/bash

# alias à ajouter dans le ~/.bashrc
mc alias set myminio http://localhost:9000 minioadmin minioadmin

echo "--------------------------------------------------"
echo "-- 0) Configuration MinIO"
echo "--------------------------------------------------"
ALIAS="myminio"
BUCKET_NAME="boston-miage"

echo "Alias MinIO : $ALIAS"
echo "Bucket      : $BUCKET_NAME"
echo ""


echo "--------------------------------------------------"
echo "-- 1) Création du bucket s3://${BUCKET_NAME}"
echo "--------------------------------------------------"
mc mb ${ALIAS}/${BUCKET_NAME}
echo ""


echo "-----------------------------------------------------"
echo "-- 2) Création 1 user par année & policies associées"
echo "-----------------------------------------------------"

for YEAR in {2015..2025}; do
  USER_NAME="boston-groupe-${YEAR}"
  POLICY_NAME="policy-${YEAR}"
  PREFIX="rentals/year=${YEAR}/"

  echo "👨🏻‍🎓 Groupe ${USER_NAME} avec Read/Write s3://${BUCKET_NAME}/${PREFIX}"

  # 2.1) Création du user MinIO
  ACCESS_KEY="${USER_NAME}"
  SECRET_KEY=$(openssl rand -hex 16)

  mc admin user add ${ALIAS} ${ACCESS_KEY} ${SECRET_KEY}

  # 2.2) Génération de la policy JSON
  POLICY_FILE="/tmp/${POLICY_NAME}.json"

  cat > ${POLICY_FILE} <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ],
      "Resource": [
        "arn:aws:s3:::${BUCKET_NAME}/${PREFIX}*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::${BUCKET_NAME}"
      ],
      "Condition": {
        "StringLike": {
          "s3:prefix": "${PREFIX}*"
        }
      }
    }
  ]
}
EOF

  # 2.3) Ajout de la policy dans MinIO
  mc admin policy add ${ALIAS} ${POLICY_NAME} ${POLICY_FILE}

  # 2.4) Attachement de la policy au user
  mc admin policy set ${ALIAS} ${POLICY_NAME} user=${ACCESS_KEY}

  # 2.5) Affichage des credentials
  echo "🔑 Credentials pour ${USER_NAME}"
  echo "   AWS_ACCESS_KEY_ID=${ACCESS_KEY}"
  echo "   AWS_SECRET_ACCESS_KEY=${SECRET_KEY}"
  echo ""

done


echo "-----------------------------------------------------"
echo "-- 3) Initialisation terminée"
echo "-----------------------------------------------------"



# exemple usage édudiant
export AWS_ACCESS_KEY_ID="boston-groupe-2020"
export AWS_SECRET_ACCESS_KEY="xxxx"

aws s3 cp fichier.csv s3://boston-miage/rentals/year=2020/
