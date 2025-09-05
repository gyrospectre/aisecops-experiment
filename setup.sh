#!/bin/sh

# Requires: Docker, uv

set -e

log () {
    echo '\n['`date "+%Y/%m/%d %H:%M:%S"`'] #--> \033[0;38;5;214m'$1'\033[0m'
}

echo Enter your Splunk IP address or hostname:
read splunk_address
echo

echo Enter your Splunk admin password:
read -s splunk_password
echo

log "Setting up Splunk MCP Server..."
if [ ! -d "splunk-mcp" ]; then
    git clone https://github.com/livehybrid/splunk-mcp
fi
cd splunk-mcp
uv sync
cd ..
export VERIFY_SSL=false

echo "Enter your Jira Cloud address (should look like "mycloudjira.atlassian.net"):"
read jira_url
echo

echo Enter your Jira username/email:
read jira_user
echo

echo Enter your Jira API Token:
read -s jira_token
echo

log "Installing Atlassian Local MCP..."
docker pull ghcr.io/sooperset/mcp-atlassian:latest

echo Enter your AbuseIPDB API key:
read -s abuseipdb_key
echo

log "Setting up AbuseIPDB MCP..."
if [ ! -d "mcp-abuseipdb" ]; then
    git clone https://github.com/n3r0-b1n4ry/mcp-abuseipdb
fi
cd mcp-abuseipdb
uv sync
uv pip install -r requirements.txt
cd ..

sed -e "s/{SPLUNK_ADDRESS}/$splunk_address/g" \
    -e "s/{SPLUNK_PASSWORD}/$splunk_password/g" \
    -e "s/{JIRA_URL}/$jira_url/g" \
    -e "s/{JIRA_USERNAME}/$jira_user/g" \
    -e "s/{JIRA_API_TOKEN}/$jira_token/g" \
    -e "s/{ABUSEIPDB_API_KEY}/$abuseipdb_key/g" \
    -e "s|{PWD}|`pwd`|g" \
    claude-desktop.template > claude_desktop_config.json

log "claude_desktop_config.json created. Add this to your Claude Desktop config, located at:"
echo "\t\t MacOS: ~/Library/Application\ Support/Claude/claude_desktop_config.json"
echo "\t\t Windows: %APPDATA%\Claude\claude_desktop_config.json"
echo
