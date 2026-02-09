# Stitch Best Practices

To get the most out of the Stitch MCP server, follow these best practices:

## 1. Context is King
Don't just describe the screen; describe the *brand*. Stitch is better at matching a mood if you provide adjectives like "playful," "industrial," "corporate," or "futuristic."

## 2. Iterate on Suggestions
Stitch provides suggestions at the end of each generation. These aren't just random ideas; they are often tailored to the design it just created. Use them to explore variations (e.g., "Try a dark mode version") or to build out adjacent screens (e.g., "Design the settings page to match this").

## 3. Project Organization
Use descriptive project titles. If you are working on a project called "Synthetiq," create a Stitch project named "Synthetiq - Designs." This ensures that screens are grouped correctly and can be easily found again.

## 4. Visual References
When implementing the design in code, keep the screenshot open. Focus on:
- **Spacing (Padding/Margins)**: Try to match the "breathability" of the design.
- **Typography Icons**: Note the font weights and icon styles used (Stitch often uses clean, modern icon sets).
- **Shadows & Borders**: Subtle box-shadows and border-radii are key to the premium feel of Stitch designs.

## 5. Handling Generation Time
Generating a screen can take 1-3 minutes. Inform the user that the "designers are working on it" and avoid spamming the generation tool. If a tool call times out, try using `mcp_stitch_list_screens` to see if it was actually created.
