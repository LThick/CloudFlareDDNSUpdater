# Contributing to Cloudflare DDNS Updater

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## How to Contribute

### Reporting Bugs

If you find a bug, please open an issue with:

- **Clear title** - Describe the problem concisely
- **System information** - Linux distribution and version
- **Steps to reproduce** - Detailed steps to recreate the issue
- **Expected behavior** - What you expected to happen
- **Actual behavior** - What actually happened
- **Error messages** - Any relevant error output
- **Configuration** - Relevant parts of your setup (sanitize credentials!)

### Suggesting Enhancements

Enhancement suggestions are welcome! Please include:

- **Use case** - What problem does this solve?
- **Proposed solution** - How should it work?
- **Alternatives considered** - Other approaches you thought about
- **Implementation ideas** - Technical approach (if applicable)

### Pull Requests

1. **Fork the repository**
   ```bash
   git clone https://github.com/yourusername/cloudflare-ddns.git
   cd cloudflare-ddns
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow the existing code style
   - Add comments for complex logic
   - Update documentation if needed
   - Test your changes thoroughly

4. **Commit your changes**
   ```bash
   git commit -m "Add feature: brief description"
   ```
   
   Use clear, descriptive commit messages:
   - `Add feature: description` - New features
   - `Fix: description` - Bug fixes
   - `Update: description` - Updates to existing features
   - `Docs: description` - Documentation changes

5. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Open a Pull Request**
   - Describe what your PR does
   - Reference any related issues
   - Explain your approach
   - List any breaking changes

## Development Guidelines

### Code Style

- Use **4 spaces** for indentation (no tabs)
- Keep lines under **100 characters** where possible
- Use **descriptive variable names**
- Add **comments** for non-obvious logic
- Follow **bash best practices**:
  - Quote variables: `"$VARIABLE"`
  - Use `[[ ]]` for conditionals
  - Check command exit codes
  - Handle errors gracefully

### Testing

Before submitting a PR:

1. **Test the script manually**
   ```bash
   ./cloudflare-ddns.sh
   ```

2. **Test error conditions**
   - Invalid API token
   - Missing configuration
   - Network failures
   - Wrong WiFi network

3. **Test with different configurations**
   - With and without WiFi checking
   - Different TTL values
   - Proxied and non-proxied

4. **Test cron compatibility**
   ```bash
   # Simulate cron environment
   env -i HOME=$HOME USER=$USER PATH=/usr/bin:/bin bash cloudflare-ddns.sh
   ```

### Documentation

- Update `README.md` for user-facing changes
- Update `CLOUDFLARE_DDNS_SETUP.md` for setup changes
- Add inline comments for complex code
- Include usage examples where helpful

## Project Structure

```
cloudflare-ddns/
├── README.md                      # Main documentation
├── CLOUDFLARE_DDNS_SETUP.md      # Detailed setup guide
├── LICENSE                        # MIT License
├── CONTRIBUTING.md               # This file
├── .gitignore                    # Git ignore rules
├── cloudflare-ddns.sh            # Main script
├── setup-cloudflare-ddns.sh      # Setup helper
└── cloudflare-ddns.env.example   # Example configuration
```

## What We're Looking For

### Priority Areas

- 🐛 **Bug fixes** - Fixes for reported issues
- 📖 **Documentation improvements** - Clearer instructions, examples
- ✨ **Feature enhancements** - Useful additions (discuss first!)
- 🧪 **Testing improvements** - Better error handling, edge cases
- 🌍 **Distribution support** - Testing on different Linux distros

### Features We'd Welcome

- IPv6 support (AAAA records)
- Multiple DNS record updates in one run
- Notification systems (email, webhooks)
- Better logging options
- Systemd service integration
- Docker container support

### Out of Scope

- macOS support (fundamental incompatibilities)
- Windows support (use WSL instead)
- GUI interfaces (keep it simple and scriptable)
- Alternative DNS providers (Cloudflare-specific)

## Code of Conduct

### Our Standards

- Be respectful and inclusive
- Welcome newcomers and beginners
- Accept constructive criticism gracefully
- Focus on what's best for the project
- Show empathy towards others

### Unacceptable Behavior

- Harassment or discriminatory language
- Personal attacks or insults
- Trolling or inflammatory comments
- Publishing others' private information
- Any unprofessional conduct

## Questions?

- 💬 Open a [Discussion](https://github.com/yourusername/cloudflare-ddns/discussions)
- 🐛 Check [existing issues](https://github.com/yourusername/cloudflare-ddns/issues)
- 📧 Contact the maintainers (see README)

## Recognition

Contributors will be acknowledged in:
- GitHub contributors list
- Release notes for significant contributions
- README acknowledgments section (for major features)

Thank you for contributing to make this project better! 🎉
