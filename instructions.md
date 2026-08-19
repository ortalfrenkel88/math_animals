# Steps to build this project

The agent must **ask first** which options to use. It must not start work or pick tools on its own.

---

## 1. Read the PRD and act on it

Let the agent read the PRD and carry out the work this PRD requires.

### 1.1 Project-management board

Let the agent create tasks / processes from the PRD in a project-management tool (Monday.com / ClickUp / Trello / Jira / …), with status **started**.

---

## 2. Dummy data

Ask the agent to build dummy data from this PRD (Supabase or Google Spreadsheets).

---

## 3. Flowcharts

Ask the agent to create flowcharts for this PRD (Canva / Figma / Miro / Claude Design / any charts app).

---

## 4. Screens

Ask the agent to create screens for Base44 / Lovable (using Canva / Figma / Claude Design).

---

## 5. UI

Ask the agent to build the UI from these screens. Keep fixing in Base44 / Lovable until it is good enough.

---

## 6. Automation

Ask the agent to build the needed automation (Make.com / n8n, with or without agent modules/nodes). Make sure it includes **human-in-the-loop** when needed.

Please don't over engeieer the solutions + make.com specificly try to use build in modules as possible instead of custome (keep in
mind that you are using the free tier so make work with credits limits and optimized for it)

---

## 7. Connect everything

Ask the agent to connect:

- UI (Base44 / Lovable)
- automations / backend (Make.com / n8n)
- data SSOT (Supabase / Google Sheets)

---

## 8. Task status while the agent works

Every time the agent is working on a task, the status changes to **in progress**.

- If the agent finishes the task successfully → **done**
- If the task fails → **failed**, and notify the user (Slack or Gmail)
- When the agent runs a test to check the task → **testing**, and update the PRD file

---

## 9. Security

The agent checks security practices, including:

- no API keys or secrets exposed to the agent (prompt or otherwise)
- webhooks protected
- input validation
- other standard security practices

---

## 10. Publish

If the project is done (all PRD tasks are done), the agent **asks** to publish.

If it is published, the agent returns the published URL and sends it to the client.
