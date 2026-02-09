---
name: stitch-ui-design
description: Uses the Stitch MCP server to design and prototype UI/UX screens from text descriptions. Use when the user wants to create mockups, brainstorm designs, or generate visual interfaces for their application.
---

# UI/UX Design with Stitch

## When to use this skill
- Use when the user asks for a UI design, mockup, or layout for a new feature or page.
- Use when starting a new frontend project to establish a visual direction.
- Use when the user wants to "brainstorm" how a specific screen (e.g., dashboard, login, profile) should look.
- Use when you need a high-fidelity visual reference or baseline HTML/CSS for a component.

## Workflow
[ ] **Phase 1: Project Alignment**
    - [ ] Check if a relevant project exists using `mcp_stitch_list_projects`.
    - [ ] If no suitable project exists, create one with `mcp_stitch_create_project`.
    - [ ] Document the `projectId` for current and future sessions.

[ ] **Phase 2: Intentional Generation**
    - [ ] Formulate a detailed prompt (see **Prompt Engineering** below).
    - [ ] Call `mcp_stitch_generate_screen_from_text` with the `projectId`, `prompt`, and appropriate `deviceType` (MOBILE or DESKTOP).
    - [ ] Note the `sessionId` and `screenId` from the response.

[ ] **Phase 3: Visual Verification & Implementation**
    - [ ] Present the generated screen's description and `title` to the user.
    - [ ] If the user wants to see it, provide the `downloadUrl` for the screenshot.
    - [ ] **Optional**: If requested, download the generated HTML using the `htmlCode.downloadUrl` to use as a starting point for development.

[ ] **Phase 4: Iteration**
    - [ ] Review the `suggestions` provided by Stitch.
    - [ ] Ask the user if they want to apply any of the suggestions or make custom adjustments.

## Instructions

### 1. Prompt Engineering for Stitch
The quality of the output depends highly on the prompt. Include:
- **Visual Style**: Minimalist, Brutalist, Skeuomorphic, Glassmorphism, Material, etc.
- **Color Palette**: Specific colors (e.g., "Deep Navy and Gold") or "Dark Mode".
- **Interactions**: Mention what button should do or where it should lead.
- **Content**: Be specific about fields, headers, and sections.

**Example Prompt**:
> "A professional dashboard for a SaaS analytics platform. Use a clean white background with subtle grey borders and vibrant purple accents. Include a sidebar with links (Overview, Reports, Settings), a top search bar, and a main area with three KPI cards (Revenue, Users, Churn) followed by a line chart showing trends."

### 2. Device Types
Always consider the platform:
- `DESKTOP`: Best for web apps, admin panels, and landing pages meant for browsers.
- `MOBILE`: Best for native-feeling mobile apps or mobile-first web designs.

### 3. Handling the Output
Stitch returns a JSON object. Key fields to use:
- `outputComponents[0].design.screens[0].screenshot.downloadUrl`: Use this to show the user the visual.
- `outputComponents[0].design.screens[0].htmlCode.downloadUrl`: Use this if the user wants code.
- `suggestions`: These are AI-generated follow-up ideas. Present them to the user.

### 4. Integration with Development
Once a design is approved:
1.  Download the HTML if provided.
2.  Analyze it for layout patterns.
3.  Re-implement using the project's chosen framework (e.g., React, Vue) while keeping the visual style consistent with the screenshot.

## Resources
- [Stitch Prompt Template](resources/prompt-template.md)
- [Stitch Best Practices](resources/stitch-best-practices.md)
