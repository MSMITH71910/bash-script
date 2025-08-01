#!/usr/bin/env bash

# Enhanced System Health Check Script
# Author: System Administrator
# Version: 2.0
# Purpose: Comprehensive system monitoring and health assessment tool
# Features: Advanced monitoring, security auditing, performance analysis, and alerting
# Dependencies: bc, systemd, procfs, sysfs

# Strict error handling and debugging options
set -o errexit    # Exit on any command failure
set -o nounset    # Exit on undefined variables
set -o pipefail   # Exit on pipe failures
set -o errtrace   # Enable error tracing

# Script metadata
readonly SCRIPT_NAME="$(basename "${0}")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_VERSION="2.0"
readonly TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

# Configuration - Easily modifiable thresholds
readonly DISK_WARNING=80        # Disk usage % warning threshold
readonly DISK_CRITICAL=90       # Disk usage % critical threshold
readonly LOAD_WARNING=0.7       # Load average warning threshold (per core)
readonly LOAD_CRITICAL=1.0      # Load average critical threshold (per core)
readonly MEM_WARNING=80         # Memory usage % warning threshold
readonly MEM_CRITICAL=90        # Memory usage % critical threshold
readonly SWAP_WARNING=50        # Swap usage % warning threshold
readonly INODE_WARNING=80       # Inode usage % warning threshold
readonly TEMP_WARNING=70        # CPU temperature warning (Celsius)
readonly TEMP_CRITICAL=85       # CPU temperature critical (Celsius)

# Logging configuration
readonly LOG_DIR="/var/log"
readonly LOG_FILE="${LOG_DIR}/system_health.log"
readonly MAX_LOG_SIZE=10485760  # 10MB in bytes

# Color definitions for enhanced output (not readonly to allow disabling)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

# Status icons for better visual feedback
readonly ICON_OK="✓"
readonly ICON_WARNING="⚠"
readonly ICON_CRITICAL="✗"
readonly ICON_INFO="ℹ"

# Global variables for tracking issues
declare -i WARNING_COUNT=0
declare -i CRITICAL_COUNT=0
declare -a WARNINGS=()
declare -a CRITICALS=()

# Error handling function
error_handler() {
    local line_no=$1
    local error_code=$2
    echo -e "${RED}${ICON_CRITICAL} Error occurred in ${SCRIPT_NAME} at line ${line_no}: exit code ${error_code}${NC}" >&2
    log_message "ERROR" "Script failed at line ${line_no} with exit code ${error_code}"
    exit "${error_code}"
}

# Set up error trap
trap 'error_handler ${LINENO} $?' ERR

# Logging function with rotation
log_message() {
    local level="$1"
    local message="$2"
    local log_entry="[${TIMESTAMP}] [${level}] ${message}"
    
    # Try to create log directory if it doesn't exist and we have permissions
    if [[ ! -d "${LOG_DIR}" ]] && [[ -w "$(dirname "${LOG_DIR}")" ]]; then
        mkdir -p "${LOG_DIR}" 2>/dev/null || true
    fi
    
    # Only try to write to log if we have write permissions
    if [[ -w "${LOG_DIR}" ]] || [[ -w "${LOG_FILE}" ]] 2>/dev/null; then
        # Rotate log if it's too large
        if [[ -f "${LOG_FILE}" ]] && [[ $(stat -c%s "${LOG_FILE}" 2>/dev/null || echo 0) -gt ${MAX_LOG_SIZE} ]]; then
            mv "${LOG_FILE}" "${LOG_FILE}.old" 2>/dev/null || true
        fi
        echo "${log_entry}" >> "${LOG_FILE}" 2>/dev/null || true
    fi
}

