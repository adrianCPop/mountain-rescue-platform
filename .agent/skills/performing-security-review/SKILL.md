---
name: performing-security-review
description: Conducts a security audit of the codebase, identifying vulnerabilities and creating a fix plan. Use when the user asks for a security review, audit, or to check for vulnerabilities.
---

# Performing Security Review

## When to use this skill
- The user asks to "audit the code" or "check for security issues".
- The user wants a "security review" or "vulnerability scan".
- The user asks "is my code secure?".
- The user wants to "harden" their application.

## Workflow
1. [ ] **Reconnaissance**: Identify languages, frameworks, and critical files (auth, payments, config).
2. [ ] **Pattern Search**: Use `grep_search` to find secrets, dangerous functions, and injection vectors.
3. [ ] **Logic Review**: Read critical files (auth middleware, permission checks) to identify logic flaws.
4. [ ] **Report**: Generate a remediation plan using the template.

## Instructions
### 1. Reconnaissance
- Start by listing files to understand the project structure (`list_dir`).
- Identify the backend framework (e.g., Express, Django, Flask) and database.
- Locate `package.json`, `requirements.txt`, or other dependency files.

### 2. Pattern Search
Use `grep_search` to look for high-risk patterns. Do NOT rely on file names alone.
- **Secrets**: `API_KEY`, `SECRET`, `PASSWORD`, `TOKEN`, `private_key`.
- **Dangerous Functions (JS)**: `eval(`, `exec(`, `dangerouslySetInnerHTML`, `innerHTML`.
- **Dangerous Functions (Python)**: `eval(`, `exec(`, `subprocess.call(`, `pickle.load(`.
- **SQL Injection**: String concatenation in SQL queries (e.g., `execute("SELECT * FROM users WHERE name = '" + name + "'")`).
- **XSS**: Unsanitized user input reflected in the DOM.

### 3. Reporting
- **Artifact**: Create a new artifact named `security-remediation-plan.md` in the current working directory (or specific brain path if in Agentic mode).
- **Template**: Use the template located at `resources/remediation-plan-template.md`.
- **Content**:
    - Group findings by severity (Critical, High, Medium, Low).
    - Be specific: cite the exact file and line number.
    - Provide concrete remediation steps (e.g., "Use parameterized queries", "Move secret to env var").
    - If no issues are found, explicitly state what was checked.

## Resources
- [Remediation Plan Template](resources/remediation-plan-template.md)
