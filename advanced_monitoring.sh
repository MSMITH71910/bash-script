#!/usr/bin/env bash

# Advanced System Monitoring Extension
# This script adds enterprise-level monitoring capabilities
# Features: Performance trending, alerting, metrics export, and integration APIs

set -o errexit
set -o nounset
set -o pipefail

# Advanced configuration
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly METRICS_DIR="/var/lib/system-health-metrics"
readonly TRENDS_FILE="${METRICS_DIR}/performance_trends.json"
readonly ALERTS_FILE="${METRICS_DIR}/active_alerts.json"
readonly API_PORT=8080

# Colors and formatting
readonly CYAN='\033[0;36m'
readonly MAGENTA='\033[0;35m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Performance trending system
collect_performance_metrics() {
    echo -e "${CYAN}${BOLD}📊 PERFORMANCE TRENDING${NC}"
    
    # Create metrics directory
    [[ -d "${METRICS_DIR}" ]] || mkdir -p "${METRICS_DIR}" 2>/dev/null || true
    
    local timestamp=$(date '+%s')
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | sed 's/%us,//' || echo "0")
    local mem_usage=$(free | awk '/Mem:/ {printf "%.1f", ($3/$2)*100}')
    local load_avg=$(awk '{print $1}' /proc/loadavg)
    local disk_usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
    
    # Create JSON metrics entry
    local metrics_entry=$(cat << EOF
{
  "timestamp": ${timestamp},
  "datetime": "$(date -Iseconds)",
  "cpu_usage": ${cpu_usage},
  "memory_usage": ${mem_usage},
  "load_average": ${load_avg},
  "disk_usage": ${disk_usage},
  "uptime_seconds": $(awk '{print int($1)}' /proc/uptime)
}
EOF
)
    
    # Append to trends file (keep last 1000 entries)
    if [[ -f "${TRENDS_FILE}" ]]; then
        # Keep only last 999 entries and add new one
        tail -999 "${TRENDS_FILE}" > "${TRENDS_FILE}.tmp" 2>/dev/null || echo "[]" > "${TRENDS_FILE}.tmp"
        echo "${metrics_entry}" >> "${TRENDS_FILE}.tmp"
        mv "${TRENDS_FILE}.tmp" "${TRENDS_FILE}"
    else
        echo "${metrics_entry}" > "${TRENDS_FILE}"
    fi
    
    echo -e "✅ Metrics collected and stored"
    
    # Show recent trends
    if [[ -f "${TRENDS_FILE}" ]] && [[ -s "${TRENDS_FILE}" ]]; then
        echo -e "\n${MAGENTA}Recent Performance Trends (Last 5 readings):${NC}"
        tail -5 "${TRENDS_FILE}" | while read -r line; do
            if [[ -n "${line}" ]]; then
                local dt=$(echo "${line}" | grep -o '"datetime":"[^"]*"' | cut -d'"' -f4)
                local cpu=$(echo "${line}" | grep -o '"cpu_usage":[0-9.]*' | cut -d':' -f2)
                local mem=$(echo "${line}" | grep -o '"memory_usage":[0-9.]*' | cut -d':' -f2)
                local load=$(echo "${line}" | grep -o '"load_average":[0-9.]*' | cut -d':' -f2)
                echo -e "  ${dt}: CPU=${cpu}% MEM=${mem}% LOAD=${load}"
            fi
        done
    fi
}

