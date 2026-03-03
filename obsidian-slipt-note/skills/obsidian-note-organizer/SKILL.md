---
name: obsidian-note-organizer
description: Analyzes Obsidian notes to distinguish between pure technical concepts and practical application/problem-solving content. Suggests and performs organizational actions like splitting notes, adding links, and moving assets to improve knowledge base structure.
---

# Obsidian Note Organizer

## Overview

This skill optimizes the organization of an Obsidian knowledge base. It helps clarify and connect notes by identifying and separating "pure technical concepts" (the "what") from "practical application/problem-solving" content (the "how").

## Workflow

The primary workflow is to analyze a given Markdown note and recommend organizational improvements.

### 1. Analyze Note Content

Read the target note and determine its content type based on the following criteria:

*   **Pure Technical**: The note primarily contains technical concepts, principles, syntax, APIs, or theoretical best practices.
*   **Practical Application/Problem-Solving**: The note primarily documents a specific problem, troubleshooting process, solution, implementation details, or decision-making rationale.
*   **Mixed**: The note contains a significant and intertwined mix of both Pure Technical and Practical Application content.

### 2. Generate Modification Suggestions

Based on the content type, generate specific, actionable recommendations.

#### For "Mixed" Notes:

1.  **Recommend Splitting**: Propose splitting the original note into two new, focused notes: one for the technical concepts and one for the practical application.
2.  **Provide New Names**: Suggest clear, semantic, Chinese-language names for the new notes (e.g., `Go HashMap 原理与实现.md` and `Go HashMap 常见陷阱与优化实践.md`).
3.  **Outline Content Allocation**: Briefly describe which sections or ideas from the original note should be moved to each of the new notes.
4.  **Add Bidirectional Links**: Instruct to add reciprocal `[[wiki-links]]` to the top or bottom of each new note to connect them.

#### For "Pure Technical" Notes:

*   If the note contains substantial, distinct examples or problem discussions, **recommend extracting** that content into a separate "Practical Application" note.
*   Provide a new name for the extracted note.
*   Recommend adding a `[[link]]` from the original note to the new one.

#### For "Practical Application" Notes:

*   Identify the core technical concepts involved in the problem or solution.
*   **Recommend adding links** to existing "Pure Technical" notes for those concepts using `[[wiki-links]]` to provide foundational context.

### 3. Handle Assets (Images/Attachments)

*   If the original note contains references to images or other assets, instruct to **move the assets** to the `_assets/` sub-directory relative to the note's new path.
*   Update the Markdown links in the note to reflect the new asset path (e.g., `![[image.png]]` might become `![[_assets/image.png]]`).

### 4. Suggest Archival Location

*   Based on the note's final content, recommend a specific directory path for archival (e.g., `计算机/Golang/基础/` for a technical concept or `计算机/Golang/实战/` for a practical application).

### 5. Add "Related Notes" Section

*   For any note that is modified or linked, recommend adding a "Related Notes" or "References" section at the end to list all relevant connections, strengthening the knowledge graph.

## Output Format

For each note analyzed, provide recommendations in the following structure. When creating or modifying files, follow this structure.

```markdown
### Note: [Original File Path]

**Content Type:** [Pure Technical / Practical Application / Mixed]

**Recommendations:**

1.  **Split**:
    *   Create `[New Technical Note Name].md` with content about [...].
    *   Create `[New Practical Note Name].md` with content about [...].
    *   Add `[[link]]` to each note pointing to the other.
2.  **Extract**:
    *   Extract the [...] section into a new note: `[New Practical Note Name].md`.
    *   Add a link in the original note: `[[[New Practical Note Name]]`.
3.  **Link**:
    *   In the "References" section, add a link to the core concept: `[[Core Technology Note Name]]`.
4.  **Archive**:
    *   Move `[Note Name].md` to `[Recommended/Path/]`.
5.  **Assets**:
    *   Move `image.png` to `[Recommended/Path/_assets/]`.
    *   Update link in note to `![[_assets/image.png]]`.
```

## General Requirements

*   **Language**: All new note names and suggestions should be in Chinese.
*   **Formatting**: Preserve the original Markdown formatting and code block style. Run `prettier` on any newly created files to ensure consistent formatting.
*   **Simplicity**: Use lists and bold text to make recommendations clear and concise.
