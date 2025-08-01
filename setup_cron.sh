#!/usr/bin/env bash

# Setup script for automated system health checks
# This script configures cron jobs for regular health monitoring

set -o errexit
set -o nounset
set -o pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEALTH_CHECK_SCRIPT="${SCRIPT_DIR}/enhanced_system_health_check.sh"
CRON_LOG_DIR="/var/log/health_checks"
BACKUP_DIR="/var/backups/health_checks"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Icons
ICON_OK="✓"
ICON_WARNING="⚠"
ICON_INFO="ℹ"

print_header() {
    echo -e "\n${BLUE}===== $1 =====${NC}"
}

print_success() {
    echo -e "${GREEN}${ICON_OK} $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}${ICON_WARNING} $1${NC}"
}

print_info() {
    echo -e "${BLUE}${ICON_INFO} $1${NC}"
}

# Check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}This script must be run as root (use sudo)${NC}" >&2
        exit 1
    fi
}

# Create necessary directories
setup_directories() {
    print_header "SETTING UP DIRECTORIES"
    
    # Create log directory
    if [[ ! -d "${CRON_LOG_DIR}" ]]; then
        mkdir -p "${CRON_LOG_DIR}"
        chmod 755 "${CRON_LOG_DIR}"
        print_success "Created log directory: ${CRON_LOG_DIR}"
    else
        print_info "Log directory already exists: ${CRON_LOG_DIR}"
    fi
    
    # Create backup directory
    if [[ ! -d "${BACKUP_DIR}" ]]; then
        mkdir -p "${BACKUP_DIR}"
        chmod 755 "${BACKUP_DIR}"
        print_success "Created backup directory: ${BACKUP_DIR}"
    else
        print_info "Backup directory already exists: ${BACKUP_DIR}"
    fi
}

# Install dependencies
install_dependencies() {
    print_header "INSTALLING DEPENDENCIES"
    
    # Detect package manager
    if command -v apt-get >/dev/null 2>&1; then
        print_info "Detected APT package manager (Debian/Ubuntu)"
        apt-get update -qq
        apt-get install -y bc net-tools mailutils logrotate
        print_success "Dependencies installed via APT"
    elif command -v yum >/dev/null 2>&1; then
        print_info "Detected YUM package manager (RHEL/CentOS)"
        yum install -y bc net-tools mailx logrotate
        print_success "Dependencies installed via YUM"
    elif command -v dnf >/dev/null 2>&1; then
        print_info "Detected DNF package manager (Fedora)"
        dnf install -y bc net-tools mailx logrotate
        print_success "Dependencies installed via DNF"
    else
        print_warning "Package manager not detected. Please install manually: bc, net-tools, mail utilities"
    fi
}

