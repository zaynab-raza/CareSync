# Contributing to CareSync

This document describes the team's basic collaboration workflow.

## Branches
- `main`: stable version of the project.
- `dev`: integration branch for completed and tested work.
- `feature/<short-name>`: branch for an individual feature or task.

Examples:
- `feature/document-vault`
- `feature/medicine-reminders`
- `feature/appointment-management`

## Workflow
1. Start from the latest `dev` branch.
2. Create a feature branch for your task.
3. Make focused changes and commit them with clear messages.
4. Push your branch to GitHub.
5. Open a Pull Request (PR) targeting `dev`.
6. Ask the other member to review the changes.
7. Resolve feedback and merge after review and testing.

## Commit Messages
Use short, descriptive commit messages. Examples:
- `docs: add project overview`
- `feat: add medicine form`
- `fix: correct reminder scheduling`
- `test: add document vault tests`

## Collaboration Guidelines
- Avoid editing the same files at the same time without coordinating.
- Keep changes related to the task in the same branch.
- Do not commit API keys, passwords, signing credentials, personal medical information, or other secrets.
- Test your changes before requesting review.
- Communicate changes that affect shared models, navigation, or app architecture.
