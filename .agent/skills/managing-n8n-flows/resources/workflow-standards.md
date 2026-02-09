# N8N Workflow Standards

## Naming Conventions
- **Nodes**: Use descriptive names like `Send Slack Notification` instead of just `Slack`.
- **Workflows**: Use the format `[Project] - [Function]` (e.g., `Marketing - Lead Auto-responder`).

## Structure Best Practices
- **Layout**: Keep workflows clean by using the "Auto-layout" feature and avoiding crossing connection lines where possible.
- **Notes Node**: Use the "Sticky Note" node to document complex logic or external dependencies directly in the flow.
- **Environment Variables**: Use `{{$env["VARIABLE_NAME"]}}` for parameters that change between development and production environments.

## Maintenance
- **Execution Retention**: Set execution history to "Success Only" or "None" for high-frequency workflows to save database space.
- **Timeouts**: Always set a timeout on HTTP Request nodes to prevent hanging executions.
