#!/bin/bash

echo "--------------------------------------------------"
echo "-- 0) Récupération du Project ID GCP"
echo "--------------------------------------------------"
PROJECT_ID=$(gcloud config get-value project)
echo "GCP Project ID : $PROJECT_ID"
echo ""


BUCKET_NAME="boston_miage"
echo "--------------------------------------------------"
echo "-- 1) Création du bucket gs://${BUCKET_NAME}"
echo "--------------------------------------------------"
gcloud storage buckets create gs://${BUCKET_NAME} --location=EU
echo ""


echo "-----------------------------------------------------"
echo "-- 2) Création 1 groupe par année & grant associés"
echo "-----------------------------------------------------"

for YEAR in {2024..2025}; do
  SA_NAME="boston-groupe-${YEAR}"
  SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
  PREFIX="rentals/year=${YEAR}/"

  echo "👨🏻‍🎓 Groupe ${SA_NAME} avec Read/Write `gs://${BUCKET_NAME}/${PREFIX}`"

  # 2.1) Création du compte de service
  gcloud iam service-accounts create ${SA_NAME} \
    --description="Groupe Boston ${YEAR}" \
    --display-name="${SA_NAME}" \
    --quiet

  # 2.2) Ajout du binding IAM conditionné
  gcloud alpha storage buckets add-iam-policy-binding gs://${BUCKET_NAME} \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="roles/storage.objectAdmin" \
    --condition="expression=resource.name.startsWith('projects/_/buckets/${BUCKET_NAME}/objects/${PREFIX}'),title=access_groupe_${YEAR},description=Acces limite au prefixe_${YEAR}" \
    --quiet

done
echo ""


# echo "-----------------------------------------------------"
# echo "-- 3) Génération des tokens temporaires"
# echo "-----------------------------------------------------"

# for YEAR in {2024..2025}; do
#   SA_NAME="boston-groupe-${YEAR}"
#   SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

#   echo "🕵🏻 Groupe ${SA_EMAIL}"
#   gcloud auth print-access-token \
#     --impersonate-service-account=${SA_EMAIL}

#   echo "________________________________________"
#   echo ""
# done

echo "-----------------------------------------------------"
echo "-- 3) bis Génération des clés HMAC"
echo "-----------------------------------------------------"

for YEAR in {2024..2025}; do
  SA_NAME="boston-groupe-${YEAR}"
  SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

  echo "🔐 Groupe ${SA_EMAIL}"

  # Création de la clé HMAC
  HMAC_JSON=$(gcloud storage hmac create ${SA_EMAIL} --project=${PROJECT_ID} --format=json)

  # Extraction propre des champs
  ACCESS_ID=$(echo "$HMAC_JSON" | jq -r '.accessId')
  SECRET=$(echo "$HMAC_JSON" | jq -r '.secret')

  echo "  ➡️  HMAC Access ID : ${ACCESS_ID}"
  echo "  ➡️  HMAC Secret    : ${SECRET}"
done
