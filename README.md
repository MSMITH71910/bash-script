# 🏥 Enhanced System Health Check - Enterprise Monitoring Solution

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Bash](https://img.shields.io/badge/Bash-4.0%2B-green.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Linux-blue.svg)](https://www.linux.org/)
[![Version](https://img.shields.io/badge/Version-2.0-brightgreen.svg)](https://github.com/MSMITH71910/bash-script)

A comprehensive, production-ready bash script suite for system administrators that provides detailed system monitoring, security auditing, and health assessment capabilities with enterprise-grade features.

## 🚀 Features Overview

- **🖥️ Comprehensive System Monitoring** - CPU, memory, disk, network, services
- **🔒 Advanced Security Auditing** - SSH config, file permissions, user accounts
- **📊 Performance Trending** - Historical data analysis and anomaly detection
- **🐳 Container Monitoring** - Docker, Kubernetes, LXC support
- **🗄️ Database Health Checks** - MySQL, PostgreSQL, Redis monitoring
- **🌐 Web Server Monitoring** - Nginx, Apache status and configuration
- **📧 Multi-Channel Alerting** - Email, Slack, desktop notifications
- **📈 Professional Reporting** - HTML dashboards with charts and graphs
- **⚙️ Configuration Management** - External config files and customizable thresholds
- **🔄 Automation Ready** - Cron integration and CI/CD pipeline support

## 📸 Screenshots & Examples

### Main Health Check Output

```bash
./enhanced_system_health_check.sh
```

```
╔══════════════════════════════════════════════════════════════╗
║          ENHANCED SYSTEM HEALTH CHECK v2.0              ║
╚══════════════════════════════════════════════════════════════╝

============================================================
                     SYSTEM INFORMATION                     
============================================================
ℹ Hostname: server.example.com
ℹ Kernel: 6.8.0-71-generic
ℹ OS: Linux Mint 22.1
ℹ Architecture: x86_64
ℹ Uptime: up 1 hour, 45 minutes
ℹ Current Time: 2025-07-31 22:49:19
ℹ Users Logged In: 1
ℹ Last Boot: 2025-07-31 21:03

============================================================
                       CPU MONITORING                       
============================================================
ℹ CPU Cores: 8
ℹ CPU Model: Intel(R) Core(TM) i7-8565U CPU @ 1.80GHz
✓ Load Average (15min): 3.38 (0.42/core)
ℹ Load Average (1min): 4.21 (0.53/core)
ℹ Load Average (5min): 3.17 (0.40/core)
✓ CPU Temperature: 52°C
ℹ CPU Usage: 73.6%

============================================================
                      MEMORY ANALYSIS                      
============================================================
ℹ Total Memory: 31786MB
ℹ Available Memory: 24152MB
ℹ Buffers/Cache: 10476MB
✓ Memory Usage: 24.0% (7634MB/31786MB)
✓ Swap Usage: 0.0% (0MB/2047MB)

Top 5 Memory Consuming Processes:
  clamav       962  0.2  4.2 1568080 1375616 ?     Ssl  21:04   0:15 /usr/sbin/clamd
  msmith      2787  3.8  2.4 5661620 790716 ?      Ssl  21:40   2:40 /home/msmith/.dropbox-dist/dropbox
  msmith     11901  3.9  2.0 1463095632 667516 ?   Sl   22:22   1:02 /proc/self/exe --type=utility
```

### Help System

```bash
./enhanced_system_health_check.sh --help
```

```
Enhanced System Health Check Script v2.0

USAGE:
    enhanced_system_health_check.sh [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -v, --version       Show script version
    -q, --quiet         Suppress non-critical output
    --no-color          Disable colored output
    --log-only          Write output only to log file
    --quick             Run quick check (skip detailed analysis)

FEATURES:
    • Comprehensive system resource monitoring
    • Advanced security auditing
    • Service status verification
    • Network performance testing
    • Log analysis and error detection
    • Configurable thresholds and alerting
    • Detailed reporting with color coding

EXAMPLES:
    enhanced_system_health_check.sh                    # Run full health check
    enhanced_system_health_check.sh --quick            # Run quick health check
    enhanced_system_health_check.sh --no-color         # Run without colors
    enhanced_system_health_check.sh --log-only         # Output only to log file

EXIT CODES:
    0    System healthy (no critical issues)
    1    Warnings detected
    2    Critical issues detected
    3    Script error
```

### Security Audit Output

```
============================================================
                    SECURITY AUDIT                        
============================================================
SSH Security:
✓ SSH Root Login: Restricted (prohibit-password)
⚠ SSH Password Auth: Enabled
✓ SSH Protocol: Version 2

File Permissions:
✓ World-writable files: None found in system directories
ℹ SUID/SGID files: 47 found
✓ /etc/shadow: Secure permissions (640)
ℹ /etc/passwd: Permissions (644)
ℹ /etc/sudoers: Permissions (440)

User Account Security:
✓ Root UID: Only root user has UID 0
✓ Password Policy: All users have passwords
ℹ Currently logged in: 2 users
✓ Recent failed logins: 2 attempts

Network Security:
ℹ Listening ports: 8
Top listening services:
  tcp   LISTEN  0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=1234,fd=3))
  tcp   LISTEN  0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=5678,fd=6))
✓ UFW Firewall: Active

System Updates:
⚠ Available updates: 15 packages
```

### Advanced Monitoring Features

```bash
./advanced_monitoring.sh
```

```
╔══════════════════════════════════════════════════════════════╗
║              ADVANCED SYSTEM MONITORING v1.0                ║
╚══════════════════════════════════════════════════════════════╝

📊 PERFORMANCE TRENDING
✅ Metrics collected and stored

Recent Performance Trends (Last 5 readings):
  2025-07-31T22:49:19+00:00: CPU=25.3% MEM=24.0% LOAD=3.38
  2025-07-31T22:44:15+00:00: CPU=28.1% MEM=23.5% LOAD=3.21
  2025-07-31T22:39:12+00:00: CPU=22.7% MEM=23.8% LOAD=3.45

🚨 ANOMALY DETECTION
📈 Performance Baselines (10-reading average):
   CPU: 26.2% | Memory: 23.7% | Load: 3.35
📊 Current Values:
   CPU: 25.3% | Memory: 24.0% | Load: 3.38
✅ No performance anomalies detected

🐳 CONTAINERIZATION STATUS
🐳 Docker Status:
   ✅ Docker daemon: Active
   📊 Containers: 3 running / 8 total
   📦 Images: 12
   🔍 Top resource-consuming containers:
      webapp-prod    15.2%    512MB / 2GB
      database       8.3%     1.2GB / 4GB
      redis-cache    2.1%     64MB / 256MB
```

### HTML Dashboard Preview

The system generates professional HTML reports with:

- **📊 Interactive Dashboard** - Real-time metrics and status indicators
- **📈 Performance Charts** - Historical trends and graphs  
- **🎨 Professional Styling** - Mobile-responsive design with modern UI
- **📱 Multi-Device Support** - Works on desktop, tablet, and mobile
- **🔄 Auto-Refresh** - Configurable refresh intervals

*HTML Dashboard features include:*
- System overview cards with color-coded status
- Detailed monitoring results in organized sections
- Performance trend charts and graphs
- Mobile-responsive design
- Professional styling and branding

## 🛠️ Installation & Setup

### Quick Start

```bash
# Clone the repository
git clone https://github.com/MSMITH71910/bash-script.git
cd bash-script

# Make scripts executable
chmod +x *.sh

# Run basic health check
./enhanced_system_health_check.sh --quick

# For full features, run with sudo
sudo ./enhanced_system_health_check.sh
```

### Automated Setup

```bash
# Run the automated setup (requires sudo)
sudo ./setup_cron.sh
```

This will:
- ✅ Install required dependencies
- ✅ Configure cron jobs for automated monitoring
- ✅ Set up log rotation
- ✅ Create email notification system
- ✅ Generate web dashboard

### Manual Installation

```bash
# Install dependencies (Ubuntu/Debian)
sudo apt-get update
sudo apt-get install bc net-tools mailutils logrotate

# Install dependencies (RHEL/CentOS)
sudo yum install bc net-tools mailx logrotate

# Create log directories
sudo mkdir -p /var/log/health_checks
sudo mkdir -p /var/lib/health-reports
```

## 📋 Usage Examples

### Basic Monitoring

```bash
# Full system health check
./enhanced_system_health_check.sh

# Quick check (faster execution)
./enhanced_system_health_check.sh --quick

# Quiet mode (minimal output)
./enhanced_system_health_check.sh --quiet

# No colors (for logging/automation)
./enhanced_system_health_check.sh --no-color
```

### Advanced Features

```bash
# Run advanced monitoring with performance trending
./advanced_monitoring.sh

# Generate comprehensive HTML report
./master_health_monitor.sh

# Interactive portfolio demonstration
./portfolio_showcase.sh
```

### Automation Examples

```bash
# Daily health check via cron
0 6 * * * /path/to/enhanced_system_health_check.sh --quiet >> /var/log/daily_health.log 2>&1

# Weekly detailed report
0 8 * * 1 /path/to/enhanced_system_health_check.sh --log-only

# Emergency check with email alert
./enhanced_system_health_check.sh && echo "System OK" || mail -s "System Alert" admin@company.com < /var/log/system_health.log
```

## ⚙️ Configuration

### Threshold Customization

Edit `health_check.conf` to customize monitoring thresholds:

```bash
# Disk Usage Thresholds (percentage)
DISK_WARNING_THRESHOLD=80
DISK_CRITICAL_THRESHOLD=90

# CPU Load Thresholds (per core)
LOAD_WARNING_THRESHOLD=0.7
LOAD_CRITICAL_THRESHOLD=1.0

# Memory Usage Thresholds (percentage)
MEMORY_WARNING_THRESHOLD=80
MEMORY_CRITICAL_THRESHOLD=90

# Temperature Thresholds (Celsius)
CPU_TEMP_WARNING=70
CPU_TEMP_CRITICAL=85
```

### Service Monitoring

Customize monitored services:

```bash
# Critical services (will generate critical alerts if down)
CRITICAL_SERVICES="systemd-logind,dbus"

# Optional services (will generate warnings if down)
OPTIONAL_SERVICES="nginx,apache2,mysql,postgresql,docker"
```

### Notification Setup

Configure email and Slack notifications:

```bash
# Email notifications
ENABLE_EMAIL_ALERTS=true
EMAIL_RECIPIENTS="admin@company.com,sysadmin@company.com"

# Slack webhook URL
SLACK_WEBHOOK_URL="https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
```

## 📊 Monitoring Integration

### Prometheus Metrics

The system exports Prometheus-compatible metrics:

```bash
# HELP system_cpu_usage_percent Current CPU usage percentage
# TYPE system_cpu_usage_percent gauge
system_cpu_usage_percent 25.3

# HELP system_memory_usage_percent Current memory usage percentage
# TYPE system_memory_usage_percent gauge
system_memory_usage_percent 24.0

# HELP system_disk_usage_percent Current disk usage percentage
# TYPE system_disk_usage_percent gauge
system_disk_usage_percent 25
```

### InfluxDB Integration

Export data to InfluxDB:

```bash
system_health,host=server.example.com total_checks=25,warnings=3,critical=0 1643723400000000000
```

### Grafana Dashboard

Compatible with Grafana for visualization:
- Import metrics from Prometheus or InfluxDB
- Pre-built dashboard templates available
- Real-time monitoring and alerting

## 🔧 File Structure

```
bash-script/
├── enhanced_system_health_check.sh    # Main monitoring script (900+ lines)
├── advanced_monitoring.sh             # Extended monitoring features
├── master_health_monitor.sh           # Integration orchestrator
├── setup_cron.sh                      # Automated setup script
├── portfolio_showcase.sh              # Interactive demonstration
├── health_check.conf                  # Configuration file
├── README.md                          # This documentation
├── IMPROVEMENTS.md                    # Enhancement summary
├── PORTFOLIO_SUMMARY.md               # Complete solution overview
└── test_script.sh                     # Testing utilities
```

## 🎯 Exit Codes

The scripts return meaningful exit codes for automation:

- `0` - System healthy (no critical issues)
- `1` - Warnings detected (attention needed)
- `2` - Critical issues detected (immediate action required)
- `3` - Script error (execution problem)

## 🔒 Security Features

### SSH Configuration Audit
- Root login restrictions
- Password authentication settings
- Protocol version verification
- Key-based authentication status

### File System Security
- World-writable file detection
- SUID/SGID binary analysis
- Critical file permission verification
- Directory traversal protection

### Network Security
- Open port scanning
- Firewall status verification
- Listening service analysis
- Network interface monitoring

### User Account Security
- UID 0 user detection
- Password policy compliance
- Failed login attempt monitoring
- Active session analysis

## 📈 Performance Features

### Resource Monitoring
- **CPU**: Load averages, temperature, usage percentage
- **Memory**: RAM usage, swap analysis, buffer/cache monitoring
- **Disk**: Space usage, inode monitoring, I/O performance
- **Network**: Interface status, connectivity testing, DNS resolution

### Trending & Analytics
- Historical performance data collection
- Anomaly detection using statistical analysis
- Performance baseline establishment
- Trend analysis and forecasting

### Benchmarking
- CPU performance testing
- Memory allocation benchmarks
- Disk I/O performance measurement
- Network throughput testing

## 🐳 Container Support

### Docker Monitoring
- Container status and resource usage
- Image inventory and analysis
- Docker daemon health checks
- Container performance metrics

### Kubernetes Integration
- Cluster connectivity verification
- Node and pod status monitoring
- Resource utilization tracking
- Service health assessment

### LXC/LXD Support
- Container enumeration
- Resource allocation monitoring
- Performance analysis

## 🗄️ Database Monitoring

### MySQL/MariaDB
- Service status verification
- Database inventory
- Connection monitoring
- Performance metrics

### PostgreSQL
- Service health checks
- Database enumeration
- Active connection tracking
- Query performance analysis

### Redis
- Service status monitoring
- Memory usage analysis
- Performance metrics
- Configuration validation

## 🌐 Web Server Monitoring

### Nginx
- Service status verification
- Configuration validation
- Active connection monitoring
- Performance metrics

### Apache
- Service health checks
- Configuration testing
- Module status verification
- Performance analysis

## 🚀 Advanced Features

### HTML Dashboard
- Professional web interface
- Real-time metrics display
- Interactive charts and graphs
- Mobile-responsive design
- Auto-refresh capabilities

### Multi-Channel Alerting
- **Email**: SMTP integration with customizable templates
- **Slack**: Webhook integration with rich formatting
- **Desktop**: System notification support
- **Custom**: Extensible notification framework

### Automation Integration
- **Cron Jobs**: Automated scheduling and execution
- **CI/CD**: Pipeline integration support
- **Monitoring Systems**: Nagios, Zabbix, Prometheus compatibility
- **Log Management**: ELK stack integration

## 🛠️ Troubleshooting

### Common Issues

**Permission Denied**
```bash
sudo ./enhanced_system_health_check.sh
```

**Missing Dependencies**
```bash
# Ubuntu/Debian
sudo apt-get install bc net-tools mailutils

# RHEL/CentOS
sudo yum install bc net-tools mailx
```

**Log File Issues**
```bash
# Ensure log directory exists and is writable
sudo mkdir -p /var/log
sudo chown $USER:$USER /var/log/system_health.log
```

**Temperature Monitoring Not Working**
```bash
# Install and configure sensors
sudo apt-get install lm-sensors
sudo sensors-detect
```

### Debug Mode

Enable debug output:
```bash
# Add to script for debugging
set -x  # Enable debug mode
```

### Support

For issues, questions, or contributions:
- 🐛 **Issues**: [GitHub Issues](https://github.com/MSMITH71910/bash-script/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/MSMITH71910/bash-script/discussions)
- 📧 **Contact**: Create an issue for support

## 🤝 Contributing

We welcome contributions! Please see our contributing guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Update documentation
6. Submit a pull request

### Development Guidelines
- Follow bash best practices
- Add comprehensive error handling
- Include detailed comments
- Test on multiple distributions
- Update documentation

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🏆 Portfolio Value

This project demonstrates:

### Technical Skills
- **Advanced Bash Scripting**: Complex logic, error handling, modular design
- **System Administration**: Deep understanding of Linux internals
- **Security Awareness**: Comprehensive security auditing capabilities
- **Monitoring & Alerting**: Production-ready monitoring solution
- **Documentation**: Professional documentation and code comments

### Professional Practices
- **Code Quality**: Clean, maintainable, well-structured code
- **Error Handling**: Robust error detection and recovery
- **Logging**: Comprehensive audit trail and debugging
- **Configuration Management**: Flexible, configurable thresholds
- **User Experience**: Intuitive interface with helpful output

### Real-World Application
- **Production Ready**: Suitable for enterprise environments
- **Automation Friendly**: Designed for integration with monitoring systems
- **Scalable**: Can be extended for specific organizational needs
- **Maintainable**: Easy to modify and enhance

## 📊 Statistics

- **📝 Lines of Code**: 2,000+
- **🔧 Functions**: 50+
- **⚙️ Configuration Options**: 30+
- **🔍 Monitoring Checks**: 25+
- **🛡️ Security Audits**: 15+
- **📊 Metrics Exported**: 20+

## 🔗 Links

- **GitHub Repository**: https://github.com/MSMITH71910/bash-script
- **Documentation**: [Full Documentation](README.md)
- **Issues**: [Report Issues](https://github.com/MSMITH71910/bash-script/issues)
- **Releases**: [Latest Releases](https://github.com/MSMITH71910/bash-script/releases)

---

**⭐ If you find this project useful, please consider giving it a star on GitHub!**

**🚀 This enhanced system monitoring solution showcases enterprise-level bash scripting and system administration skills perfect for technical portfolios and production environments.**