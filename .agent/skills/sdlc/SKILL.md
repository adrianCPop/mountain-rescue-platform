---
name: sdlc
description: Orchestrates the Software Development Life Cycle (SDLC) process from product definition to deployment and QA. Composes multiple sub-skills to provide a complete end-to-end development workflow.
---

# SDLC (Software Development Life Cycle)

## When to use this skill
- Starting a new feature or project.
- Organizing a complex task into structured phases.
- Ensuring that all steps from planning to deployment are followed.

## Composed Skills
This meta-skill orchestrates several other skills. When moving into specific phases, you MUST refer to these individual skills for detailed instructions:
- **Testing**: `adding-automated-testing`
- **Security Review**: `performing-security-review`
- **Deployment**: `deploying-to-vps`
- **Design/UI**: `stitch-ui-design` (if relevant)
- **Documentation**: `documenting-workspaces`

## Workflow

### Phase 1: Product Definition
**Goal**: Clearly define what is being built.
1.  **Analyze**: Interview the user or analyze the request to determine core requirements.
2.  **Define**: Use the `documenting-workspaces` skill to understand the current state and then draft a technical specification.
3.  **Validate**: Confirm the specification with the user before proceeding.

### Phase 2: Implementation Planning
**Goal**: Create a step-by-step roadmap.
1.  **Breakdown**: Deconstruct the specification into small, actionable tasks.
2.  **Plan**: Create an `IMPLEMENTATION_PLAN.md` artifact detailing the steps, modified files, and dependencies.
3.  **Review**: Ensure the plan covers all edge cases identified in Phase 1.

### Phase 3: Implementation
**Goal**: Write the code.
1.  **Execute**: Follow the implementation plan step-by-step.
2.  **Design**: Use `stitch-ui-design` for UI components if needed.
3.  **Commit**: Commit code frequently using clear, descriptive commit messages.

### Phase 4: Code Review & Security
**Goal**: Ensure code quality and safety.
1.  **Audit**: Use the `performing-security-review` skill to check for vulnerabilities.
2.  **Quality**: Perform a self-review of the changes for readability, performance, and adherence to style guides.
3.  **Fix**: Address any issues found during the review.

### Phase 5: Testing
**Goal**: Verify functionality.
1.  **Setup**: Use the `adding-automated-testing` skill to set up or update the test suite.
2.  **Verify**: Run the tests and ensure 100% pass rate for new features.
3.  **Bugs**: Fix any regressions or bugs caught by the tests.

### Phase 6: Git Strategy
**Goal**: Manage code versioning and merging.
1.  **Sync**: Ensure the current branch is up to date with the upstream/main branch.
2.  **Conflict Resolution**: Resolve any merge conflicts.
3.  **PR/Merge**: Prepare the code for merging according to the project's git workflow.

### Phase 7: Deployment
**Goal**: Put the code into a live environment.
1.  **Deploy**: Use the `deploying-to-vps` skill for automated deployment to staging or production.
2.  **Monitor**: Verify the build succeeds and monitor logs for startup errors.

### Phase 8: QA & Final Sign-off
**Goal**: Final verification in the live environment.
1.  **E2E Test**: Perform end-to-end testing in the environment where the code was deployed.
2.  **Sanity Check**: Verify that all requirements from Phase 1 are met and the user experience is as expected.
3.  **Close Out**: Archive the implementation plan and specification once the task is complete.

## Resources
- [SDLC Checklist](resources/checklist.md)
