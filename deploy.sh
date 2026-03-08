#!/bin/bash
echo "Starting Railway multi-service deployment..."

# Deploy Middle Controller first as requested
echo "Deploying Middle Controller..."
railway up -d --service controller-api

# Deploy Engines
echo "Deploying Python Engine (Sniper)..."
railway up -d --service engine-python

echo "Deploying Rust Engine (Scalper)..."
railway up -d --service engine-rust

echo "Deploying TS Engine (CopyTrader)..."
railway up -d --service engine-ts

echo "Deployment triggered for all services."
echo "Use 'railway status' to monitor live statuses."
