# Contributing to Enhanced System Health Check

Thank you for your interest in contributing to this project! This document provides guidelines and information for contributors.

## 🤝 How to Contribute

### Reporting Issues

1. **Search existing issues** first to avoid duplicates
2. **Use the issue template** when creating new issues
3. **Provide detailed information** including:
   - Operating system and version
   - Bash version (`bash --version`)
   - Steps to reproduce the issue
   - Expected vs actual behavior
   - Relevant log output

### Suggesting Enhancements

1. **Check existing feature requests** to avoid duplicates
2. **Describe the enhancement** in detail
3. **Explain the use case** and benefits
4. **Consider backward compatibility**

### Code Contributions

#### Getting Started

1. **Fork the repository**
2. **Clone your fork**:
   ```bash
   git clone https://github.com/yourusername/bash-script.git
   cd bash-script
   ```
3. **Create a feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

#### Development Guidelines

##### Code Style

- **Use 4 spaces** for indentation (no tabs)
- **Follow bash best practices**:
  - Use `set -o errexit`, `set -o nounset`, `set -o pipefail`
  - Quote variables: `"${variable}"`
  - Use `readonly` for constants
  - Use `local` for function variables

- **Function naming**: Use descriptive names with underscores
  ```bash
  check_system_resources() {
      local cpu_usage
      # function implementation
  }
  ```

- **Comments**: Add comprehensive comments
  ```bash
  # Check CPU temperature from thermal zones
  # Returns: temperature in Celsius or "N/A" if unavailable
  get_cpu_temperature() {
      # implementation
  }
  ```

##### Error Handling

- **Always handle errors gracefully**
- **Use meaningful error messages**
- **Log errors appropriately**
- **Provide fallback behavior when possible**

```bash
# Good error handling example
if ! command -v systemctl >/dev/null 2>&1; then
    log_message "WARNING" "systemctl not available, skipping service checks"
    return 1
fi
```

##### Testing

- **Test on multiple Linux distributions**:
  - Ubuntu/Debian
  - RHEL/CentOS/Fedora
  - SUSE
  - Arch Linux

- **Test with different privilege levels**:
  - Regular user
  - Sudo access
  - Root user

- **Test edge cases**:
  - Missing dependencies
  - Insufficient permissions
  - Network connectivity issues
  - High system load

#### Commit Guidelines

##### Commit Message Format

```
type(scope): brief description

Detailed explanation of the change (if needed)

- List specific changes
- Reference issues: Fixes #123
```

##### Types

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

##### Examples

```
feat(monitoring): add container memory usage tracking

- Add Docker container memory monitoring
- Include memory limits and usage percentages
- Update HTML dashboard with container metrics

Fixes #45
```

```
fix(security): handle missing SSH config file gracefully

- Check if sshd_config exists before parsing
- Provide fallback values for missing configurations
- Add appropriate warning messages

Fixes #67
```

#### Pull Request Process

1. **Update documentation** if needed
2. **Add or update tests** for new functionality
3. **Ensure all tests pass**
4. **Update CHANGELOG.md** with your changes
5. **Create a pull request** with:
   - Clear title and description
   - Reference to related issues
   - Screenshots for UI changes
   - Testing information

##### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement
- [ ] Code refactoring

## Testing
- [ ] Tested on Ubuntu/Debian
- [ ] Tested on RHEL/CentOS
- [ ] Tested with regular user privileges
- [ ] Tested with sudo/root privileges
- [ ] Added/updated tests

## Checklist
- [ ] Code follows project style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No new warnings introduced
- [ ] Backward compatibility maintained

## Related Issues
Fixes #(issue number)
```

## 🧪 Testing

### Manual Testing

```bash
# Test basic functionality
./enhanced_system_health_check.sh --quick

# Test with different options
./enhanced_system_health_check.sh --no-color
./enhanced_system_health_check.sh --quiet

# Test error conditions
./enhanced_system_health_check.sh --invalid-option
```

### Automated Testing

```bash
# Run test suite (if available)
./test_script.sh

# Test installation
sudo ./setup_cron.sh

# Test uninstallation
sudo ./uninstall_health_check.sh
```

## 📚 Documentation

### Code Documentation

- **Add function headers** with description, parameters, and return values
- **Comment complex logic** and algorithms
- **Document configuration options**
- **Include usage examples**

### User Documentation

- **Update README.md** for new features
- **Add configuration examples**
- **Include troubleshooting information**
- **Provide usage scenarios**

## 🔒 Security Considerations

### Security Review

- **Validate all inputs** to prevent injection attacks
- **Use secure file permissions** for sensitive data
- **Avoid hardcoded credentials** or sensitive information
- **Follow principle of least privilege**

### Sensitive Data

- **Never commit** passwords, API keys, or certificates
- **Use configuration files** for sensitive settings
- **Document security requirements** clearly

## 🚀 Release Process

### Version Numbers

We follow [Semantic Versioning](https://semver.org/):
- **MAJOR**: Incompatible API changes
- **MINOR**: New functionality (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

### Release Checklist

1. **Update version numbers** in scripts
2. **Update CHANGELOG.md**
3. **Test thoroughly** on multiple platforms
4. **Create release notes**
5. **Tag the release**
6. **Update documentation**

## 🏆 Recognition

Contributors will be recognized in:
- **README.md** contributors section
- **CHANGELOG.md** for their contributions
- **Release notes** for significant contributions

## 📞 Getting Help

- **GitHub Discussions**: For questions and general discussion
- **GitHub Issues**: For bug reports and feature requests
- **Code Review**: Request reviews from maintainers

## 📋 Code of Conduct

### Our Standards

- **Be respectful** and inclusive
- **Provide constructive feedback**
- **Focus on the code**, not the person
- **Help others learn** and grow

### Unacceptable Behavior

- Harassment or discrimination
- Trolling or insulting comments
- Personal attacks
- Publishing private information

## 🎯 Development Priorities

### High Priority
- Bug fixes and security issues
- Performance improvements
- Documentation updates
- Cross-platform compatibility

### Medium Priority
- New monitoring features
- Integration improvements
- User experience enhancements
- Code refactoring

### Low Priority
- Nice-to-have features
- Experimental functionality
- Advanced customization options

Thank you for contributing to the Enhanced System Health Check project! Your contributions help make this tool better for everyone.