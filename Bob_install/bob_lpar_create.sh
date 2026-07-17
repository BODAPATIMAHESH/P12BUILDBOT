#!/bin/bash
set -e
set -u
set -o pipefail
export PATH=/home/tcbot/.nvm/versions/node/v22.22.2/bin:/data/teams/automation/apps/nodeLatest/bin:$PATH
export BOBSHELL_API_KEY="$BOBSHELL_API_KEY"
#export BOBSHELL_API_KEY=bob_prod_bob-user_2xPHiAfBeS5VzKcmxBmYGFWQYkuBMqitK2f4nitawCCmUMP4wtMzVezWXbDLKv4nUNHSLTWGxijNPLjXddcJNac7_3pmM89eU9boGzMK5E66WpetWWeS8hYoL2sVFgWnfM7YQ
cd /home/tcbot/Bob_install/bob-lpar-provisioning/ 
bob --chat-mode=lpar-orchestrator --yolo -p "Create LPAR and install OS using  configuration at /home/tcbot/JOB_lpar_creation_BOB"

