---
name: managing-n8n-flows
description: Manages, creates, and debugs n8n automated flows. Use when the user asks to build automation workflows, integrate services via n8n, or troubleshoot nodes, credentials, and webhook triggers in n8n.
---

# Managing N8N Flows

## When to use this skill
- Designing new automated workflows in n8n.
- Debugging failed executions or specific node errors.
- Exporting/Importing workflow JSON files.
- Configuring complex JavaScript or Function nodes.
- Managing n8n credentials and API integrations.

## Workflow
- [ ] **Define Requirements**: Identify triggers (Webhook, Schedule, Event) and desired outcomes.
- [ ] **Map Service Nodes**: Identify which integrations (Google Sheets, Slack, OpenAI, etc.) are needed.
- [ ] **Data Mapping**: Plan how data flows between nodes using `{{ $json... }}` expressions.
- [ ] **Error Handling**: Implement "On Error" paths or Error Trigger workflows.
- [ ] **Validation**: Run the workflow in the n8n UI and verify execution logs.
- [ ] **Export/Backup**: Generate the JSON representation of the flow for version control.

## Instructions

### 1. Expression Syntax
- Use `{{ $json.field }}` to access data from the previous node.
- Use `{{ $node["Node Name"].json.field }}` to access data from a specific upstream node.
- For date manipulation, prefer the Luxon library which is built into n8n: `{{ $today.plus({ days: 7 }) }}`.

### 2. Node Best Practices
- **Wait Node**: Use for rate-limiting or waiting for external callbacks.
- **Merge Node**: Use "Combine" mode to join data from two branches based on a key.
- **Code Node**: Use for complex logic that cannot be achieved with standard nodes. Keep it modular.
- **Credentials**: Never hardcode API keys. Always use the "Credentials" system in n8n.

### 3. Debugging Pattern
1.  Check the **Execution List** for the specific failed run.
2.  Inspect the **Input/Output JSON** of the node that failed.
3.  Validate the **Expression** in the failing field using the n8n expression editor logic.
4.  Verify that **Credentials** are active and authorized.

## MCP Integration (Testing & Validation)
If MCP servers are available in the environment, use them to:
- **Pre-flight Checks**: Use an MCP `database` or `shell` server to verify data existence before mapping it in n8n.
- **Mock Responses**: Use an MCP `http-proxy` or `mock-server` to simulate external API responses during workflow design.
- **Log Verification**: Query system or application logs via MCP to confirm that n8n triggers (like webhooks) are successfully reaching the target.

## Resources
- [Example Webhook Flow](examples/webhook-to-google-sheets.json)
- [N8N Workflow Template Guide](resources/workflow-standards.md)
- [Advanced MCP Testing Patterns](resources/mcp-testing.md)
