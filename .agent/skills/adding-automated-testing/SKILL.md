---
name: adding-automated-testing
description: Adds automated testing capability to a project (Node/Jest or Python/Pytest). Use when the user wants to add tests, setup testing, or configure a test runner.
---

# Adding Automated Testing

## When to use this skill
- User wants to "add tests" or "setup testing"
- User asks to configure Jest or Pytest
- User wants to ensure code quality with automation

## Workflow
1.  **Identify Project Type**: Check if it's a Node.js (`package.json`) or Python (`requirements.txt` or `pyproject.toml`) project.
2.  **Install Dependencies**: Install the appropriate test runner.
3.  **Configure**: Create configuration files using templates.
4.  **Verify**: Create a dummy test and run it.

## Instructions

### Node.js (Jest)

1.  **Install**:
    ```bash
    npm install --save-dev jest ts-jest @types/jest
    ```
2.  **Configure**:
    - Copy `resources/node/jest.config.js` to the project root.
    - If TypeScript, ensure `tsconfig.json` has `"types": ["jest"]`.
    - Add script to `package.json`: `"test": "jest"`.

3.  **Verify**:
    - Create `tests/example.test.ts`:
      ```typescript
      test('math works', () => {
        expect(1 + 1).toBe(2);
      });
      ```
    - Run `npm test`.

### Python (Pytest)

1.  **Install**:
    ```bash
    pip install pytest
    ```
    (Or add to `requirements.txt` and install).

2.  **Configure**:
    - Copy `resources/python/pytest.ini` to the project root.

3.  **Verify**:
    - Create `tests/test_example.py`:
      ```python
      def test_math():
          assert 1 + 1 == 2
      ```
    - Run `pytest`.

## Resources
- [Node Jest Config](resources/node/jest.config.js)
- [Python Pytest Config](resources/python/pytest.ini)
