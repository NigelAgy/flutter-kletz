# API Contract Workflow

## Why a Shared API Contract?

To let frontend and backend work independently without miscommunication.  
The API contract defines **what data is sent and received**, and is the **single source of truth**.

---

## Where the Contract Lives

```
repo/
  frontend/
  backend/
  docs/
    api/
      <endpoint>.md
```

- Shared between FE & BE
- Versioned in Git
- Reviewed via pull requests
- Belongs to the product, not to one team

---

## Workflow

### 1. Frontend defines data needs

Based on UI design, FE lists required fields and JSON structure.

### 2. Frontend creates/updates the API contract

In `docs/api/<feature>.md` including:

- endpoint
- request
- response JSON
- required fields
- example body
- errors

### 3. Backend reviews

BE checks feasibility, naming, types, and formats (e.g., ISO dates).

### 4. Frontend builds with mock data

FE implements UI + models based on the contract.  
Backend is **not needed** yet.

### 5. Backend implements the API

Backend returns data exactly as defined in the contract.

### 6. Any changes = PR to update contract

Contract updates must be reviewed by both FE & BE before code changes.

---

## Summary

| Step            | Owner   | Description                   |
| --------------- | ------- | ----------------------------- |
| Define data     | FE/BE   | UI determines required fields |
| Write contract  | FE/BE   | Add/update docs/api           |
| Review          | FE + BE | Align on structure            |
| Build UI        | FE      | Using mock data               |
| Build API       | BE      | Follows contract              |
| Change contract | FE + BE | Only via pull request         |

Short, clear, shared, versioned — and no surprises.
