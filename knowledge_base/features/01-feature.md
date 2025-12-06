# Agent Model

**Status**: ready

### Goal
Store an agent with name and email.

### Functional Requirements
- Model: Agent with name:string, email:string
- Validation: name and email required, email format validation
- Test: fails when name or email is blank, invalid email format

### Files
- app/models/agent.rb
- db/migrate/*_create_agents.rb
- test/models/agent_test.rb
