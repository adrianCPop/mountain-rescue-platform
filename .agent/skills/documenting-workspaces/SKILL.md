---
name: documenting-workspaces
description: Analyzes a workspace to generate comprehensive documentation including technology stack, functionality, and architecture. Use when the user asks to document the codebase, explain the project structure, or generate a README/technical spec.
---

# Documenting Workspaces

## When to use this skill
- User asks to "document this workspace" or "explain this codebase".
- User needs a `README.md`, `CONTRIBUTING.md`, or detailed architecture doc created from scratch.
- User asks "what does this project do?" and expects a detailed report.

## Workflow
[ ] **Phase 1: Exploration**
    - [ ] List top-level files to understand project structure.
    - [ ] Identify package manager files (package.json, requirements.txt, cargo.toml, etc.) to determine tech stack.
    - [ ] Locate entry points (index.js, main.py, App.tsx, etc.).
    - [ ] Read existing docs (README.md) if they exist, to avoid redundancy or to see what needs updating.

[ ] **Phase 2: Analysis**
    - [ ] Read key configuration files (tsconfig.json, Dockerfile, etc.).
    - [ ] View outlines of major source files to understand modules/classes.
    - [ ] (Optional) Search for "TODO" or "FIXME" to list technical debt if requested.

[ ] **Phase 3: Generation**
    - [ ] Create/Update `DOCUMENTATION.md` (or requested filename).
    - [ ] Include: Project Overview, Tech Stack, Setup/Installation, Architecture/Folder Structure, Key Features.

## Instructions

### 1. Exploration Pattern
Start by listing the root directory. Look for signature files:
- Node.js: `package.json`
- Python: `requirements.txt`, `pyproject.toml`
- Rust: `Cargo.toml`
- Go: `go.mod`

Use `view_file` on these to get dependencies and version info.

### 2. Understanding Architecture
Don't just list files. Try to classify the pattern:
- MVC (Model-View-Controller)?
- Microservices?
- Monolith?
- Serverless?

Read `routes` or `controllers` folders if present.

### 3. Writing the Documentation
Use the template in `resources/doc-template.md` as a baseline.
Ensure you use:
- Clear H1/H2 headers.
- Code blocks for installation commands.
- Mermaid diagrams for architecture if complex relationships exist.

### 4. Mermaid Diagrams
If the project has complex flows, use `mermaid` blocks to visualize:
- Database relationships (ERD).
- User flows (Sequence/Flowchart).

Example:
```mermaid
graph TD
    A[Client] -->|HTTP| B[API Gateway]
    B --> C[Service A]
    B --> D[Service B]
```

## Resources
- [Documentation Template](resources/doc-template.md)
