#!/bin/bash

# ================================
# Linux Server Setup Automation
# Author: Aman Khan
# ================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Log file
LOG_FILE="./logs/setup_report.log"
DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "================================" | tee -a $LOG_FILE
echo "Server Setup Started: $DATE" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE

# ── Step 1: Update System ──
echo -e "\n${BLUE}[1/6] Updating system packages...${NC}" | tee -a $LOG_FILE
sudo apt-get update -y >> $LOG_FILE 2>&1
sudo apt-get upgrade -y >> $LOG_FILE 2>&1
echo -e "${GREEN}✅ System updated${NC}" | tee -a $LOG_FILE

# ── Step 2: Install Docker ──
echo -e "\n${BLUE}[2/6] Installing Docker...${NC}" | tee -a $LOG_FILE
if command -v docker &> /dev/null; then
    echo -e "${YELLOW}⚠️ Docker already installed${NC}" | tee -a $LOG_FILE
else
    sudo apt-get install -y docker.io >> $LOG_FILE 2>&1
    sudo systemctl start docker >> $LOG_FILE 2>&1
    sudo systemctl enable docker >> $LOG_FILE 2>&1
    echo -e "${GREEN}✅ Docker installed${NC}" | tee -a $LOG_FILE
fi

# ── Step 3: Install Git ──
echo -e "\n${BLUE}[3/6] Installing Git...${NC}" | tee -a $LOG_FILE
if command -v git &> /dev/null; then
    echo -e "${YELLOW}⚠️ Git already installed${NC}" | tee -a $LOG_FILE
else
    sudo apt-get install -y git >> $LOG_FILE 2>&1
    echo -e "${GREEN}✅ Git installed${NC}" | tee -a $LOG_FILE
fi

# ── Step 4: Create DevOps User ──
echo -e "\n${BLUE}[4/6] Creating devops user...${NC}" | tee -a $LOG_FILE
if id "devops" &> /dev/null; then
    echo -e "${YELLOW}⚠️ User devops already exists${NC}" | tee -a $LOG_FILE
else
    sudo useradd -m -s /bin/bash devops >> $LOG_FILE 2>&1
    sudo usermod -aG sudo devops >> $LOG_FILE 2>&1
    sudo usermod -aG docker devops >> $LOG_FILE 2>&1
    echo -e "${GREEN}✅ User devops created${NC}" | tee -a $LOG_FILE
fi

# ── Step 5: Configure Firewall ──
echo -e "\n${BLUE}[5/6] Configuring firewall...${NC}" | tee -a $LOG_FILE
sudo ufw allow 22/tcp >> $LOG_FILE 2>&1
sudo ufw allow 80/tcp >> $LOG_FILE 2>&1
sudo ufw allow 443/tcp >> $LOG_FILE 2>&1
sudo ufw --force enable >> $LOG_FILE 2>&1
echo -e "${GREEN}✅ Firewall configured${NC}" | tee -a $LOG_FILE

# ── Step 6: Setup Cron Job ──
echo -e "\n${BLUE}[6/6] Setting up cron job...${NC}" | tee -a $LOG_FILE
CRON_JOB="0 * * * * df -h >> /var/log/disk_usage.log"
(crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
echo -e "${GREEN}✅ Cron job configured${NC}" | tee -a $LOG_FILE

# ── Final Report ──
echo "" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE
echo "SETUP COMPLETE REPORT" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE
echo -e "${GREEN}✅ System Updated${NC}" | tee -a $LOG_FILE
echo -e "${GREEN}✅ Docker: $(docker --version)${NC}" | tee -a $LOG_FILE
echo -e "${GREEN}✅ Git: $(git --version)${NC}" | tee -a $LOG_FILE
echo -e "${GREEN}✅ DevOps user created${NC}" | tee -a $LOG_FILE
echo -e "${GREEN}✅ Firewall active${NC}" | tee -a $LOG_FILE
echo -e "${GREEN}✅ Cron job scheduled${NC}" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE
echo "Completed: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a $LOG_FILE
echo "================================" | tee -a $LOG_FILE
