#!/bin/bash
# Run all executable test assignments and open reports
# Start screen recording (Cmd+Shift+5) before running this script

set -e
cd "$(dirname "$0")"

echo "=========================================="
echo " ASSIGNMENT 1 - Banking UI Automation"
echo "=========================================="
cd Assignment1_Banking_UI
robot --outputdir results tests/TC001_BankManagerFlow.robot
cd ..

echo ""
echo "=========================================="
echo " ASSIGNMENT 2 - API Automation"
echo "=========================================="
cd Assignment2_API_Testing
robot --outputdir results tests/
cd ..

echo ""
echo "=========================================="
echo " ALL TESTS COMPLETE - Opening Reports"
echo "=========================================="
open Assignment1_Banking_UI/results/report.html
open Assignment2_API_Testing/results/report.html

echo ""
echo "Reports opened in browser. Stop screen recording now."