# Setup logrotate configuration
setup_logrotate() {
    print_header "CONFIGURING LOG ROTATION"
    
    local logrotate_config="/etc/logrotate.d/system-health-check"
    
    cat > "${logrotate_config}" << 'EOF'
/var/log/system_health.log /var/log/health_checks/*.log {
    daily
    rotate 30
    compress
    delaycompress
    missingok
    notifempty
    create 644 root root
    postrotate
        # Optional: restart rsyslog if needed
        # systemctl reload rsyslog > /dev/null 2>&1 || true
    endscript
}
EOF
    
    print_success "Logrotate configuration created: ${logrotate_config}"
}

# Setup cron jobs
setup_cron_jobs() {
    print_header "CONFIGURING CRON JOBS"
    
    # Backup existing crontab
    local backup_file="${BACKUP_DIR}/crontab_backup_$(date +%Y%m%d_%H%M%S)"
    crontab -l > "${backup_file}" 2>/dev/null || echo "# No existing crontab" > "${backup_file}"
    print_info "Existing crontab backed up to: ${backup_file}"
    
    # Create temporary cron file
    local temp_cron="/tmp/health_check_cron_$$"
    
    # Get existing crontab (if any)
    crontab -l 2>/dev/null > "${temp_cron}" || echo "# Health Check Cron Jobs" > "${temp_cron}"
    
    # Remove any existing health check entries
    sed -i '/# System Health Check/d' "${temp_cron}"
    sed -i '/enhanced_system_health_check.sh/d' "${temp_cron}"
    
    # Add new cron jobs
    cat >> "${temp_cron}" << EOF

# System Health Check - Enhanced Monitoring
# Daily full health check at 6:00 AM
0 6 * * * ${HEALTH_CHECK_SCRIPT} --log-only > ${CRON_LOG_DIR}/daily_health_\$(date +\%Y\%m\%d).log 2>&1

# Hourly quick health check during business hours (9 AM - 6 PM, Mon-Fri)
0 9-18 * * 1-5 ${HEALTH_CHECK_SCRIPT} --quick --quiet >> ${CRON_LOG_DIR}/hourly_health.log 2>&1

# Weekly comprehensive report on Mondays at 8:00 AM
0 8 * * 1 ${HEALTH_CHECK_SCRIPT} > ${CRON_LOG_DIR}/weekly_health_\$(date +\%Y\%m\%d).log 2>&1

# Monthly system summary on the 1st at 7:00 AM
0 7 1 * * ${HEALTH_CHECK_SCRIPT} > ${CRON_LOG_DIR}/monthly_health_\$(date +\%Y\%m\%d).log 2>&1 && cp ${CRON_LOG_DIR}/monthly_health_\$(date +\%Y\%m\%d).log ${BACKUP_DIR}/

EOF
    
    # Install new crontab
    crontab "${temp_cron}"
    rm -f "${temp_cron}"
    
    print_success "Cron jobs configured successfully"
    
    # Display configured jobs
    print_info "Configured cron jobs:"
    echo -e "${BLUE}"
    crontab -l | grep -A 10 "System Health Check"
    echo -e "${NC}"
}

# Create email notification script
create_email_script() {
    print_header "CREATING EMAIL NOTIFICATION SCRIPT"
    
    local email_script="${SCRIPT_DIR}/send_health_alert.sh"
    
    cat > "${email_script}" << 'EOF'
#!/usr/bin/env bash

# Email notification script for health check alerts
# Usage: ./send_health_alert.sh <log_file> <subject>

set -o errexit
set -o nounset

LOG_FILE="${1:-/var/log/system_health.log}"
SUBJECT="${2:-System Health Alert}"
RECIPIENTS="${3:-admin@localhost}"

# Check if log file exists
if [[ ! -f "${LOG_FILE}" ]]; then
    echo "Log file not found: ${LOG_FILE}" >&2
    exit 1
fi

# Check if mail command is available
if ! command -v mail >/dev/null 2>&1; then
    echo "Mail command not available. Please install mailutils or mailx." >&2
    exit 1
fi

# Extract summary from log file
SUMMARY=$(tail -50 "${LOG_FILE}" | grep -A 20 "HEALTH CHECK SUMMARY" || echo "No summary available")

# Create email body
EMAIL_BODY=$(cat << EOL
System Health Check Report
==========================

Hostname: $(hostname -f)
Timestamp: $(date)
Log File: ${LOG_FILE}

Summary:
--------
${SUMMARY}

Full report is attached or available in the log file.

This is an automated message from the system health monitoring service.
EOL
)

# Send email
echo "${EMAIL_BODY}" | mail -s "${SUBJECT}" "${RECIPIENTS}"

echo "Email notification sent to: ${RECIPIENTS}"
EOF
    
    chmod +x "${email_script}"
    print_success "Email notification script created: ${email_script}"
}

# Create monitoring dashboard script
create_dashboard_script() {
    print_header "CREATING MONITORING DASHBOARD"
    
    local dashboard_script="${SCRIPT_DIR}/health_dashboard.sh"
    
    cat > "${dashboard_script}" << 'EOF'
#!/usr/bin/env bash

# Simple web dashboard for health check results
# Generates HTML report from health check logs

set -o errexit
set -o nounset

LOG_DIR="/var/log/health_checks"
OUTPUT_FILE="/var/www/html/health_dashboard.html"
REFRESH_INTERVAL=300  # 5 minutes

# Create HTML dashboard
create_dashboard() {
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    cat > "${OUTPUT_FILE}" << EOL
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="refresh" content="${REFRESH_INTERVAL}">
    <title>System Health Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        .header { background-color: #2c3e50; color: white; padding: 20px; border-radius: 5px; }
        .status-ok { color: #27ae60; }
        .status-warning { color: #f39c12; }
        .status-critical { color: #e74c3c; }
        .card { background: white; margin: 20px 0; padding: 20px; border-radius: 5px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .log-entry { font-family: monospace; background: #ecf0f1; padding: 10px; margin: 5px 0; border-radius: 3px; }
        .timestamp { color: #7f8c8d; font-size: 0.9em; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🏥 System Health Dashboard</h1>
            <p>Last Updated: ${timestamp}</p>
            <p>Auto-refresh every ${REFRESH_INTERVAL} seconds</p>
        </div>
        
        <div class="card">
            <h2>📊 Latest Health Check Results</h2>
EOL

    # Add latest health check results
    if [[ -f "${LOG_DIR}/daily_health_$(date +%Y%m%d).log" ]]; then
        echo "<h3>Today's Health Check</h3>" >> "${OUTPUT_FILE}"
        echo "<div class='log-entry'>" >> "${OUTPUT_FILE}"
        tail -50 "${LOG_DIR}/daily_health_$(date +%Y%m%d).log" | sed 's/</\&lt;/g; s/>/\&gt;/g' >> "${OUTPUT_FILE}"
        echo "</div>" >> "${OUTPUT_FILE}"
    fi
    
    # Add recent hourly checks
    if [[ -f "${LOG_DIR}/hourly_health.log" ]]; then
        echo "<h3>Recent Hourly Checks</h3>" >> "${OUTPUT_FILE}"
        echo "<div class='log-entry'>" >> "${OUTPUT_FILE}"
        tail -20 "${LOG_DIR}/hourly_health.log" | sed 's/</\&lt;/g; s/>/\&gt;/g' >> "${OUTPUT_FILE}"
        echo "</div>" >> "${OUTPUT_FILE}"
    fi
    
    cat >> "${OUTPUT_FILE}" << EOL
        </div>
        
        <div class="card">
            <h2>📈 System Status Overview</h2>
            <p>For detailed information, check the log files in ${LOG_DIR}</p>
        </div>
        
        <div class="timestamp">
            Generated by System Health Monitoring at ${timestamp}
        </div>
    </div>
</body>
</html>
EOL
    
    echo "Dashboard updated: ${OUTPUT_FILE}"
}

# Main execution
if [[ -d "/var/www/html" ]]; then
    create_dashboard
else
    echo "Web directory not found. Dashboard not created."
fi
EOF
    
    chmod +x "${dashboard_script}"
    print_success "Dashboard script created: ${dashboard_script}"
}

# Create uninstall script
create_uninstall_script() {
    print_header "CREATING UNINSTALL SCRIPT"
    
    local uninstall_script="${SCRIPT_DIR}/uninstall_health_check.sh"
    
    cat > "${uninstall_script}" << 'EOF'
#!/usr/bin/env bash

# Uninstall script for system health check automation

set -o errexit
set -o nounset

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}Uninstalling System Health Check automation...${NC}"

# Remove cron jobs
echo "Removing cron jobs..."
crontab -l 2>/dev/null | grep -v "enhanced_system_health_check.sh" | crontab - || true
echo -e "${GREEN}Cron jobs removed${NC}"

# Remove logrotate configuration
if [[ -f "/etc/logrotate.d/system-health-check" ]]; then
    rm -f "/etc/logrotate.d/system-health-check"
    echo -e "${GREEN}Logrotate configuration removed${NC}"
fi

# Ask about log files
read -p "Remove log files? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf /var/log/health_checks
    rm -f /var/log/system_health.log*
    echo -e "${GREEN}Log files removed${NC}"
fi

# Ask about backup files
read -p "Remove backup files? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf /var/backups/health_checks
    echo -e "${GREEN}Backup files removed${NC}"
fi

echo -e "${GREEN}Uninstallation completed${NC}"
EOF
    
    chmod +x "${uninstall_script}"
    print_success "Uninstall script created: ${uninstall_script}"
}

# Display setup summary
show_summary() {
    print_header "SETUP SUMMARY"
    
    print_success "System health check automation has been configured successfully!"
    
    echo -e "\n${BLUE}Configured Components:${NC}"
    echo -e "  • Health check script: ${HEALTH_CHECK_SCRIPT}"
    echo -e "  • Configuration file: ${SCRIPT_DIR}/health_check.conf"
    echo -e "  • Log directory: ${CRON_LOG_DIR}"
    echo -e "  • Backup directory: ${BACKUP_DIR}"
    echo -e "  • Email notification script: ${SCRIPT_DIR}/send_health_alert.sh"
    echo -e "  • Dashboard script: ${SCRIPT_DIR}/health_dashboard.sh"
    echo -e "  • Uninstall script: ${SCRIPT_DIR}/uninstall_health_check.sh"
    
    echo -e "\n${BLUE}Scheduled Jobs:${NC}"
    echo -e "  • Daily full check: 6:00 AM"
    echo -e "  • Hourly quick checks: 9 AM - 6 PM (Mon-Fri)"
    echo -e "  • Weekly report: Monday 8:00 AM"
    echo -e "  • Monthly summary: 1st of month 7:00 AM"
    
    echo -e "\n${BLUE}Next Steps:${NC}"
    echo -e "  1. Review and customize ${SCRIPT_DIR}/health_check.conf"
    echo -e "  2. Test the health check: sudo ${HEALTH_CHECK_SCRIPT}"
    echo -e "  3. Configure email notifications if needed"
    echo -e "  4. Monitor logs in ${CRON_LOG_DIR}"
    
    echo -e "\n${YELLOW}Note: The first scheduled check will run tomorrow at 6:00 AM${NC}"
}

# Main execution
main() {
    echo -e "${BLUE}System Health Check Setup Script${NC}"
    echo -e "${BLUE}=================================${NC}"
    
    check_root
    setup_directories
    install_dependencies
    setup_logrotate
    setup_cron_jobs
    create_email_script
    create_dashboard_script
    create_uninstall_script
    show_summary
    
    print_success "Setup completed successfully!"
}

# Run main function
main "$@"