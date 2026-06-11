---
name: jira-conventions
description: How to use the Jira/Confluence MCP tools correctly for this project - projects, issue types, field conventions, and query patterns
---
# Jira conventions for this project

<!-- TEMPLATE for the "MCP + skill" pairing pattern: the MCP server (installed
     via /plugin install atlassian@claude-plugins-official) provides the
     CONNECTION; this skill provides the KNOWLEDGE of how to use it well.
     Copy this pattern for any service: database schema + query patterns,
     Sentry project conventions, GitHub label taxonomy, etc. -->

- Project key: <KEY>. Bugs use issue type "Bug", work items use "Task".
- Always set components from this fixed list: <component-a>, <component-b>.
- Search with JQL bounded by project and updated date, never unbounded:
  `project = <KEY> AND updated >= -30d AND ...`
- When creating an issue from a debugging session, the description follows:
  symptom → evidence (log lines, paths) → suspected cause → asks.
- Never transition issues or edit other people's tickets without asking me first.
