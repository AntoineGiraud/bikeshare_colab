#!/bin/bash

echo "--------------------------------------------------"
echo "-- 0) Récupération du Project ID GCP"
echo "--------------------------------------------------"
PROJECT_ID=$(gcloud config get-value project)
echo "GCP Project ID : $PROJECT_ID"
echo ""

BUCKET_NAME="boston_miage"
echo "--------------------------------------------------"
echo "-- 1) Suppression bucket gs://${BUCKET_NAME}"
echo "--------------------------------------------------"
gcloud storage rm -r gs://${BUCKET_NAME}/* --quiet
gcloud storage buckets delete gs://${BUCKET_NAME} --quiet
echo ""


echo "-----------------------------------------------------"
echo "-- 2) Suppression des comptes de service"
echo "-----------------------------------------------------"
for YEAR in {2015..2025}; do

  SA_NAME="boston-groupe-${YEAR}"
  SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

  echo "👨🏻‍🎓 Suppression ${SA_NAME}"
  gcloud iam service-accounts delete ${SA_EMAIL} --quiet

done

echo ""
echo "🧹 Nettoyage terminé."
