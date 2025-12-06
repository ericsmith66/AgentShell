# Agent Model

**Status**: ready

### Goal
Store information about an agent with a name and a description.

### Functional Requirements
- Model: Agent with name:string and description:text
- Validation: name required, unique, and minimum 2 characters long; description optional
- Test: fails when name is blank or duplicate, passes when name and description are valid

### Files
- ./prd_agent.rb
