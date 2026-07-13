#!/bin/bash

set -x
exec > >(tee -a /tmp/prereq_install.log) 2>&1
#Task: lpar registration.
if command -v yum >/dev/null 2>&1; then
wget --user $user --password $ftp_passwd  -O ibm-rhsm.sh ftp://ftp3.linux.ibm.com/redhat/ibm-rhsm.sh
chmod 755 ibm-rhsm.sh
yes y | FTP3USER=$user FTP3PASS=$ftp_passwd ./ibm-rhsm.sh --register

echo "Checking repos..."
dnf repolist

echo "Checking subscription..."
subscription-manager status
fi
#Task: prerequisite binaries
if command -v yum >/dev/null 2>&1; then
	yum install -y gcc
	yum install -y g++
	yum install -y python3.12
	yum install -y git
	yum install -y bzip2
elif command -v dnf >/dev/null 2>&1; then
	dnf install -y gcc 
	dnf install -y g++
	dnf install -y python3.12
	dnf install -y git
else
        echo "Package manager not supported!"
	exit 1
fi

#Task: firewall setup

set -e

echo "Checking if firewalld is installed..."
if ! command -v firewall-cmd >/dev/null 2>&1; then
	echo "firewalld not found. Installing..."
	if command -v yum >/dev/null 2>&1; then
		yum install -y firewalld
	elif command -v dnf >/dev/null 2>&1; then
		dnf install -y firewalld
	elif command -v zypper >/dev/null 2>&1; then
		zypper install -y firewalld
	else
		echo "Package manager not supported!"
		exit 1
	fi
fi

echo "Enabling firewalld service..."
systemctl enable firewalld

echo "Starting firewalld service..."
systemctl start firewalld

echo "Reloading firewalld..."
firewall-cmd --reload

echo "Firewalld status:"
systemctl status firewalld --no-pager

echo "Firewalld successfully enabled and started."

#Task: gcc15 and binutils2.45 install with prefix /opt/gcc-15 and /opt/binutils-2.45
mkdir gnu-tools
cd gnu-tools
wget https://gcc.gnu.org/pub/gcc/snapshots/15-20250503/gcc-15-20250503.tar.xz
tar -xf gcc-15-20250503.tar.xz
cd gcc-15-20250503/
./contrib/download_prerequisites
cd ../
mkdir gcc-15-build
cd gcc-15-build
mkdir -p /opt/gcc-15
./../gcc-15-20250503/configure --prefix=/opt/gcc-15 --enable-languages=c,c++ --disable-multilib
make -j16
make install -j16

cd /root/gnu-tools
mkdir -p /opt/binutils-2.45
wget https://ftp.gnu.org/gnu/binutils/binutils-2.45.tar.xz
tar -xf binutils-2.45.tar.xz
cd binutils-2.45
./configure --prefix=/opt/binutils-2.45
make -j16
make install -j16

export PATH=/opt/gcc-15/bin:/opt/binutils-2.45/bin:$PATH

#Task: install perf and nmon
if command -v yum >/dev/null 2>&1; then
	yum install -y perf nmon
elif command -v dnf >/dev/null 2>&1; then
	dnf install -y perf nmon
else
	echo "Unsupported OS for perf/nmon installation!"
fi

#Task: tcbot user account
echo "Creating user: tcbot"

# Create user if not exists
if ! id "tcbot" >/dev/null 2>&1; then
	useradd -m -s /bin/bash "tcbot"
	echo "User created: tcbot"
else
	echo "User already exists: tcbot"
fi

echo "Setting password for tcbot"
echo "tcbot:buildbot@worker" | chpasswd

echo "Adding user to sudoers"
# Create sudoers entry
echo "tcbot ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/tcbot

# Fix permissions
chmod 440 /etc/sudoers.d/tcbot

echo "User tcbot created, password updated, and sudo permissions granted."

#Task: buildbot-worker
#su - tcbot
cd /home/tcbot
python3 -m venv bot-env
source bot-env/bin/activate
pip install setuptools-trial
if command -v yum >/dev/null 2>&1; then
	yum install -y gcc-c++ python3-devel libffi-devel openssl-devel rustc cargo
elif command -v dnf >/dev/null 2>&1; then
	dnf install -y gcc-c++ python3-devel libffi-devel openssl-devel rustc cargo
fi
pip install buildbot-worker
buildbot-worker create-worker bot-worker ipds.pperf.tadn.ibm.com $worker_name $worker_passwd
buildbot-worker start bot-worker
