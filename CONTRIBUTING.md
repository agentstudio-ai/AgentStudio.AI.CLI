# Contributing to AgentStudio.AI.CLI

Thank you for your interest in contributing to AgentStudio.AI.CLI! This document provides guidelines and information for contributors.

## Code of Conduct

This project adheres to a code of conduct. By participating, you are expected to uphold this code.

## Getting Started

### Prerequisites

- .NET 8.0 SDK or later
- Git
- A GitHub account

### Development Setup

1. Fork the repository
2. Clone your fork:
   ```bash
   git clone https://github.com/your-username/AgentStudio.AI.CLI.git
   cd AgentStudio.AI.CLI
   ```
3. Create a new branch for your feature:
   ```bash
   git checkout -b feature/your-feature-name
   ```
4. Make your changes
5. Run tests and linting:
   ```bash
   dotnet test
   dotnet build
   ```

## Development Guidelines

### Code Style

- Follow C# coding conventions
- Use meaningful variable and method names
- Add XML documentation for public APIs
- Keep methods focused and single-purpose
- Use async/await patterns where appropriate

### Testing

- Write unit tests for new functionality
- Ensure all tests pass before submitting
- Aim for high test coverage
- Use descriptive test names

### Documentation

- Update documentation for any API changes
- Add examples for new features
- Keep README.md up to date
- Document any breaking changes

## Submitting Changes

### Pull Request Process

1. Ensure your code follows the project's coding standards
2. Run all tests and ensure they pass
3. Update documentation as needed
4. Submit a pull request with a clear description
5. Respond to any feedback or requested changes

### Pull Request Guidelines

- Use a clear, descriptive title
- Provide a detailed description of changes
- Reference any related issues
- Include screenshots for UI changes
- Ensure CI/CD checks pass

## Issue Reporting

### Bug Reports

When reporting bugs, please include:

- A clear, descriptive title
- Steps to reproduce the issue
- Expected vs. actual behavior
- Environment details (OS, .NET version, etc.)
- Any relevant error messages or logs

### Feature Requests

For feature requests, please include:

- A clear description of the feature
- Use cases and benefits
- Any implementation ideas or considerations
- Related issues or discussions

## Code Review Process

- All submissions require review
- Code owners will be automatically requested for review
- Address all feedback before merging
- Maintain a professional and constructive tone

## Release Process

- Releases are managed by project maintainers
- Version numbers follow semantic versioning
- Changelog is updated for each release
- Release notes are generated from the changelog

## Questions?

If you have questions about contributing, please:

- Check existing issues and discussions
- Create a new issue with the "question" label
- Contact the maintainers directly

Thank you for contributing to AgentStudio.AI.CLI!