# Enhanced header function with better formatting
print_header() {
    local title="$1"
    local width=60
    local padding=$(( (width - ${#title} - 2) / 2 ))
    
    echo
    printf "${BLUE}%*s${NC}\n" $width | tr ' ' '='
    printf "${BLUE}%*s %s %*s${NC}\n" $padding "" "$title" $padding ""
    printf "${BLUE}%*s${NC}\n" $width | tr ' ' '='
}

# Function to add warnings and criticals to arrays
add_warning() {
    local message="$1"
    WARNINGS+=("$message")
    ((WARNING_COUNT++))
    log_message "WARNING" "$message"
}

add_critical() {
    local message="$1"
    CRITICALS+=("$message")
    ((CRITICAL_COUNT++))
    log_message "CRITICAL" "$message"
}

# Enhanced system information gathering
get_system_info() {
    print_header "SYSTEM INFORMATION"
    
    echo -e "${CYAN}${ICON_INFO} Hostname:${NC} $(hostname -f 2>/dev/null || hostname)"
    echo -e "${CYAN}${ICON_INFO} Kernel:${NC} $(uname -r)"
    
    # OS Information with better detection
    if [[ -f /etc/os-release ]]; then
        local os_name
        os_name=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d'"' -f2)
        echo -e "${CYAN}${ICON_INFO} OS:${NC} ${os_name}"
    elif [[ -f /etc/redhat-release ]]; then
        echo -e "${CYAN}${ICON_INFO} OS:${NC} $(cat /etc/redhat-release)"
    else
        echo -e "${CYAN}${ICON_INFO} OS:${NC} $(uname -s) $(uname -r)"
    fi
    
    echo -e "${CYAN}${ICON_INFO} Architecture:${NC} $(uname -m)"
    echo -e "${CYAN}${ICON_INFO} Uptime:${NC} $(uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1}')"
    echo -e "${CYAN}${ICON_INFO} Current Time:${NC} ${TIMESTAMP}"
    echo -e "${CYAN}${ICON_INFO} Users Logged In:${NC} $(who | wc -l)"
    echo -e "${CYAN}${ICON_INFO} Last Boot:${NC} $(who -b 2>/dev/null | awk '{print $3, $4}' || uptime -s 2>/dev/null || echo "Unknown")"
}

# Enhanced CPU monitoring with temperature
check_cpu() {
    print_header "CPU MONITORING"
    
    local cores
    cores=$(nproc)
    echo -e "${CYAN}${ICON_INFO} CPU Cores:${NC} ${cores}"
    
    # CPU Model
    local cpu_model
    cpu_model=$(grep "model name" /proc/cpuinfo | head -1 | cut -d':' -f2 | sed 's/^ *//')
    echo -e "${CYAN}${ICON_INFO} CPU Model:${NC} ${cpu_model}"
    
    # Load averages
    local load_1min load_5min load_15min
    read -r load_1min load_5min load_15min < <(awk '{print $1, $2, $3}' /proc/loadavg)
    
    local load_per_core_1min load_per_core_5min load_per_core_15min
    load_per_core_1min=$(awk -v c="${cores}" -v l="${load_1min}" 'BEGIN {printf "%.2f", l/c}')
    load_per_core_5min=$(awk -v c="${cores}" -v l="${load_5min}" 'BEGIN {printf "%.2f", l/c}')
    load_per_core_15min=$(awk -v c="${cores}" -v l="${load_15min}" 'BEGIN {printf "%.2f", l/c}')
    
    # Check load averages against thresholds
    if (( $(echo "${load_per_core_15min} > ${LOAD_CRITICAL}" | bc -l) )); then
        echo -e "${RED}${ICON_CRITICAL} Load Average (15min):${NC} ${load_15min} (${load_per_core_15min}/core) - CRITICAL"
        add_critical "High load average: ${load_15min} (${load_per_core_15min}/core)"
    elif (( $(echo "${load_per_core_15min} > ${LOAD_WARNING}" | bc -l) )); then
        echo -e "${YELLOW}${ICON_WARNING} Load Average (15min):${NC} ${load_15min} (${load_per_core_15min}/core) - WARNING"
        add_warning "High load average: ${load_15min} (${load_per_core_15min}/core)"
    else
        echo -e "${GREEN}${ICON_OK} Load Average (15min):${NC} ${load_15min} (${load_per_core_15min}/core)"
    fi
    
    echo -e "${CYAN}${ICON_INFO} Load Average (1min):${NC} ${load_1min} (${load_per_core_1min}/core)"
    echo -e "${CYAN}${ICON_INFO} Load Average (5min):${NC} ${load_5min} (${load_per_core_5min}/core)"
    
    # CPU Temperature (if available)
    check_cpu_temperature
    
    # CPU Usage percentage
    local cpu_usage
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | sed 's/%us,//' 2>/dev/null || echo "N/A")
    if [[ "${cpu_usage}" != "N/A" ]]; then
        echo -e "${CYAN}${ICON_INFO} CPU Usage:${NC} ${cpu_usage}%"
    fi
}

# CPU Temperature monitoring
check_cpu_temperature() {
    local temp_files=("/sys/class/thermal/thermal_zone*/temp" "/sys/devices/platform/coretemp.*/hwmon/hwmon*/temp*_input")
    local max_temp=0
    local temp_found=false
    
    for pattern in "${temp_files[@]}"; do
        for temp_file in ${pattern}; do
            if [[ -r "${temp_file}" ]]; then
                local temp_millic
                temp_millic=$(cat "${temp_file}" 2>/dev/null || echo "0")
                local temp_celsius=$((temp_millic / 1000))
                
                if [[ ${temp_celsius} -gt ${max_temp} ]]; then
                    max_temp=${temp_celsius}
                fi
                temp_found=true
            fi
        done
    done
    
    if [[ "${temp_found}" == true ]] && [[ ${max_temp} -gt 0 ]]; then
        if [[ ${max_temp} -ge ${TEMP_CRITICAL} ]]; then
            echo -e "${RED}${ICON_CRITICAL} CPU Temperature:${NC} ${max_temp}°C - CRITICAL"
            add_critical "CPU temperature critical: ${max_temp}°C"
        elif [[ ${max_temp} -ge ${TEMP_WARNING} ]]; then
            echo -e "${YELLOW}${ICON_WARNING} CPU Temperature:${NC} ${max_temp}°C - WARNING"
            add_warning "CPU temperature high: ${max_temp}°C"
        else
            echo -e "${GREEN}${ICON_OK} CPU Temperature:${NC} ${max_temp}°C"
        fi
    fi
}

# Enhanced memory monitoring with swap analysis
check_memory() {
    print_header "MEMORY ANALYSIS"
    
    # Parse memory information
    local mem_total mem_available mem_used mem_free mem_buffers mem_cached
    local swap_total swap_used swap_free
    
    while IFS=: read -r key value; do
        case "${key}" in
            "MemTotal") mem_total=$((${value// kB/} / 1024)) ;;
            "MemAvailable") mem_available=$((${value// kB/} / 1024)) ;;
            "MemFree") mem_free=$((${value// kB/} / 1024)) ;;
            "Buffers") mem_buffers=$((${value// kB/} / 1024)) ;;
            "Cached") mem_cached=$((${value// kB/} / 1024)) ;;
            "SwapTotal") swap_total=$((${value// kB/} / 1024)) ;;
            "SwapFree") swap_free=$((${value// kB/} / 1024)) ;;
        esac
    done < /proc/meminfo
    
    mem_used=$((mem_total - mem_available))
    swap_used=$((swap_total - swap_free))
    
    local mem_percent swap_percent
    mem_percent=$(awk -v u="${mem_used}" -v t="${mem_total}" 'BEGIN {printf "%.1f", (u/t)*100}')
    
    echo -e "${CYAN}${ICON_INFO} Total Memory:${NC} ${mem_total}MB"
    echo -e "${CYAN}${ICON_INFO} Available Memory:${NC} ${mem_available}MB"
    echo -e "${CYAN}${ICON_INFO} Buffers/Cache:${NC} $((mem_buffers + mem_cached))MB"
    
    # Memory usage assessment
    if (( $(echo "${mem_percent} > ${MEM_CRITICAL}" | bc -l) )); then
        echo -e "${RED}${ICON_CRITICAL} Memory Usage:${NC} ${mem_percent}% (${mem_used}MB/${mem_total}MB) - CRITICAL"
        add_critical "Memory usage critical: ${mem_percent}%"
    elif (( $(echo "${mem_percent} > ${MEM_WARNING}" | bc -l) )); then
        echo -e "${YELLOW}${ICON_WARNING} Memory Usage:${NC} ${mem_percent}% (${mem_used}MB/${mem_total}MB) - WARNING"
        add_warning "Memory usage high: ${mem_percent}%"
    else
        echo -e "${GREEN}${ICON_OK} Memory Usage:${NC} ${mem_percent}% (${mem_used}MB/${mem_total}MB)"
    fi
    
    # Swap analysis
    if [[ ${swap_total} -gt 0 ]]; then
        swap_percent=$(awk -v u="${swap_used}" -v t="${swap_total}" 'BEGIN {printf "%.1f", (u/t)*100}')
        
        if (( $(echo "${swap_percent} > ${SWAP_WARNING}" | bc -l) )); then
            echo -e "${YELLOW}${ICON_WARNING} Swap Usage:${NC} ${swap_percent}% (${swap_used}MB/${swap_total}MB) - WARNING"
            add_warning "Swap usage high: ${swap_percent}%"
        else
            echo -e "${GREEN}${ICON_OK} Swap Usage:${NC} ${swap_percent}% (${swap_used}MB/${swap_total}MB)"
        fi
    else
        echo -e "${CYAN}${ICON_INFO} Swap:${NC} Not configured"
    fi
    
    # Top memory consuming processes
    echo -e "\n${PURPLE}Top 5 Memory Consuming Processes:${NC}"
    ps aux --sort=-%mem | head -6 | tail -5 | while read -r line; do
        echo -e "${CYAN}  ${line}${NC}"
    done
}

# Enhanced disk monitoring with inode checking
check_disk_usage() {
    print_header "DISK SPACE ANALYSIS"
    
    # Get all mounted filesystems
    while read -r filesystem size used avail use_percent mount_point; do
        # Skip special filesystems
        case "${filesystem}" in
            tmpfs|devtmpfs|udev|proc|sys|dev|run) continue ;;
        esac
        
        # Remove % from use_percent
        local use_num="${use_percent%\%}"
        
        # Disk space assessment
        if [[ ${use_num} -ge ${DISK_CRITICAL} ]]; then
            echo -e "${RED}${ICON_CRITICAL} ${mount_point}:${NC} ${use_percent} used (${used}/${size}) - CRITICAL"
            add_critical "Disk space critical on ${mount_point}: ${use_percent} used"
        elif [[ ${use_num} -ge ${DISK_WARNING} ]]; then
            echo -e "${YELLOW}${ICON_WARNING} ${mount_point}:${NC} ${use_percent} used (${used}/${size}) - WARNING"
            add_warning "Disk space high on ${mount_point}: ${use_percent} used"
        else
            echo -e "${GREEN}${ICON_OK} ${mount_point}:${NC} ${use_percent} used (${used}/${size})"
        fi
        
        # Check inode usage
        local inode_info
        inode_info=$(df -i "${mount_point}" 2>/dev/null | tail -1)
        if [[ -n "${inode_info}" ]]; then
            local inode_use_percent
            inode_use_percent=$(echo "${inode_info}" | awk '{print $5}' | sed 's/%//')
            
            # Only check if inode_use_percent is a valid number
            if [[ "${inode_use_percent}" =~ ^[0-9]+$ ]] && [[ ${inode_use_percent} -ge ${INODE_WARNING} ]]; then
                echo -e "${YELLOW}${ICON_WARNING}   Inodes:${NC} ${inode_use_percent}% used - WARNING"
                add_warning "Inode usage high on ${mount_point}: ${inode_use_percent}%"
            fi
        fi
        
    done < <(df -h | grep -E '^/dev/')
    
    # Show largest directories in root filesystem
    echo -e "\n${PURPLE}Largest Directories in Root Filesystem:${NC}"
    du -h --max-depth=1 / 2>/dev/null | sort -hr | head -5 | while read -r size dir; do
        echo -e "${CYAN}  ${size}\t${dir}${NC}"
    done 2>/dev/null || echo -e "${YELLOW}  Unable to analyze directory sizes${NC}"
}

# Enhanced service monitoring with dependency checking
check_services() {
    print_header "SERVICE STATUS MONITORING"
    
    # Define critical services to monitor (only check what's actually available)
    local critical_services=("systemd-logind" "dbus")
    local optional_services=("sshd" "ssh" "nginx" "apache2" "httpd" "postfix" "dovecot" "mysql" "mariadb" "postgresql" "docker" "fail2ban")
    
    echo -e "${BOLD}Critical Services:${NC}"
    for service in "${critical_services[@]}"; do
        check_service_status "${service}" "critical"
    done
    
    echo -e "\n${BOLD}Optional Services:${NC}"
    for service in "${optional_services[@]}"; do
        if systemctl list-unit-files "${service}.service" &>/dev/null; then
            check_service_status "${service}" "optional"
        fi
    done
    
    # Show failed services
    local failed_services
    failed_services=$(systemctl --failed --no-legend --no-pager 2>/dev/null | wc -l)
    if [[ ${failed_services} -gt 0 ]]; then
        echo -e "\n${RED}${ICON_CRITICAL} Failed Services: ${failed_services}${NC}"
        systemctl --failed --no-legend --no-pager 2>/dev/null | while read -r line; do
            echo -e "${RED}  ${line}${NC}"
        done
        add_critical "${failed_services} services in failed state"
    else
        echo -e "\n${GREEN}${ICON_OK} No failed services detected${NC}"
    fi
}

# Helper function to check individual service status
check_service_status() {
    local service="$1"
    local importance="$2"
    
    if systemctl is-active --quiet "${service}"; then
        local status
        status=$(systemctl is-enabled "${service}" 2>/dev/null || echo "unknown")
        echo -e "${GREEN}${ICON_OK} ${service}:${NC} Active (${status})"
    else
        if [[ "${importance}" == "critical" ]]; then
            echo -e "${RED}${ICON_CRITICAL} ${service}:${NC} Inactive"
            add_critical "Critical service ${service} is inactive"
        else
            echo -e "${YELLOW}${ICON_WARNING} ${service}:${NC} Inactive"
            add_warning "Service ${service} is inactive"
        fi
    fi
}

# Comprehensive security audit
security_audit() {
    print_header "SECURITY AUDIT"
    
    # SSH Configuration Analysis
    echo -e "${BOLD}SSH Security:${NC}"
    check_ssh_security
    
    # File Permission Checks
    echo -e "\n${BOLD}File Permissions:${NC}"
    check_file_permissions
    
    # User Account Security
    echo -e "\n${BOLD}User Account Security:${NC}"
    check_user_security
    
    # Network Security
    echo -e "\n${BOLD}Network Security:${NC}"
    check_network_security
    
    # System Updates
    echo -e "\n${BOLD}System Updates:${NC}"
    check_system_updates
}

# SSH security configuration check
check_ssh_security() {
    if command -v sshd >/dev/null 2>&1; then
        local ssh_config
        ssh_config=$(sshd -T 2>/dev/null)
        
        # Root login check
        local permit_root
        permit_root=$(echo "${ssh_config}" | grep "permitrootlogin" | awk '{print $2}')
        case "${permit_root}" in
            "no"|"prohibit-password")
                echo -e "${GREEN}${ICON_OK} SSH Root Login:${NC} Restricted (${permit_root})"
                ;;
            *)
                echo -e "${RED}${ICON_CRITICAL} SSH Root Login:${NC} Permitted (${permit_root})"
                add_critical "SSH root login is permitted"
                ;;
        esac
        
        # Password authentication check
        local password_auth
        password_auth=$(echo "${ssh_config}" | grep "passwordauthentication" | awk '{print $2}')
        if [[ "${password_auth}" == "no" ]]; then
            echo -e "${GREEN}${ICON_OK} SSH Password Auth:${NC} Disabled"
        else
            echo -e "${YELLOW}${ICON_WARNING} SSH Password Auth:${NC} Enabled"
            add_warning "SSH password authentication is enabled"
        fi
        
        # SSH Protocol version
        local protocol
        protocol=$(echo "${ssh_config}" | grep "protocol" | awk '{print $2}' || echo "2")
        if [[ "${protocol}" == "2" ]]; then
            echo -e "${GREEN}${ICON_OK} SSH Protocol:${NC} Version 2"
        else
            echo -e "${YELLOW}${ICON_WARNING} SSH Protocol:${NC} Version ${protocol}"
            add_warning "SSH protocol version is not 2"
        fi
    else
        echo -e "${YELLOW}${ICON_WARNING} SSH:${NC} Not installed or not accessible"
    fi
}

# File permission security checks
check_file_permissions() {
    # World-writable files in system directories
    local ww_files
    ww_files=$(find /etc /var/log /usr/bin /usr/sbin -xdev -type f -perm -0002 2>/dev/null | wc -l)
    if [[ ${ww_files} -gt 0 ]]; then
        echo -e "${YELLOW}${ICON_WARNING} World-writable files:${NC} ${ww_files} found in system directories"
        add_warning "${ww_files} world-writable files in system directories"
    else
        echo -e "${GREEN}${ICON_OK} World-writable files:${NC} None found in system directories"
    fi
    
    # SUID/SGID files check
    local suid_files
    suid_files=$(find /usr /bin /sbin -xdev -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | wc -l)
    echo -e "${CYAN}${ICON_INFO} SUID/SGID files:${NC} ${suid_files} found"
    
    # Check critical file permissions
    local critical_files=("/etc/passwd" "/etc/shadow" "/etc/sudoers")
    for file in "${critical_files[@]}"; do
        if [[ -f "${file}" ]]; then
            local perms
            perms=$(stat -c "%a" "${file}" 2>/dev/null)
            case "${file}" in
                "/etc/shadow")
                    if [[ "${perms}" == "640" ]] || [[ "${perms}" == "600" ]]; then
                        echo -e "${GREEN}${ICON_OK} ${file}:${NC} Secure permissions (${perms})"
                    else
                        echo -e "${YELLOW}${ICON_WARNING} ${file}:${NC} Insecure permissions (${perms})"
                        add_warning "${file} has insecure permissions: ${perms}"
                    fi
                    ;;
                *)
                    echo -e "${CYAN}${ICON_INFO} ${file}:${NC} Permissions (${perms})"
                    ;;
            esac
        fi
    done
}

# User account security analysis
check_user_security() {
    # Users with UID 0 (root privileges)
    local root_users
    root_users=$(awk -F: '$3 == 0 {print $1}' /etc/passwd | grep -v "^root$" | wc -l)
    if [[ ${root_users} -gt 0 ]]; then
        echo -e "${RED}${ICON_CRITICAL} Non-root users with UID 0:${NC} ${root_users} found"
        add_critical "${root_users} non-root users have UID 0"
    else
        echo -e "${GREEN}${ICON_OK} Root UID:${NC} Only root user has UID 0"
    fi
    
    # Users without passwords
    local no_pass_users
    no_pass_users=$(awk -F: '$2 == "" {print $1}' /etc/shadow 2>/dev/null | wc -l)
    if [[ ${no_pass_users} -gt 0 ]]; then
        echo -e "${YELLOW}${ICON_WARNING} Users without passwords:${NC} ${no_pass_users} found"
        add_warning "${no_pass_users} users have no password set"
    else
        echo -e "${GREEN}${ICON_OK} Password Policy:${NC} All users have passwords"
    fi
    
    # Currently logged in users
    local logged_users
    logged_users=$(who | wc -l)
    echo -e "${CYAN}${ICON_INFO} Currently logged in:${NC} ${logged_users} users"
    
    # Recent failed login attempts
    if command -v lastb >/dev/null 2>&1; then
        local failed_logins
        failed_logins=$(lastb -n 10 2>/dev/null | grep -v "^$" | wc -l)
        if [[ ${failed_logins} -gt 5 ]]; then
            echo -e "${YELLOW}${ICON_WARNING} Recent failed logins:${NC} ${failed_logins} attempts"
            add_warning "${failed_logins} recent failed login attempts"
        else
            echo -e "${GREEN}${ICON_OK} Recent failed logins:${NC} ${failed_logins} attempts"
        fi
    fi
}

# Network security assessment
check_network_security() {
    # Open ports
    local listening_ports
    listening_ports=$(ss -tuln 2>/dev/null | grep LISTEN | wc -l)
    echo -e "${CYAN}${ICON_INFO} Listening ports:${NC} ${listening_ports}"
    
    # Show top 5 listening services
    echo -e "${PURPLE}Top listening services:${NC}"
    ss -tulnp 2>/dev/null | grep LISTEN | head -5 | while read -r line; do
        echo -e "${CYAN}  ${line}${NC}"
    done
    
    # Check for firewall
    if command -v ufw >/dev/null 2>&1; then
        local ufw_status
        ufw_status=$(ufw status 2>/dev/null | head -1 | awk '{print $2}')
        if [[ "${ufw_status}" == "active" ]]; then
            echo -e "${GREEN}${ICON_OK} UFW Firewall:${NC} Active"
        else
            echo -e "${YELLOW}${ICON_WARNING} UFW Firewall:${NC} Inactive"
            add_warning "UFW firewall is not active"
        fi
    elif command -v firewall-cmd >/dev/null 2>&1; then
        if firewall-cmd --state >/dev/null 2>&1; then
            echo -e "${GREEN}${ICON_OK} Firewalld:${NC} Active"
        else
            echo -e "${YELLOW}${ICON_WARNING} Firewalld:${NC} Inactive"
            add_warning "Firewalld is not active"
        fi
    elif command -v iptables >/dev/null 2>&1; then
        local iptables_rules
        iptables_rules=$(iptables -L 2>/dev/null | grep -c "^Chain")
        echo -e "${CYAN}${ICON_INFO} Iptables:${NC} ${iptables_rules} chains configured"
    else
        echo -e "${YELLOW}${ICON_WARNING} Firewall:${NC} No firewall detected"
        add_warning "No firewall system detected"
    fi
}

# System update status check
check_system_updates() {
    if command -v apt >/dev/null 2>&1; then
        # Debian/Ubuntu systems
        local updates
        updates=$(apt list --upgradable 2>/dev/null | grep -c "upgradable" || echo "0")
        if [[ ${updates} -gt 0 ]]; then
            echo -e "${YELLOW}${ICON_WARNING} Available updates:${NC} ${updates} packages"
            add_warning "${updates} system updates available"
        else
            echo -e "${GREEN}${ICON_OK} System updates:${NC} Up to date"
        fi
    elif command -v yum >/dev/null 2>&1; then
        # RHEL/CentOS systems
        local updates
        updates=$(yum check-update 2>/dev/null | grep -c "^[a-zA-Z]" || echo "0")
        if [[ ${updates} -gt 0 ]]; then
            echo -e "${YELLOW}${ICON_WARNING} Available updates:${NC} ${updates} packages"
            add_warning "${updates} system updates available"
        else
            echo -e "${GREEN}${ICON_OK} System updates:${NC} Up to date"
        fi
    else
        echo -e "${CYAN}${ICON_INFO} System updates:${NC} Cannot determine (package manager not recognized)"
    fi
}

# Network connectivity and performance tests
check_network_performance() {
    print_header "NETWORK PERFORMANCE"
    
    # Network interfaces
    echo -e "${BOLD}Network Interfaces:${NC}"
    ip -o link show 2>/dev/null | while read -r line; do
        local interface
        interface=$(echo "${line}" | awk '{print $2}' | sed 's/://')
        local state
        state=$(echo "${line}" | grep -o "state [A-Z]*" | awk '{print $2}')
        
        if [[ "${state}" == "UP" ]]; then
            echo -e "${GREEN}${ICON_OK} ${interface}:${NC} ${state}"
        else
            echo -e "${YELLOW}${ICON_WARNING} ${interface}:${NC} ${state}"
        fi
    done
    
    # DNS resolution test
    echo -e "\n${BOLD}DNS Resolution Test:${NC}"
    if nslookup google.com >/dev/null 2>&1; then
        echo -e "${GREEN}${ICON_OK} DNS Resolution:${NC} Working"
    else
        echo -e "${RED}${ICON_CRITICAL} DNS Resolution:${NC} Failed"
        add_critical "DNS resolution is not working"
    fi
    
    # Internet connectivity test
    echo -e "\n${BOLD}Internet Connectivity:${NC}"
    if ping -c 1 -W 5 8.8.8.8 >/dev/null 2>&1; then
        echo -e "${GREEN}${ICON_OK} Internet Connectivity:${NC} Available"
    else
        echo -e "${YELLOW}${ICON_WARNING} Internet Connectivity:${NC} Limited or unavailable"
        add_warning "Internet connectivity issues detected"
    fi
}

# Log analysis for common issues
analyze_system_logs() {
    print_header "SYSTEM LOG ANALYSIS"
    
    # Check for recent errors in system logs
    local log_files=("/var/log/syslog" "/var/log/messages" "/var/log/kern.log")
    
    for log_file in "${log_files[@]}"; do
        if [[ -r "${log_file}" ]]; then
            echo -e "${BOLD}Analyzing ${log_file}:${NC}"
            
            # Recent errors (last 24 hours)
            local recent_errors
            recent_errors=$(grep -i "error\|fail\|critical" "${log_file}" 2>/dev/null | tail -10 | wc -l)
            
            if [[ ${recent_errors} -gt 0 ]]; then
                echo -e "${YELLOW}${ICON_WARNING} Recent errors found:${NC} ${recent_errors}"
                echo -e "${PURPLE}Last 3 error entries:${NC}"
                grep -i "error\|fail\|critical" "${log_file}" 2>/dev/null | tail -3 | while read -r line; do
                    echo -e "${CYAN}  ${line}${NC}"
                done
            else
                echo -e "${GREEN}${ICON_OK} No recent errors found${NC}"
            fi
            break
        fi
    done
    
    # Check systemd journal for errors
    if command -v journalctl >/dev/null 2>&1; then
        echo -e "\n${BOLD}Systemd Journal Analysis:${NC}"
        local journal_errors
        journal_errors=$(journalctl --since "24 hours ago" --priority=err --no-pager --quiet | wc -l)
        
        if [[ ${journal_errors} -gt 0 ]]; then
            echo -e "${YELLOW}${ICON_WARNING} Journal errors (24h):${NC} ${journal_errors}"
            add_warning "${journal_errors} errors found in systemd journal"
        else
            echo -e "${GREEN}${ICON_OK} Journal errors (24h):${NC} None"
        fi
    fi
}

# Generate summary report
generate_summary() {
    print_header "HEALTH CHECK SUMMARY"
    
    echo -e "${BOLD}Overall System Status:${NC}"
    
    if [[ ${CRITICAL_COUNT} -gt 0 ]]; then
        echo -e "${RED}${ICON_CRITICAL} CRITICAL ISSUES: ${CRITICAL_COUNT}${NC}"
        for issue in "${CRITICALS[@]}"; do
            echo -e "${RED}  • ${issue}${NC}"
        done
    fi
    
    if [[ ${WARNING_COUNT} -gt 0 ]]; then
        echo -e "${YELLOW}${ICON_WARNING} WARNINGS: ${WARNING_COUNT}${NC}"
        for issue in "${WARNINGS[@]}"; do
            echo -e "${YELLOW}  • ${issue}${NC}"
        done
    fi
    
    if [[ ${CRITICAL_COUNT} -eq 0 ]] && [[ ${WARNING_COUNT} -eq 0 ]]; then
        echo -e "${GREEN}${ICON_OK} SYSTEM STATUS: HEALTHY${NC}"
        echo -e "${GREEN}No critical issues or warnings detected.${NC}"
    elif [[ ${CRITICAL_COUNT} -eq 0 ]]; then
        echo -e "${YELLOW}${ICON_WARNING} SYSTEM STATUS: ATTENTION NEEDED${NC}"
        echo -e "${YELLOW}${WARNING_COUNT} warnings require attention.${NC}"
    else
        echo -e "${RED}${ICON_CRITICAL} SYSTEM STATUS: CRITICAL${NC}"
        echo -e "${RED}${CRITICAL_COUNT} critical issues require immediate attention.${NC}"
    fi
    
    echo -e "\n${CYAN}${ICON_INFO} Report generated: ${TIMESTAMP}${NC}"
    echo -e "${CYAN}${ICON_INFO} Log file: ${LOG_FILE}${NC}"
    echo -e "${CYAN}${ICON_INFO} Script version: ${SCRIPT_VERSION}${NC}"
}

# Help function
show_help() {
    cat << EOF
${BOLD}Enhanced System Health Check Script v${SCRIPT_VERSION}${NC}

${BOLD}USAGE:${NC}
    ${SCRIPT_NAME} [OPTIONS]

${BOLD}OPTIONS:${NC}
    -h, --help          Show this help message
    -v, --version       Show script version
    -q, --quiet         Suppress non-critical output
    --no-color          Disable colored output
    --log-only          Write output only to log file
    --quick             Run quick check (skip detailed analysis)

${BOLD}FEATURES:${NC}
    • Comprehensive system resource monitoring
    • Advanced security auditing
    • Service status verification
    • Network performance testing
    • Log analysis and error detection
    • Configurable thresholds and alerting
    • Detailed reporting with color coding

${BOLD}EXAMPLES:${NC}
    ${SCRIPT_NAME}                    # Run full health check
    ${SCRIPT_NAME} --quick            # Run quick health check
    ${SCRIPT_NAME} --no-color         # Run without colors
    ${SCRIPT_NAME} --log-only         # Output only to log file

${BOLD}EXIT CODES:${NC}
    0    System healthy (no critical issues)
    1    Warnings detected
    2    Critical issues detected
    3    Script error

For more information, visit: https://github.com/yourusername/system-health-check
EOF
}

# Command line argument parsing
parse_arguments() {
    local quiet_mode=false
    local no_color=false
    local log_only=false
    local quick_mode=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--version)
                echo "${SCRIPT_NAME} version ${SCRIPT_VERSION}"
                exit 0
                ;;
            -q|--quiet)
                quiet_mode=true
                shift
                ;;
            --no-color)
                no_color=true
                shift
                ;;
            --log-only)
                log_only=true
                shift
                ;;
            --quick)
                quick_mode=true
                shift
                ;;
            *)
                echo "Unknown option: $1" >&2
                echo "Use --help for usage information." >&2
                exit 3
                ;;
        esac
    done
    
    # Apply options
    if [[ "${no_color}" == true ]] || [[ "${log_only}" == true ]]; then
        # Disable colors
        RED='' GREEN='' YELLOW='' BLUE='' PURPLE='' CYAN='' WHITE='' BOLD='' NC=''
    fi
    
    if [[ "${log_only}" == true ]]; then
        # Redirect all output to log file
        exec > >(tee -a "${LOG_FILE}")
        exec 2>&1
    fi
    
    # Set global flags
    readonly QUIET_MODE="${quiet_mode}"
    readonly QUICK_MODE="${quick_mode}"
}

# Main execution function
main() {
    # Parse command line arguments
    parse_arguments "$@"
    
    # Log script start
    log_message "INFO" "System health check started (version ${SCRIPT_VERSION})"
    
    # Print script header
    echo -e "\n${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}${BOLD}          ENHANCED SYSTEM HEALTH CHECK v${SCRIPT_VERSION}              ${NC}${BLUE}║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
    
    # Execute health checks
    get_system_info
    check_cpu
    check_memory
    check_disk_usage
    check_services
    security_audit
    
    if [[ "${QUICK_MODE}" != true ]]; then
        check_network_performance
        analyze_system_logs
    fi
    
    # Generate final summary
    generate_summary
    
    # Log script completion
    log_message "INFO" "System health check completed. Warnings: ${WARNING_COUNT}, Critical: ${CRITICAL_COUNT}"
    
    # Return appropriate exit code
    if [[ ${CRITICAL_COUNT} -gt 0 ]]; then
        exit 2
    elif [[ ${WARNING_COUNT} -gt 0 ]]; then
        exit 1
    else
        exit 0
    fi
}

# Script execution
main "$@"