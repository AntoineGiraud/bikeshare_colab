#!/bin/bash

echo "--------------------------------------------------"
echo "-- 0) Récupération du compte AWS"
echo "--------------------------------------------------"
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID : $AWS_ACCOUNT_ID"
echo ""

BUCKET_NAME="boston-miage"
REGION="eu-west-3"


echo "--------------------------------------------------"
echo "-- 1) Suppression du contenu du bucket s3://${BUCKET_NAME}"
echo "--------------------------------------------------"
aws s3 rm s3://${BUCKET_NAME} --recursive
echo ""


echo "--------------------------------------------------"
echo "-- 2) Suppression du bucket"
echo "--------------------------------------------------"
aws s3api delete-bucket \
  --bucket ${BUCKET_NAME} \
  --region ${REGION}
echo ""


echo "--------------------------------------------------"
echo "-- 3) Suppression des users IAM + policies + clés"
echo "--------------------------------------------------"

for YEAR in {2024..2025}; do
  USER_NAME="boston-groupe-${YEAR}"
  POLICY_NAME="boston-groupe-${YEAR}-policy"

  echo "👨🏻‍🎓 Suppression du user ${USER_NAME}"

  # 3.1) Suppression des access keys du user
  ACCESS_KEYS=$(aws iam list-access-keys --user-name ${USER_NAME} --query 'AccessKeyMetadata[].AccessKeyId' --output text)
  for KEY in $ACCESS_KEYS; do
    echo "  🔑 Suppression access key : $KEY"
    aws iam delete-access-key --user-name ${USER_NAME} --access-key-id $KEY
  done

  # 3.2) Détacher la policy du user
  POLICY_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:policy/${POLICY_NAME}"
  echo "  📄 Détachement policy : ${POLICY_ARN}"
  aws iam detach-user-policy --user-name ${USER_NAME} --policy-arn ${POLICY_ARN} 2>/dev/null

  # 3.3) Suppression de la policy IAM
  echo "  🗑️ Suppression policy : ${POLICY_NAME}"
  aws iam delete-policy --policy-arn ${POLICY_ARN} 2>/dev/null

  # 3.4) Suppression du user IAM
  echo "  👋 Suppression user : ${USER_NAME}"
  aws iam delete-user --user-name ${USER_NAME} 2>/dev/null

  echo ""
done


echo "🧹 Nettoyage terminé."