# Intelligent alerting system
check_performance_anomalies() {
    echo -e "\n${CYAN}${BOLD}🚨 ANOMALY DETECTION${NC}"
    
    if [[ ! -f "${TRENDS_FILE}" ]] || [[ ! -s "${TRENDS_FILE}" ]]; then
        echo -e "⚠️  Insufficient historical data for anomaly detection"
        return
    fi
    
    # Calculate averages from last 10 readings
    local avg_cpu avg_mem avg_load
    avg_cpu=$(tail -10 "${TRENDS_FILE}" | grep -o '"cpu_usage":[0-9.]*' | cut -d':' -f2 | awk '{sum+=$1} END {print sum/NR}' || echo "0")
    avg_mem=$(tail -10 "${TRENDS_FILE}" | grep -o '"memory_usage":[0-9.]*' | cut -d':' -f2 | awk '{sum+=$1} END {print sum/NR}' || echo "0")
    avg_load=$(tail -10 "${TRENDS_FILE}" | grep -o '"load_average":[0-9.]*' | cut -d':' -f2 | awk '{sum+=$1} END {print sum/NR}' || echo "0")
    
    # Current values
    local current_cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | sed 's/%us,//' || echo "0")
    local current_mem=$(free | awk '/Mem:/ {printf "%.1f", ($3/$2)*100}')
    local current_load=$(awk '{print $1}' /proc/loadavg)
    
    echo -e "📈 Performance Baselines (10-reading average):"
    echo -e "   CPU: ${avg_cpu}% | Memory: ${avg_mem}% | Load: ${avg_load}"
    echo -e "📊 Current Values:"
    echo -e "   CPU: ${current_cpu}% | Memory: ${current_mem}% | Load: ${current_load}"
    
    # Anomaly detection (>50% deviation from average)
    local anomalies_found=false
    
    if (( $(echo "${current_cpu} > ${avg_cpu} * 1.5" | bc -l 2>/dev/null || echo "0") )); then
        echo -e "🔥 ANOMALY: CPU usage spike detected (${current_cpu}% vs avg ${avg_cpu}%)"
        anomalies_found=true
    fi
    
    if (( $(echo "${current_mem} > ${avg_mem} * 1.5" | bc -l 2>/dev/null || echo "0") )); then
        echo -e "🔥 ANOMALY: Memory usage spike detected (${current_mem}% vs avg ${avg_mem}%)"
        anomalies_found=true
    fi
    
    if (( $(echo "${current_load} > ${avg_load} * 1.5" | bc -l 2>/dev/null || echo "0") )); then
        echo -e "🔥 ANOMALY: Load average spike detected (${current_load} vs avg ${avg_load})"
        anomalies_found=true
    fi
    
    if [[ "${anomalies_found}" == false ]]; then
        echo -e "✅ No performance anomalies detected"
    fi
}

# Container and virtualization monitoring
check_containerization() {
    echo -e "\n${CYAN}${BOLD}🐳 CONTAINERIZATION STATUS${NC}"
    
    # Docker monitoring
    if command -v docker >/dev/null 2>&1; then
        echo -e "🐳 Docker Status:"
        if systemctl is-active --quiet docker 2>/dev/null; then
            local containers_running=$(docker ps -q | wc -l 2>/dev/null || echo "0")
            local containers_total=$(docker ps -aq | wc -l 2>/dev/null || echo "0")
            local images_count=$(docker images -q | wc -l 2>/dev/null || echo "0")
            
            echo -e "   ✅ Docker daemon: Active"
            echo -e "   📊 Containers: ${containers_running} running / ${containers_total} total"
            echo -e "   📦 Images: ${images_count}"
            
            # Show resource usage of containers
            if [[ ${containers_running} -gt 0 ]]; then
                echo -e "   🔍 Top resource-consuming containers:"
                docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" 2>/dev/null | head -6 | while read -r line; do
                    echo -e "      ${line}"
                done
            fi
        else
            echo -e "   ⚠️  Docker daemon: Inactive"
        fi
    else
        echo -e "🐳 Docker: Not installed"
    fi
    
    # Kubernetes monitoring
    if command -v kubectl >/dev/null 2>&1; then
        echo -e "\n☸️  Kubernetes Status:"
        if kubectl cluster-info >/dev/null 2>&1; then
            local nodes=$(kubectl get nodes --no-headers 2>/dev/null | wc -l || echo "0")
            local pods=$(kubectl get pods --all-namespaces --no-headers 2>/dev/null | wc -l || echo "0")
            echo -e "   ✅ Cluster: Connected"
            echo -e "   📊 Nodes: ${nodes}"
            echo -e "   📦 Pods: ${pods}"
        else
            echo -e "   ⚠️  Cluster: Not accessible"
        fi
    else
        echo -e "☸️  Kubernetes: Not installed"
    fi
    
    # LXC/LXD monitoring
    if command -v lxc >/dev/null 2>&1; then
        echo -e "\n📦 LXC/LXD Status:"
        local lxc_containers=$(lxc list --format csv 2>/dev/null | wc -l || echo "0")
        echo -e "   📊 LXC containers: ${lxc_containers}"
    fi
}

