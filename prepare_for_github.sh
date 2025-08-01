#!/usr/bin/env bash

# GitHub Repository Preparation Script
# Prepares the Enhanced System Health Check project for GitHub upload

set -o errexit
set -o nounset
set -o pipefail

# Colors
readonly BOLD='\033[1m'
readonly GREEN='\033[0;32m'
readonly BLUE='\033[0;34m'
readonly YELLOW='\033[1;33m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'

# Configuration
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly REPO_URL="https://github.com/MSMITH71910/bash-script.git"

print_header() {
    echo -e "${BOLD}${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${BLUE}║              GITHUB REPOSITORY PREPARATION                  ║${NC}"
    echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo
}

check_git_installation() {
    echo -e "${BLUE}🔍 Checking Git installation...${NC}"
    
    if ! command -v git >/dev/null 2>&1; then
        echo -e "${RED}❌ Git is not installed. Please install Git first:${NC}"
        echo -e "${YELLOW}   Ubuntu/Debian: sudo apt-get install git${NC}"
        echo -e "${YELLOW}   RHEL/CentOS: sudo yum install git${NC}"
        echo -e "${YELLOW}   Fedora: sudo dnf install git${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Git is installed: $(git --version)${NC}"
}

check_repository_files() {
    echo -e "\n${BLUE}📁 Checking repository files...${NC}"
    
    local required_files=(
        "enhanced_system_health_check.sh"
        "README.md"
        "LICENSE"
        ".gitignore"
    )
    
    local missing_files=()
    
    for file in "${required_files[@]}"; do
        if [[ -f "${SCRIPT_DIR}/${file}" ]]; then
            echo -e "${GREEN}✅ ${file}${NC}"
        else
            echo -e "${RED}❌ ${file} (missing)${NC}"
            missing_files+=("${file}")
        fi
    done
    
    if [[ ${#missing_files[@]} -gt 0 ]]; then
        echo -e "\n${RED}❌ Missing required files. Please ensure all files are present.${NC}"
        exit 1
    fi
    
    echo -e "\n${GREEN}✅ All required files are present${NC}"
}

show_file_statistics() {
    echo -e "\n${BLUE}📊 Repository Statistics:${NC}"
    
    local total_files=0
    local total_lines=0
    local script_files=0
    local doc_files=0
    
    for file in "${SCRIPT_DIR}"/*; do
        if [[ -f "${file}" ]]; then
            total_files=$((total_files + 1))
            local lines=$(wc -l < "${file}" 2>/dev/null || echo 0)
            total_lines=$((total_lines + lines))
            
            case "${file}" in
                *.sh) script_files=$((script_files + 1)) ;;
                *.md) doc_files=$((doc_files + 1)) ;;
            esac
        fi
    done
    
    echo -e "   📄 Total Files: ${total_files}"
    echo -e "   📝 Total Lines: ${total_lines}"
    echo -e "   🔧 Script Files: ${script_files}"
    echo -e "   📚 Documentation Files: ${doc_files}"
    
    echo -e "\n${BLUE}📋 File Breakdown:${NC}"
    ls -la "${SCRIPT_DIR}" | grep -E '\.(sh|md|conf)$|LICENSE' | while read -r line; do
        local filename=$(echo "${line}" | awk '{print $9}')
        local size=$(echo "${line}" | awk '{print $5}')
        local permissions=$(echo "${line}" | awk '{print $1}')
        echo -e "   ${filename} (${size} bytes, ${permissions})"
    done
}

initialize_git_repository() {
    echo -e "\n${BLUE}🔧 Initializing Git repository...${NC}"
    
    cd "${SCRIPT_DIR}"
    
    # Initialize git if not already initialized
    if [[ ! -d ".git" ]]; then
        git init
        echo -e "${GREEN}✅ Git repository initialized${NC}"
    else
        echo -e "${YELLOW}ℹ️  Git repository already exists${NC}"
    fi
    
    # Configure git if not configured
    if ! git config user.name >/dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  Git user.name not configured${NC}"
        echo -e "${BLUE}Please configure Git:${NC}"
        echo -e "${YELLOW}   git config --global user.name \"Your Name\"${NC}"
        echo -e "${YELLOW}   git config --global user.email \"your.email@example.com\"${NC}"
    fi
    
    # Add remote origin if not exists
    if ! git remote get-url origin >/dev/null 2>&1; then
        git remote add origin "${REPO_URL}"
        echo -e "${GREEN}✅ Remote origin added: ${REPO_URL}${NC}"
    else
        echo -e "${YELLOW}ℹ️  Remote origin already configured${NC}"
    fi
}

stage_files() {
    echo -e "\n${BLUE}📦 Staging files for commit...${NC}"
    
    cd "${SCRIPT_DIR}"
    
    # Add all files except those in .gitignore
    git add .
    
    # Show staged files
    echo -e "${GREEN}✅ Files staged for commit:${NC}"
    git status --porcelain | while read -r line; do
        echo -e "   ${line}"
    done
}

create_commit() {
    echo -e "\n${BLUE}💾 Creating commit...${NC}"
    
    cd "${SCRIPT_DIR}"
    
    # Check if there are changes to commit
    if git diff --cached --quiet; then
        echo -e "${YELLOW}ℹ️  No changes to commit${NC}"
        return
    fi
    
    # Create commit with descriptive message
    local commit_message="feat: Enhanced System Health Check v2.0 - Enterprise Monitoring Solution

- Complete rewrite with 900+ lines of production-ready code
- Advanced monitoring: CPU, memory, disk, network, services, security
- Container support: Docker, Kubernetes, LXC monitoring
- Database monitoring: MySQL, PostgreSQL, Redis health checks
- Professional reporting: HTML dashboards with charts
- Multi-channel alerting: Email, Slack, desktop notifications
- Configuration management: External config files
- Automation setup: Cron jobs and dependency installation
- Security auditing: SSH, file permissions, user accounts
- Performance benchmarking and trending analysis
- Prometheus integration and modern monitoring support
- Comprehensive documentation and portfolio showcase

This represents a complete transformation from basic monitoring
to enterprise-grade system administration solution."

    git commit -m "${commit_message}"
    echo -e "${GREEN}✅ Commit created successfully${NC}"
}

show_upload_instructions() {
    echo -e "\n${BLUE}🚀 GitHub Upload Instructions:${NC}"
    echo
    echo -e "${BOLD}${YELLOW}STEP 1: Verify Repository Setup${NC}"
    echo -e "   1. Go to: ${REPO_URL}"
    echo -e "   2. Ensure the repository exists and is accessible"
    echo -e "   3. Make sure you have push permissions"
    echo
    echo -e "${BOLD}${YELLOW}STEP 2: Push to GitHub${NC}"
    echo -e "   Run the following commands in this directory:"
    echo -e "${BLUE}   cd ${SCRIPT_DIR}${NC}"
    echo -e "${BLUE}   git push -u origin main${NC}"
    echo
    echo -e "${BOLD}${YELLOW}STEP 3: Verify Upload${NC}"
    echo -e "   1. Visit: ${REPO_URL}"
    echo -e "   2. Verify all files are uploaded correctly"
    echo -e "   3. Check that README.md displays properly"
    echo -e "   4. Ensure all scripts have proper permissions"
    echo
    echo -e "${BOLD}${YELLOW}STEP 4: Repository Settings${NC}"
    echo -e "   1. Add repository description: 'Enterprise System Health Monitoring Solution'"
    echo -e "   2. Add topics: bash, monitoring, system-administration, devops, security"
    echo -e "   3. Enable Issues and Discussions"
    echo -e "   4. Set up branch protection rules if needed"
    echo
    echo -e "${BOLD}${YELLOW}STEP 5: Create Release${NC}"
    echo -e "   1. Go to Releases section"
    echo -e "   2. Create new release with tag 'v2.0.0'"
    echo -e "   3. Use title: 'Enhanced System Health Check v2.0'"
    echo -e "   4. Add release notes from CHANGELOG.md"
}

show_troubleshooting() {
    echo -e "\n${BLUE}🔧 Troubleshooting:${NC}"
    echo
    echo -e "${YELLOW}If you encounter authentication issues:${NC}"
    echo -e "   1. Set up SSH key: ssh-keygen -t ed25519 -C \"your.email@example.com\""
    echo -e "   2. Add to GitHub: cat ~/.ssh/id_ed25519.pub"
    echo -e "   3. Or use personal access token for HTTPS"
    echo
    echo -e "${YELLOW}If push is rejected:${NC}"
    echo -e "   1. Pull first: git pull origin main"
    echo -e "   2. Resolve conflicts if any"
    echo -e "   3. Push again: git push origin main"
    echo
    echo -e "${YELLOW}If repository doesn't exist:${NC}"
    echo -e "   1. Create repository on GitHub first"
    echo -e "   2. Use exact name: 'bash-script'"
    echo -e "   3. Make it public for portfolio visibility"
}

show_portfolio_tips() {
    echo -e "\n${BLUE}💼 Portfolio Enhancement Tips:${NC}"
    echo
    echo -e "${GREEN}Repository Optimization:${NC}"
    echo -e "   ✅ Add comprehensive README with screenshots"
    echo -e "   ✅ Include detailed code comments"
    echo -e "   ✅ Add proper licensing (MIT included)"
    echo -e "   ✅ Create professional documentation"
    echo -e "   ✅ Add contributing guidelines"
    echo
    echo -e "${GREEN}Visibility Enhancement:${NC}"
    echo -e "   ✅ Pin repository to your profile"
    echo -e "   ✅ Add relevant topics/tags"
    echo -e "   ✅ Create detailed release notes"
    echo -e "   ✅ Add project to your resume/LinkedIn"
    echo
    echo -e "${GREEN}Technical Demonstration:${NC}"
    echo -e "   ✅ Use portfolio_showcase.sh for interviews"
    echo -e "   ✅ Highlight specific technical achievements"
    echo -e "   ✅ Explain architecture and design decisions"
    echo -e "   ✅ Demonstrate real-world applications"
}

main() {
    print_header
    
    echo -e "${BLUE}Preparing Enhanced System Health Check for GitHub upload...${NC}"
    echo -e "${BLUE}Repository: ${REPO_URL}${NC}"
    echo
    
    check_git_installation
    check_repository_files
    show_file_statistics
    initialize_git_repository
    stage_files
    create_commit
    show_upload_instructions
    show_troubleshooting
    show_portfolio_tips
    
    echo -e "\n${BOLD}${GREEN}🎉 REPOSITORY PREPARATION COMPLETED!${NC}"
    echo -e "${GREEN}Your Enhanced System Health Check project is ready for GitHub upload.${NC}"
    echo -e "${BLUE}Follow the upload instructions above to publish your portfolio project.${NC}"
    echo
    echo -e "${BOLD}${YELLOW}Next Steps:${NC}"
    echo -e "1. Push to GitHub: ${BLUE}git push -u origin main${NC}"
    echo -e "2. Verify upload at: ${BLUE}${REPO_URL}${NC}"
    echo -e "3. Add to your portfolio and resume"
    echo -e "4. Use in technical interviews"
    echo
}

# Execute main function
main "$@"