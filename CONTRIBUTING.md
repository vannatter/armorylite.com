# Contributing to Armory Lite

Thank you for your interest in contributing to Armory Lite! This document provides guidelines and instructions for contributing.

## Table of Contents

1. [Code of Conduct](#code-of-conduct)
2. [Getting Started](#getting-started)
3. [Development Setup](#development-setup)
4. [Making Changes](#making-changes)
5. [Coding Standards](#coding-standards)
6. [Commit Messages](#commit-messages)
7. [Pull Request Process](#pull-request-process)
8. [Testing](#testing)
9. [Documentation](#documentation)

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive criticism
- Assume good intentions

## Getting Started

### Prerequisites

Before you begin, ensure you have:

- PHP 7.4+ installed
- MySQL/MariaDB database
- Git for version control
- A Battle.net API key
- Composer for PHP dependencies
- Node.js and npm (for frontend development)

### Fork and Clone

1. Fork the repository on GitHub
2. Clone your fork locally:

```bash
git clone https://github.com/YOUR_USERNAME/armorylite.com.git
cd armorylite.com
```

3. Add the upstream repository:

```bash
git remote add upstream https://github.com/ORIGINAL_OWNER/armorylite.com.git
```

## Development Setup

### Using Docker (Recommended)

```bash
# Copy environment file
cp .env.example .env

# Edit with your settings
nano .env

# Start containers
docker-compose up -d

# View logs
docker-compose logs -f
```

### Manual Setup

```bash
# Run setup script
./setup.sh

# Install dependencies
composer install
npm install

# Configure your environment
cp .env.example .env
# Edit .env with your configuration
```

## Making Changes

### Branching Strategy

1. Create a feature branch from `main`:

```bash
git checkout main
git pull upstream main
git checkout -b feature/your-feature-name
```

Branch naming conventions:
- `feature/` - New features
- `bugfix/` - Bug fixes
- `hotfix/` - Urgent fixes
- `refactor/` - Code refactoring
- `docs/` - Documentation updates

### Development Workflow

1. Make your changes in your feature branch
2. Test your changes thoroughly
3. Commit your changes with clear messages
4. Push to your fork
5. Create a pull request

### Keep Your Branch Updated

```bash
# Fetch latest changes from upstream
git fetch upstream

# Rebase your branch on upstream/main
git rebase upstream/main

# Force push to your fork (only for feature branches!)
git push origin feature/your-feature-name --force
```

## Coding Standards

### PHP Code Style

Follow CakePHP coding standards:

```php
<?php
// Class names in PascalCase
class CharacterController extends AppController {

    // Method names in camelCase
    public function viewProfile($characterName, $realm) {
        // Indentation: 1 tab (4 spaces)
        // Opening brace on same line

        // Variables in camelCase
        $characterData = $this->Character->findByNameAndRealm($characterName, $realm);

        // Use meaningful variable names
        if (!empty($characterData)) {
            $this->set('character', $characterData);
        }
    }
}
?>
```

### JavaScript Code Style

Follow ES6+ standards:

```javascript
// Use const/let, not var
const apiUrl = '/api/character';
let characterData = null;

// Function names in camelCase
function fetchCharacterData(name, realm) {
  // Use arrow functions when appropriate
  return fetch(`${apiUrl}/${realm}/${name}`)
    .then(response => response.json())
    .catch(error => console.error('Error:', error));
}

// Use template literals
console.log(`Loading character: ${name} from ${realm}`);
```

### CSS/SCSS

```css
/* Use meaningful class names */
.character-profile {
  /* Properties in alphabetical order */
  background-color: #fff;
  border: 1px solid #ddd;
  padding: 20px;
}

/* Use BEM naming convention */
.character-profile__header {
  font-size: 24px;
  font-weight: bold;
}

.character-profile__stats--highlight {
  color: #0066cc;
}
```

### Database Queries

```php
// Use prepared statements
$character = $this->Character->find('first', array(
    'conditions' => array(
        'Character.name' => $name,
        'Character.realm' => $realm
    )
));

// Avoid raw SQL when possible
// If necessary, use proper escaping
$sql = "SELECT * FROM characters WHERE name = ? AND realm = ?";
```

## Commit Messages

Write clear, descriptive commit messages:

### Format

```
Type: Brief description (50 chars or less)

More detailed explanation if needed (wrap at 72 chars).
Explain the problem that this commit is solving and why
this change is necessary.

- Bullet points are okay
- Use present tense ("Add feature" not "Added feature")
- Reference issues and pull requests

Fixes #123
```

### Types

- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `style:` - Code style changes (formatting, etc.)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks

### Examples

```
feat: Add character achievement tracking

Implements Battle.net API integration for fetching and
displaying character achievements. Includes caching to
reduce API calls.

Fixes #42
```

```
fix: Resolve character name encoding issues

Character names with special characters were not being
properly handled. Updated encoding to UTF-8mb4 to support
all character sets.

Fixes #56
```

## Pull Request Process

### Before Submitting

- [ ] Code follows project style guidelines
- [ ] All tests pass
- [ ] No console errors or warnings
- [ ] Documentation updated if needed
- [ ] Commit messages are clear and descriptive
- [ ] Branch is up to date with main

### Submitting a Pull Request

1. Push your changes to your fork
2. Go to the original repository on GitHub
3. Click "New Pull Request"
4. Select your feature branch
5. Fill out the PR template:

```markdown
## Description
Brief description of what this PR does

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Changes Made
- List specific changes
- Include important details
- Reference related issues

## Testing
Describe how you tested your changes

## Screenshots (if applicable)
Add screenshots for UI changes

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added to complex code
- [ ] Documentation updated
- [ ] No new warnings generated
- [ ] Tests added/updated
- [ ] All tests passing
```

### PR Review Process

1. Maintainers will review your PR
2. Address any requested changes
3. Once approved, your PR will be merged
4. Your contribution will be credited

## Testing

### Running Tests

```bash
# PHP unit tests
./cake/console/cake testsuite app all

# JavaScript tests (if configured)
npm test

# Linting
composer lint
npm run lint
```

### Writing Tests

Add tests for new features:

```php
<?php
class CharacterTest extends CakeTestCase {
    public function testFindCharacter() {
        $result = $this->Character->findByName('TestChar');
        $this->assertNotEmpty($result);
        $this->assertEqual($result['Character']['name'], 'TestChar');
    }
}
?>
```

## Documentation

### Code Comments

```php
/**
 * Fetches character data from Battle.net API
 *
 * @param string $name Character name
 * @param string $realm Server realm
 * @param string $region Region (us, eu, kr, tw, cn)
 * @return array Character data or empty array on failure
 */
public function fetchCharacterData($name, $realm, $region = 'us') {
    // Implementation
}
```

### Update Documentation

When making changes, update:
- README.md - For user-facing changes
- INSTALL.md - For setup/configuration changes
- Code comments - For implementation details
- API documentation - For API changes

## Questions?

If you have questions:
- Check existing issues and documentation
- Ask in pull request comments
- Open a new issue for discussion

## Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Release notes
- Project README

Thank you for contributing to Armory Lite!
