#!/bin/bash
set -x
LOGFILE=/tmp/prereq_install.log
chfs -a size=+10G /opt
echo "START $(date)" | tee -a $LOGFILE
export PATH=/opt/freeware/bin:$PATH
dnf install -y rust*
dnf install -y python3-maturin
dnf install -y python3-scikit-learn
dnf install -y python3-devel
dnf install -y python3-torch
#Task: prerequisite binaries
dnf install -y gcc 
dnf install -y gcc-c++ 
dnf install -y python3.12
dnf install -y git

#Task: tcbot user account
echo "Creating user: tcbot"

# Remove user if exists (AIX uses rmuser)
if id "tcbot" >/dev/null 2>&1; then
	echo "Removing existing tcbot user..."
	rmuser -p tcbot 2>/dev/null || userdel tcbot 2>/dev/null
fi
		
# Create user (AIX uses mkuser)
echo "Creating tcbot user..."
mkuser home='/home/tcbot' shell='/bin/ksh' tcbot
		
if [ $? -eq 0 ]; then
	echo "User created: tcbot"
else
	echo "Failed to create user tcbot"
	exit 1
fi
					    
# Set password (AIX uses chpasswd or echo via passwd)
echo "Setting password for tcbot..."
echo "tcbot:buildbot@worker" | chpasswd 2>/dev/null
if [ $? -ne 0 ]; then
	# Fallback for AIX
        echo "buildbot@worker" | passwd -s tcbot 2>/dev/null || \
	printf "buildbot@worker\nbuildbot@worker\n" | passwd tcbot
fi

#Task: buildbot-worker
#su - tcbot
cd /home/tcbot
source bot-env1/bin/activate
python3.12 -m venv bot-env1 --system-site-packages
pip3.12 install service-identity --break-system-packages
pip3.12 install cbor2 --only-binary=cbor2
python3.12 -m pip install setuptools-trial
dnf install -y python3-devel openssl-devel cargo
dnf install -y python3.12-pyopenssl
dnf install -y pkg-config libffi-devel libffi libzstd-devel libzstd
python3.12 -m pip install buildbot-worker
buildbot-worker create-worker bot-worker ipds.pperf.tadn.ibm.com $worker_name $worker_passwd
buildbot-worker start bot-worker
