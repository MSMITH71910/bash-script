#!/usr/bin/env bash

# Portfolio Showcase Script
# Demonstrates the comprehensive system monitoring solution
# Perfect for technical interviews and portfolio presentations

set -o errexit
set -o nounset

# Colors and formatting
readonly BOLD='\033[1m'
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly PURPLE='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

# Script directory
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Portfolio presentation function
show_portfolio_header() {
    clear
    echo -e "${BOLD}${BLUE}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${BLUE}║                    SYSTEM MONITORING PORTFOLIO SHOWCASE                     ║${NC}"
    echo -e "${BOLD}${BLUE}║                         Professional DevOps Solution                        ║${NC}"
    echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo
    echo -e "${CYAN}👨‍💻 Demonstrating advanced bash scripting and system administration skills${NC}"
    echo -e "${CYAN}🏢 Enterprise-ready monitoring solution with professional practices${NC}"
    echo -e "${CYAN}🔧 Production-quality code with comprehensive documentation${NC}"
    echo
}

# Show technical skills demonstrated
show_technical_skills() {
    echo -e "${BOLD}${PURPLE}🎯 TECHNICAL SKILLS DEMONSTRATED:${NC}"
    echo
    echo -e "${GREEN}📋 Advanced Bash Scripting:${NC}"
    echo -e "   • Complex error handling with line-number reporting"
    echo -e "   • Modular function design with parameter validation"
    echo -e "   • Advanced string manipulation and regex patterns"
    echo -e "   • Process substitution and pipeline management"
    echo -e "   • Array manipulation and associative arrays"
    echo
    echo -e "${GREEN}🖥️  System Administration:${NC}"
    echo -e "   • Deep Linux internals knowledge (proc, sys filesystems)"
    echo -e "   • Service management with systemd integration"
    echo -e "   • Security auditing and hardening practices"
    echo -e "   • Performance monitoring and resource analysis"
    echo -e "   • Log analysis and system troubleshooting"
    echo
    echo -e "${GREEN}🔒 Security & Compliance:${NC}"
    echo -e "   • SSH configuration auditing"
    echo -e "   • File permission analysis and SUID detection"
    echo -e "   • User account security validation"
    echo -e "   • Network security assessment"
    echo -e "   • Vulnerability scanning practices"
    echo
    echo -e "${GREEN}📊 DevOps & Monitoring:${NC}"
    echo -e "   • Prometheus metrics export"
    echo -e "   • InfluxDB integration"
    echo -e "   • Grafana-compatible data formats"
    echo -e "   • Alerting and notification systems"
    echo -e "   • CI/CD pipeline integration"
    echo
}

# Show code quality practices
show_code_quality() {
    echo -e "${BOLD}${PURPLE}✨ CODE QUALITY & PROFESSIONAL PRACTICES:${NC}"
    echo
    echo -e "${GREEN}🏗️  Architecture & Design:${NC}"
    echo -e "   • Modular, maintainable code structure"
    echo -e "   • Configuration-driven approach"
    echo -e "   • Separation of concerns"
    echo -e "   • Extensible plugin architecture"
    echo
    echo -e "${GREEN}🛡️  Error Handling & Reliability:${NC}"
    echo -e "   • Comprehensive error trapping"
    echo -e "   • Graceful degradation on failures"
    echo -e "   • Input validation and sanitization"
    echo -e "   • Resource cleanup and leak prevention"
    echo
    echo -e "${GREEN}📚 Documentation & Maintenance:${NC}"
    echo -e "   • Comprehensive inline documentation"
    echo -e "   • Professional README with examples"
    echo -e "   • Configuration templates and guides"
    echo -e "   • Troubleshooting and FAQ sections"
    echo
    echo -e "${GREEN}🔄 Automation & Integration:${NC}"
    echo -e "   • Cron job automation setup"
    echo -e "   • Email and Slack notifications"
    echo -e "   • Web dashboard generation"
    echo -e "   • API integration capabilities"
    echo
}

