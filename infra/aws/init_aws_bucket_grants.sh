#!/bin/bash

echo "--------------------------------------------------"
echo "-- 0) Récupération du compte AWS"
echo "--------------------------------------------------"
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID : $AWS_ACCOUNT_ID"
echo ""


BUCKET_NAME="boston-miage"
REGION="eu-west-3"   # Paris
echo "--------------------------------------------------"
echo "-- 1) Création du bucket s3://${BUCKET_NAME}"
echo "--------------------------------------------------"
aws s3api create-bucket \
  --bucket ${BUCKET_NAME} \
  --region ${REGION} \
  --create-bucket-configuration LocationConstraint=${REGION}
echo ""


echo "-----------------------------------------------------"
echo "-- 2) Création 1 user IAM par année & policies associées"
echo "-----------------------------------------------------"

for YEAR in {2015..2025}; do
  USER_NAME="boston-groupe-${YEAR}"
  PREFIX="rentals/year=${YEAR}/"

  echo "👨🏻‍🎓 Groupe ${USER_NAME} avec Read/Write s3://${BUCKET_NAME}/${PREFIX}"

  # 2.1) Création du user IAM
  aws iam create-user --user-name ${USER_NAME}

  # 2.2) Génération de la policy JSON temporaire
  POLICY_FILE="/tmp/policy-${YEAR}.json"

  cat > ${POLICY_FILE} <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:DeleteObject"
      ],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}/${PREFIX}*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": "arn:aws:s3:::${BUCKET_NAME}",
      "Condition": {
        "StringLike": {
          "s3:prefix": "${PREFIX}*"
        }
      }
    }
  ]
}
EOF

  # 2.3) Création de la policy IAM
  POLICY_ARN=$(aws iam create-policy \
    --policy-name "boston-groupe-${YEAR}-policy" \
    --policy-document file://${POLICY_FILE} \
    --query Policy.Arn --output text)

  # 2.4) Attachement de la policy au user
  aws iam attach-user-policy \
    --user-name ${USER_NAME} \
    --policy-arn ${POLICY_ARN}

done
echo ""


echo "-----------------------------------------------------"
echo "-- 3) Génération des Access Keys par groupe"
echo "-----------------------------------------------------"

for YEAR in {2015..2025}; do
  USER_NAME="boston-groupe-${YEAR}"

  echo "🕵🏻 Groupe ${USER_NAME}"

  aws iam create-access-key \
    --user-name ${USER_NAME}

  echo "________________________________________"
  echo ""
done
