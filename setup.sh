#!/bin/bash

################################################################################
# Armory Lite - Installation and Setup Script
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

check_command() {
    if command -v "$1" &> /dev/null; then
        print_success "$1 is installed"
        return 0
    else
        print_error "$1 is not installed"
        return 1
    fi
}

################################################################################
# Main Setup Functions
################################################################################

check_requirements() {
    print_header "Checking Requirements"

    local missing_deps=0

    # Check PHP
    if check_command php; then
        PHP_VERSION=$(php -r "echo PHP_VERSION;")
        print_info "PHP version: $PHP_VERSION"

        # Check required PHP extensions
        REQUIRED_EXTENSIONS=("curl" "json" "mbstring" "pdo" "pdo_mysql" "gd" "zlib")
        for ext in "${REQUIRED_EXTENSIONS[@]}"; do
            if php -m | grep -q "^$ext$"; then
                print_success "PHP extension '$ext' is available"
            else
                print_error "PHP extension '$ext' is missing"
                missing_deps=1
            fi
        done
    else
        missing_deps=1
    fi

    # Check MySQL/MariaDB
    if check_command mysql || check_command mariadb; then
        if command -v mysql &> /dev/null; then
            MYSQL_VERSION=$(mysql --version)
            print_info "MySQL/MariaDB: $MYSQL_VERSION"
        fi
    else
        print_warning "MySQL client not found (optional if using Docker)"
    fi

    # Check Composer
    if ! check_command composer; then
        print_warning "Composer not found. Installing dependencies will be skipped."
    fi

    # Check Node.js and npm (optional)
    if check_command node; then
        NODE_VERSION=$(node --version)
        print_info "Node.js version: $NODE_VERSION"
    else
        print_warning "Node.js not found (optional for frontend build tools)"
    fi

    if check_command npm; then
        NPM_VERSION=$(npm --version)
        print_info "npm version: $NPM_VERSION"
    fi

    # Check Git
    check_command git || print_warning "Git not found"

    # Check Docker (optional)
    if check_command docker; then
        DOCKER_VERSION=$(docker --version)
        print_info "Docker: $DOCKER_VERSION"
    fi

    if check_command docker-compose; then
        COMPOSE_VERSION=$(docker-compose --version)
        print_info "Docker Compose: $COMPOSE_VERSION"
    fi

    if [ $missing_deps -eq 1 ]; then
        print_error "Some required dependencies are missing. Please install them first."
        exit 1
    fi

    print_success "All required dependencies are installed"
}

setup_environment() {
    print_header "Setting up Environment"

    # Create .env file if it doesn't exist
    if [ ! -f .env ]; then
        if [ -f .env.example ]; then
            cp .env.example .env
            print_success "Created .env file from .env.example"
            print_warning "Please edit .env file with your configuration before continuing"

            read -p "Do you want to edit .env now? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                ${EDITOR:-nano} .env
            fi
        else
            print_warning ".env.example not found, skipping .env creation"
        fi
    else
        print_info ".env file already exists"
    fi

    # Create config files
    if [ ! -f app/config/config.php ]; then
        if [ -f app/config/config.php-default ]; then
            cp app/config/config.php-default app/config/config.php
            print_success "Created app/config/config.php"
        fi
    else
        print_info "app/config/config.php already exists"
    fi

    if [ ! -f app/config/database.php ]; then
        if [ -f app/config/database.php-default ]; then
            cp app/config/database.php-default app/config/database.php
            print_success "Created app/config/database.php"
            print_warning "Please edit app/config/database.php with your database credentials"
        fi
    else
        print_info "app/config/database.php already exists"
    fi
}

setup_directories() {
    print_header "Creating Required Directories"

    DIRS=(
        "app/tmp/cache/models"
        "app/tmp/cache/persistent"
        "app/tmp/cache/views"
        "app/tmp/logs"
        "app/tmp/sessions"
        "app/tmp/tests"
        "app/webroot/img/icons"
    )

    for dir in "${DIRS[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            print_success "Created directory: $dir"
        else
            print_info "Directory already exists: $dir"
        fi
    done
}

set_permissions() {
    print_header "Setting Permissions"

    # Make tmp directories writable
    chmod -R 755 app/tmp
    print_success "Set permissions for app/tmp/"

    # Make icons directory writable
    if [ -d "app/webroot/img/icons" ]; then
        chmod -R 755 app/webroot/img/icons
        print_success "Set permissions for app/webroot/img/icons/"
    fi

    print_warning "Note: You may need to adjust ownership for your web server user"
    print_info "Example: sudo chown -R www-data:www-data app/tmp app/webroot/img/icons"
}

install_dependencies() {
    print_header "Installing Dependencies"

    # Install PHP dependencies with Composer
    if command -v composer &> /dev/null; then
        if [ -f composer.json ]; then
            print_info "Installing PHP dependencies..."
            composer install --no-interaction
            print_success "PHP dependencies installed"
        fi
    else
        print_warning "Composer not available, skipping PHP dependencies"
    fi

    # Install Node.js dependencies
    if command -v npm &> /dev/null; then
        if [ -f package.json ]; then
            read -p "Install Node.js dependencies? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                print_info "Installing Node.js dependencies..."
                npm install
                print_success "Node.js dependencies installed"
            fi
        fi
    else
        print_warning "npm not available, skipping Node.js dependencies"
    fi
}

clear_cache() {
    print_header "Clearing Cache"

    rm -rf app/tmp/cache/models/*
    rm -rf app/tmp/cache/persistent/*
    rm -rf app/tmp/cache/views/*

    print_success "Cache cleared"
}

show_next_steps() {
    print_header "Setup Complete!"

    echo -e "${GREEN}Armory Lite has been set up successfully!${NC}\n"

    echo -e "${YELLOW}Next Steps:${NC}"
    echo -e "  1. Configure your database credentials in:"
    echo -e "     ${BLUE}app/config/database.php${NC}"
    echo -e ""
    echo -e "  2. Add your Battle.net API key in:"
    echo -e "     ${BLUE}app/config/config.php${NC} or ${BLUE}.env${NC}"
    echo -e ""
    echo -e "  3. Import the database schema:"
    echo -e "     ${BLUE}mysql -u root -p armorylite < database/schema.sql${NC}"
    echo -e ""
    echo -e "  4. Configure your web server to point to:"
    echo -e "     ${BLUE}app/webroot/${NC}"
    echo -e ""
    echo -e "  5. Or use Docker:"
    echo -e "     ${BLUE}docker-compose up -d${NC}"
    echo -e ""
    echo -e "${YELLOW}For detailed instructions, see:${NC} ${BLUE}INSTALL.md${NC}\n"
}

################################################################################
# Main Script
################################################################################

main() {
    print_header "Armory Lite - Installation Script"

    check_requirements
    setup_environment
    setup_directories
    set_permissions
    install_dependencies
    clear_cache
    show_next_steps
}

# Run main function
main