# Demonstrate script capabilities
demonstrate_capabilities() {
    echo -e "${BOLD}${PURPLE}🚀 LIVE DEMONSTRATION:${NC}"
    echo
    
    # Show available scripts
    echo -e "${CYAN}📁 Available Scripts:${NC}"
    ls -la "${SCRIPT_DIR}"/*.sh | while read -r line; do
        local filename=$(echo "${line}" | awk '{print $9}' | xargs basename)
        local size=$(echo "${line}" | awk '{print $5}')
        echo -e "   📄 ${filename} (${size} bytes)"
    done
    echo
    
    # Show configuration files
    echo -e "${CYAN}⚙️  Configuration Files:${NC}"
    ls -la "${SCRIPT_DIR}"/*.conf "${SCRIPT_DIR}"/*.md 2>/dev/null | while read -r line; do
        local filename=$(echo "${line}" | awk '{print $9}' | xargs basename)
        echo -e "   📋 ${filename}"
    done
    echo
    
    # Demonstrate help system
    echo -e "${CYAN}❓ Help System Demonstration:${NC}"
    if [[ -f "${SCRIPT_DIR}/enhanced_system_health_check.sh" ]]; then
        echo -e "${YELLOW}Running: ./enhanced_system_health_check.sh --help${NC}"
        echo
        "${SCRIPT_DIR}/enhanced_system_health_check.sh" --help | head -15
        echo -e "   ${YELLOW}... (truncated for demo)${NC}"
    fi
    echo
}

# Show real-world applications
show_real_world_applications() {
    echo -e "${BOLD}${PURPLE}🌍 REAL-WORLD APPLICATIONS:${NC}"
    echo
    echo -e "${GREEN}🏢 Enterprise Environments:${NC}"
    echo -e "   • Production server monitoring"
    echo -e "   • Compliance auditing (SOX, HIPAA, PCI-DSS)"
    echo -e "   • Incident response automation"
    echo -e "   • Capacity planning and forecasting"
    echo
    echo -e "${GREEN}☁️  Cloud & DevOps:${NC}"
    echo -e "   • AWS/Azure/GCP instance monitoring"
    echo -e "   • Kubernetes cluster health checks"
    echo -e "   • Docker container monitoring"
    echo -e "   • CI/CD pipeline integration"
    echo
    echo -e "${GREEN}🔧 System Administration:${NC}"
    echo -e "   • Daily health check automation"
    echo -e "   • Proactive issue detection"
    echo -e "   • Performance trend analysis"
    echo -e "   • Security posture assessment"
    echo
    echo -e "${GREEN}📊 Monitoring Integration:${NC}"
    echo -e "   • Nagios/Icinga plugin"
    echo -e "   • Prometheus metrics exporter"
    echo -e "   • Grafana dashboard data source"
    echo -e "   • ELK stack log integration"
    echo
}

# Show portfolio value
show_portfolio_value() {
    echo -e "${BOLD}${PURPLE}💼 PORTFOLIO VALUE PROPOSITION:${NC}"
    echo
    echo -e "${GREEN}🎯 What This Demonstrates:${NC}"
    echo -e "   ✅ Advanced technical skills beyond basic scripting"
    echo -e "   ✅ Understanding of enterprise monitoring needs"
    echo -e "   ✅ Security-first mindset and best practices"
    echo -e "   ✅ Professional development standards"
    echo -e "   ✅ Real-world problem-solving capabilities"
    echo
    echo -e "${GREEN}🏆 Competitive Advantages:${NC}"
    echo -e "   • Production-ready code quality"
    echo -e "   • Comprehensive documentation"
    echo -e "   • Extensible and maintainable design"
    echo -e "   • Integration with modern toolchains"
    echo -e "   • Demonstrates continuous learning"
    echo
    echo -e "${GREEN}💡 Interview Talking Points:${NC}"
    echo -e "   • \"I built a comprehensive monitoring solution...\""
    echo -e "   • \"This demonstrates my understanding of...\""
    echo -e "   • \"I can integrate with your existing tools...\""
    echo -e "   • \"The modular design allows for easy extension...\""
    echo -e "   • \"I follow security best practices such as...\""
    echo
}

# Interactive demo menu
interactive_demo() {
    while true; do
        echo -e "${BOLD}${BLUE}🎮 INTERACTIVE DEMONSTRATION MENU:${NC}"
        echo
        echo -e "${CYAN}1.${NC} Run Quick Health Check (--quick --no-color)"
        echo -e "${CYAN}2.${NC} Show Advanced Monitoring Features"
        echo -e "${CYAN}3.${NC} Generate HTML Report"
        echo -e "${CYAN}4.${NC} Display Configuration Options"
        echo -e "${CYAN}5.${NC} Show Code Structure Analysis"
        echo -e "${CYAN}6.${NC} Exit Demo"
        echo
        read -p "Select option (1-6): " choice
        
        case $choice in
            1)
                echo -e "\n${YELLOW}🔍 Running Quick Health Check...${NC}"
                if [[ -f "${SCRIPT_DIR}/enhanced_system_health_check.sh" ]]; then
                    "${SCRIPT_DIR}/enhanced_system_health_check.sh" --quick --no-color 2>/dev/null | head -30
                    echo -e "${YELLOW}... (output truncated for demo)${NC}"
                else
                    echo -e "${RED}❌ Health check script not found${NC}"
                fi
                ;;
            2)
                echo -e "\n${YELLOW}🔬 Advanced Monitoring Features:${NC}"
                if [[ -f "${SCRIPT_DIR}/advanced_monitoring.sh" ]]; then
                    echo -e "✅ Performance trending and anomaly detection"
                    echo -e "✅ Container and virtualization monitoring"
                    echo -e "✅ Database health checks"
                    echo -e "✅ Web server monitoring"
                    echo -e "✅ Backup status verification"
                    echo -e "✅ Prometheus metrics export"
                else
                    echo -e "${RED}❌ Advanced monitoring script not found${NC}"
                fi
                ;;
            3)
                echo -e "\n${YELLOW}📊 HTML Report Generation:${NC}"
                if [[ -f "${SCRIPT_DIR}/master_health_monitor.sh" ]]; then
                    echo -e "✅ Comprehensive HTML dashboard"
                    echo -e "✅ Interactive charts and graphs"
                    echo -e "✅ Mobile-responsive design"
                    echo -e "✅ Professional styling and branding"
                    echo -e "✅ Automated browser opening"
                else
                    echo -e "${RED}❌ Master monitor script not found${NC}"
                fi
                ;;
            4)
                echo -e "\n${YELLOW}⚙️  Configuration Options:${NC}"
                if [[ -f "${SCRIPT_DIR}/health_check.conf" ]]; then
                    echo -e "✅ External configuration file"
                    echo -e "✅ Customizable thresholds"
                    echo -e "✅ Service monitoring lists"
                    echo -e "✅ Notification settings"
                    echo -e "✅ Security audit parameters"
                    head -20 "${SCRIPT_DIR}/health_check.conf" | grep -E "^[A-Z]" | head -5
                    echo -e "${YELLOW}... (showing first 5 configuration options)${NC}"
                else
                    echo -e "${RED}❌ Configuration file not found${NC}"
                fi
                ;;
            5)
                echo -e "\n${YELLOW}🏗️  Code Structure Analysis:${NC}"
                echo -e "📊 Script Statistics:"
                local total_lines=0
                local total_functions=0
                for script in "${SCRIPT_DIR}"/*.sh; do
                    if [[ -f "$script" ]]; then
                        local lines=$(wc -l < "$script")
                        local functions=$(grep -c "^[a-zA-Z_][a-zA-Z0-9_]*() {" "$script" || echo 0)
                        total_lines=$((total_lines + lines))
                        total_functions=$((total_functions + functions))
                        echo -e "   📄 $(basename "$script"): ${lines} lines, ${functions} functions"
                    fi
                done
                echo -e "   📈 Total: ${total_lines} lines of code, ${total_functions} functions"
                ;;
            6)
                echo -e "\n${GREEN}👋 Thank you for viewing the portfolio demonstration!${NC}"
                break
                ;;
            *)
                echo -e "\n${RED}❌ Invalid option. Please select 1-6.${NC}"
                ;;
        esac
        echo
        read -p "Press Enter to continue..." -r
        echo
    done
}

# Main presentation function
main() {
    show_portfolio_header
    
    echo -e "${BOLD}${YELLOW}🎬 PORTFOLIO PRESENTATION STARTING...${NC}"
    echo
    read -p "Press Enter to begin the showcase..." -r
    
    show_portfolio_header
    show_technical_skills
    echo
    read -p "Press Enter to continue..." -r
    
    show_portfolio_header
    show_code_quality
    echo
    read -p "Press Enter to continue..." -r
    
    show_portfolio_header
    demonstrate_capabilities
    echo
    read -p "Press Enter to continue..." -r
    
    show_portfolio_header
    show_real_world_applications
    echo
    read -p "Press Enter to continue..." -r
    
    show_portfolio_header
    show_portfolio_value
    echo
    read -p "Press Enter for interactive demo..." -r
    
    show_portfolio_header
    interactive_demo
    
    # Final summary
    echo -e "${BOLD}${GREEN}🎉 PORTFOLIO SHOWCASE COMPLETED!${NC}"
    echo
    echo -e "${CYAN}📋 Summary of What Was Demonstrated:${NC}"
    echo -e "   ✅ Professional-grade system monitoring solution"
    echo -e "   ✅ Advanced bash scripting techniques"
    echo -e "   ✅ Enterprise security and compliance features"
    echo -e "   ✅ Modern DevOps integration capabilities"
    echo -e "   ✅ Production-ready code quality"
    echo
    echo -e "${BOLD}${BLUE}💼 This portfolio piece demonstrates the kind of technical expertise${NC}"
    echo -e "${BOLD}${BLUE}   and professional development practices that employers value${NC}"
    echo -e "${BOLD}${BLUE}   in senior system administrators and DevOps engineers.${NC}"
    echo
    echo -e "${YELLOW}🔗 Next Steps:${NC}"
    echo -e "   • Add this to your GitHub portfolio"
    echo -e "   • Include in technical interviews"
    echo -e "   • Customize for specific job requirements"
    echo -e "   • Extend with additional monitoring features"
    echo
}

# Execute main function
main "$@"