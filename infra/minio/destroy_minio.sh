#!/bin/bash

echo "--------------------------------------------------"
echo "-- 0) Configuration MinIO"
echo "--------------------------------------------------"
ALIAS="myminio"
BUCKET_NAME="boston-miage"

echo "Alias MinIO : $ALIAS"
echo "Bucket      : $BUCKET_NAME"
echo ""


echo "--------------------------------------------------"
echo "-- 1) Suppression du contenu du bucket"
echo "--------------------------------------------------"
mc rm --recursive --force ${ALIAS}/${BUCKET_NAME} 2>/dev/null
echo ""


echo "--------------------------------------------------"
echo "-- 2) Suppression du bucket"
echo "--------------------------------------------------"
mc rb ${ALIAS}/${BUCKET_NAME} 2>/dev/null
echo ""


echo "--------------------------------------------------"
echo "-- 3) Suppression des users & policies"
echo "--------------------------------------------------"

for YEAR in {2015..2025}; do
  USER_NAME="boston-groupe-${YEAR}"
  POLICY_NAME="policy-${YEAR}"

  echo "👨🏻‍🎓 Suppression du user ${USER_NAME}"

  # 3.1) Suppression du user
  mc admin user remove ${ALIAS} ${USER_NAME} 2>/dev/null

  # 3.2) Suppression de la policy
  echo "  🗑️ Suppression policy : ${POLICY_NAME}"
  mc admin policy remove ${ALIAS} ${POLICY_NAME} 2>/dev/null

  echo ""
done


echo "--------------------------------------------------"
echo "-- 4) Nettoyage terminé"
echo "--------------------------------------------------"