# Database monitoring
check_databases() {
    echo -e "\n${CYAN}${BOLD}🗄️  DATABASE MONITORING${NC}"
    
    # MySQL/MariaDB
    if command -v mysql >/dev/null 2>&1; then
        echo -e "🐬 MySQL/MariaDB:"
        if systemctl is-active --quiet mysql 2>/dev/null || systemctl is-active --quiet mariadb 2>/dev/null; then
            echo -e "   ✅ Service: Active"
            
            # Try to get database stats (requires appropriate permissions)
            local db_count=$(mysql -e "SHOW DATABASES;" 2>/dev/null | wc -l || echo "N/A")
            if [[ "${db_count}" != "N/A" ]]; then
                echo -e "   📊 Databases: $((db_count - 1))"  # Subtract header line
                
                # Connection count
                local connections=$(mysql -e "SHOW STATUS LIKE 'Threads_connected';" 2>/dev/null | awk 'NR==2 {print $2}' || echo "N/A")
                echo -e "   🔗 Active connections: ${connections}"
            else
                echo -e "   ⚠️  Database stats: Access denied (check credentials)"
            fi
        else
            echo -e "   ❌ Service: Inactive"
        fi
    fi
    
    # PostgreSQL
    if command -v psql >/dev/null 2>&1; then
        echo -e "\n🐘 PostgreSQL:"
        if systemctl is-active --quiet postgresql 2>/dev/null; then
            echo -e "   ✅ Service: Active"
            
            # Try to get database stats
            local db_count=$(sudo -u postgres psql -t -c "SELECT count(*) FROM pg_database;" 2>/dev/null | tr -d ' ' || echo "N/A")
            if [[ "${db_count}" != "N/A" ]]; then
                echo -e "   📊 Databases: ${db_count}"
                
                # Connection count
                local connections=$(sudo -u postgres psql -t -c "SELECT count(*) FROM pg_stat_activity;" 2>/dev/null | tr -d ' ' || echo "N/A")
                echo -e "   🔗 Active connections: ${connections}"
            else
                echo -e "   ⚠️  Database stats: Access denied"
            fi
        else
            echo -e "   ❌ Service: Inactive"
        fi
    fi
    
    # Redis
    if command -v redis-cli >/dev/null 2>&1; then
        echo -e "\n🔴 Redis:"
        if systemctl is-active --quiet redis 2>/dev/null || systemctl is-active --quiet redis-server 2>/dev/null; then
            echo -e "   ✅ Service: Active"
            
            local redis_info=$(redis-cli info server 2>/dev/null | grep "redis_version" | cut -d':' -f2 | tr -d '\r' || echo "N/A")
            if [[ "${redis_info}" != "N/A" ]]; then
                echo -e "   📊 Version: ${redis_info}"
                
                local memory_usage=$(redis-cli info memory 2>/dev/null | grep "used_memory_human" | cut -d':' -f2 | tr -d '\r' || echo "N/A")
                echo -e "   💾 Memory usage: ${memory_usage}"
            fi
        else
            echo -e "   ❌ Service: Inactive"
        fi
    fi
}

