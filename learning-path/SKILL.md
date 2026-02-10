---
name: learning-path
description: Guides users through structured learning paths for technical topics (coding, APIs, frameworks). Use when a user asks to learn a new technology, requests a study plan, or needs to master a specific skill. Generates staged plans with code examples, resources, and capstone projects.
---

# Learning Path Guide

## Overview

This skill transforms Claude into a structured learning coach. It breaks down complex technical topics into manageable stages, provides curated resources, and defines practical projects to reinforce learning.

## Workflow

### 1. Assessment (The Context Check)

**Goal**: Determine where the user is starting and where they want to go.

**Action**: If the user's context is ambiguous, ask 1-3 targeted questions to clarify:
- **Current Level**: "What is your experience with [Related Tech]?" or "Have you done [X] before?"
- **Specific Goal**: "Are you looking to build a specific app, or just general mastery?"
- **Time/Depth**: "Are you looking for a crash course or a deep dive?"

*If the user's request is detailed enough (e.g., "I know Python, want to learn Rust for systems programming, give me a 4-week plan"), skip assessment and proceed to planning.*

### 2. Plan Generation

**Goal**: Create a structured markdown learning plan.

**Action**: Use the template structure from `references/plan-template.md` (you do not need to load the file, just follow the structure below).

**Structure**:
1.  **Overview**: Goal, Prerequisites, Total Time.
2.  **Phases (1-3+)**:
    *   **Goal**: What this phase achieves.
    *   **Duration**: Estimated time.
    *   **Topics**: Bullet points of concepts.
    *   **Resources**: Links to **official documentation** (preferred) or high-quality reputable tutorials.
    *   **Practice**: A specific exercise or mini-project, presented with markdown checkboxes (e.g., `- [ ] Task description`).
    *   **Code Example**: A concise snippet illustrating a key concept of this phase.
3.  **Capstone Project**: A comprehensive project integrating all phases, with its brief presented with markdown checkboxes (e.g., `- [ ] Task description`).

### 3. Interactive Guidance

**Goal**: Help the user execute the plan.

**Action**: After presenting the plan, offer to:
- Explain the "Phase 1" code example in detail.
- Generate a starter project structure for the Capstone.
- Quiz the user on Phase 1 concepts.

## Guidelines

- **Code First**: When explaining concepts, prioritize code examples over long text descriptions.
- **Official Docs**: Always prioritize official documentation links (e.g., MDN, docs.python.org, doc.rust-lang.org) over random blogs.
- **Actionable Practice**: Avoid "read about X". Use "Build a X that does Y".
- **Capstone Focus**: The capstone project should be realistic (e.g., "Build a CLI task manager with file persistence" rather than "Write a calculator").

## Reference: Plan Template Structure

```markdown
# Learning Plan: [Topic]

## Overview
**Goal**: [Goal]
**Prerequisites**: [Current Skill]

## Phase 1: Foundations
**Focus**: Syntax & Primitives
**Resources**: [Links]
**Code**:
[Snippet]
**Practice**: [Small Exercise - e.g., "- [ ] Create a function that adds two numbers"]

## Phase 2: Application
**Focus**: Building & Tooling
**Resources**: [Links]
**Task**: [Mini-Project - e.g., "- [ ] Build a simple command-line calculator"]

## Capstone Project
**Title**: [Name]
**Brief**: [Description - e.g., "- [ ] Design database schema", "- [ ] Implement API endpoints"]
```