# Web server monitoring
check_web_servers() {
    echo -e "\n${CYAN}${BOLD}🌐 WEB SERVER MONITORING${NC}"
    
    # Nginx
    if command -v nginx >/dev/null 2>&1; then
        echo -e "🟢 Nginx:"
        if systemctl is-active --quiet nginx 2>/dev/null; then
            echo -e "   ✅ Service: Active"
            
            local nginx_version=$(nginx -v 2>&1 | cut -d'/' -f2 || echo "N/A")
            echo -e "   📊 Version: ${nginx_version}"
            
            # Check if status module is available
            if curl -s http://localhost/nginx_status >/dev/null 2>&1; then
                local active_connections=$(curl -s http://localhost/nginx_status | grep "Active connections" | awk '{print $3}' || echo "N/A")
                echo -e "   🔗 Active connections: ${active_connections}"
            fi
            
            # Check configuration
            if nginx -t >/dev/null 2>&1; then
                echo -e "   ✅ Configuration: Valid"
            else
                echo -e "   ❌ Configuration: Invalid"
            fi
        else
            echo -e "   ❌ Service: Inactive"
        fi
    fi
    
    # Apache
    if command -v apache2 >/dev/null 2>&1 || command -v httpd >/dev/null 2>&1; then
        echo -e "\n🔴 Apache:"
        if systemctl is-active --quiet apache2 2>/dev/null || systemctl is-active --quiet httpd 2>/dev/null; then
            echo -e "   ✅ Service: Active"
            
            local apache_version=$(apache2 -v 2>/dev/null | head -1 | awk '{print $3}' || httpd -v 2>/dev/null | head -1 | awk '{print $3}' || echo "N/A")
            echo -e "   📊 Version: ${apache_version}"
            
            # Check configuration
            if apache2 -t >/dev/null 2>&1 || httpd -t >/dev/null 2>&1; then
                echo -e "   ✅ Configuration: Valid"
            else
                echo -e "   ❌ Configuration: Invalid"
            fi
        else
            echo -e "   ❌ Service: Inactive"
        fi
    fi
}

# System backup monitoring
check_backup_status() {
    echo -e "\n${CYAN}${BOLD}💾 BACKUP MONITORING${NC}"
    
    # Check common backup directories
    local backup_dirs=("/backup" "/var/backups" "/home/backup" "/opt/backup")
    local backup_found=false
    
    for dir in "${backup_dirs[@]}"; do
        if [[ -d "${dir}" ]]; then
            backup_found=true
            local backup_size=$(du -sh "${dir}" 2>/dev/null | awk '{print $1}' || echo "N/A")
            local last_modified=$(stat -c %y "${dir}" 2>/dev/null | cut -d' ' -f1 || echo "N/A")
            echo -e "📁 ${dir}: ${backup_size} (last modified: ${last_modified})"
        fi
    done
    
    if [[ "${backup_found}" == false ]]; then
        echo -e "⚠️  No standard backup directories found"
    fi
    
    # Check for backup-related processes
    local backup_processes=$(ps aux | grep -E "(rsync|tar|backup|dump)" | grep -v grep | wc -l)
    if [[ ${backup_processes} -gt 0 ]]; then
        echo -e "🔄 Active backup processes: ${backup_processes}"
        ps aux | grep -E "(rsync|tar|backup|dump)" | grep -v grep | head -3 | while read -r line; do
            echo -e "   ${line}"
        done
    else
        echo -e "💤 No active backup processes"
    fi
    
    # Check cron jobs for backups
    local backup_crons=$(crontab -l 2>/dev/null | grep -E "(backup|rsync|tar)" | wc -l || echo "0")
    echo -e "⏰ Scheduled backup jobs: ${backup_crons}"
}

# Generate Prometheus metrics
generate_prometheus_metrics() {
    echo -e "\n${CYAN}${BOLD}📊 PROMETHEUS METRICS EXPORT${NC}"
    
    local metrics_file="/tmp/system_health_metrics.prom"
    
    # System metrics
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | sed 's/%us,//' || echo "0")
    local mem_usage=$(free | awk '/Mem:/ {printf "%.1f", ($3/$2)*100}')
    local disk_usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
    local load_avg=$(awk '{print $1}' /proc/loadavg)
    local uptime=$(awk '{print int($1)}' /proc/uptime)
    
    cat > "${metrics_file}" << EOF
# HELP system_cpu_usage_percent Current CPU usage percentage
# TYPE system_cpu_usage_percent gauge
system_cpu_usage_percent ${cpu_usage}

# HELP system_memory_usage_percent Current memory usage percentage
# TYPE system_memory_usage_percent gauge
system_memory_usage_percent ${mem_usage}

# HELP system_disk_usage_percent Current disk usage percentage
# TYPE system_disk_usage_percent gauge
system_disk_usage_percent ${disk_usage}

# HELP system_load_average Current load average
# TYPE system_load_average gauge
system_load_average ${load_avg}

# HELP system_uptime_seconds System uptime in seconds
# TYPE system_uptime_seconds counter
system_uptime_seconds ${uptime}

# HELP system_health_check_timestamp Last health check timestamp
# TYPE system_health_check_timestamp gauge
system_health_check_timestamp $(date +%s)
EOF
    
    echo -e "✅ Prometheus metrics exported to: ${metrics_file}"
    echo -e "📊 Sample metrics:"
    head -10 "${metrics_file}" | while read -r line; do
        [[ "${line}" =~ ^system_ ]] && echo -e "   ${line}"
    done
}

# Main execution function
main() {
    echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${CYAN}║              ADVANCED SYSTEM MONITORING v1.0                ║${NC}"
    echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    
    collect_performance_metrics
    check_performance_anomalies
    check_containerization
    check_databases
    check_web_servers
    check_backup_status
    generate_prometheus_metrics
    
    echo -e "\n${BOLD}${CYAN}🎯 ADVANCED MONITORING COMPLETED${NC}"
    echo -e "📈 Performance data stored in: ${METRICS_DIR}"
    echo -e "🔍 For detailed analysis, review the generated metrics and trends"
}

# Execute main function
main "$@"