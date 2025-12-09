# <span style="color:#4F46E5;">🔗 API Contract – &lt;Feature Name&gt;</span>

> Short description of what this endpoint does and which screen(s)/widgets use it.  
> Example: “Provides all data for the Challenges (Home) screen.”

---

## <span style="color:#16A34A;">1. Overview</span>

**Feature:**  
**Endpoint name:**  
**Owner:** `FE: ... / BE: ...`

**Used by widgets:**

- `PointsStreakHeader`
- `DailyChallengeCard`
- `WeeklyChallengeCard`
- `ExtraChallengeCategory` / `ExtraChallengeItem`

---

## <span style="color:#0EA5E9;">2. Endpoint</span>

**Method:** `GET | POST | PUT | PATCH | DELETE`  
**Path:** `/api/...`  
**Auth:** `Public` / `Requires Bearer token`

**Query params (if any):**

| Param    | Type   | Required | Description            |
| -------- | ------ | -------- | ---------------------- |
| `userId` | string | yes      | ID of the current user |
| `...`    | ...    | ...      | ...                    |

---

## <span style="color:#F97316;">3. Request Body</span> (if applicable)

```jsonc
{
  // Example request body
  "exampleField": "value"
}
```

**Fields**

| Field          | Type   | Required | Description                |
| -------------- | ------ | -------- | -------------------------- |
| `exampleField` | string | yes      | What this field represents |
| `...`          | ...    | ...      | ...                        |

---

## <span style="color:#22C55E;">4. Response – 200 OK</span>

```jsonc
{
  // Full example JSON response
}
```

**Top-level fields**

| Field                      | Type     | Required | Description                        |
| -------------------------- | -------- | -------- | ---------------------------------- |
| `points`                   | int      | yes      | Total points of the user           |
| `streak`                   | int      | yes      | Current streak in days             |
| `dailyChallenge`           | object   | yes      | Daily challenge for today          |
| `weeklyChallenges`         | object   | yes      | Weekly challenges container        |
| `extraChallengeCategories` | object[] | yes      | List of extra challenge categories |
| `...`                      | ...      | ...      | ...                                |

### 4.1 `dailyChallenge`

```jsonc
{
  "id": "daily-2025-11-16",
  "title": "Say hi to someone new",
  "description": "Say hi to someone you don't know.",
  "deadline": "2025-11-16T23:59:59Z",
  "isCompleted": false
}
```

### 4.2 `weeklyChallenges`

```jsonc
{
  "currentIndex": 0,
  "items": [
    { "id": "weekly-1", "title": "Ask about work", "isCompleted": true },
    { "id": "weekly-2", "title": "Ask about hobbies", "isCompleted": false }
  ]
}
```

> Add more nested sections (`extraChallengeCategories`, etc.) the same way.

---

## <span style="color:#EF4444;">5. Error Responses</span>

### 5.1 4xx – Client Errors

**400 Bad Request** – <span style="color:#F97316;">Validation failed</span>

```json
{
  "error": "BAD_REQUEST",
  "message": "Invalid input."
}
```

**401 Unauthorized** – <span style="color:#EF4444;">Token missing or invalid</span>

```json
{
  "error": "UNAUTHORIZED",
  "message": "Authentication required."
}
```

_(Add 403, 404, etc., if needed.)_

### 5.2 5xx – Server Errors

**500 Internal Server Error**

```json
{
  "error": "SERVER_ERROR",
  "message": "Something went wrong on our side."
}
```

---

## <span style="color:#6366F1;">6. Frontend Notes</span>

- Which widgets use this endpoint?
- Any assumptions about:
  - sorting (e.g. by points, by streak)
  - pagination
  - default values if fields are missing

**Example mapping**

- `response.points` → `PointsStreakHeader(points: ...)`
- `response.streak` → `PointsStreakHeader(streak: ...)`
- `response.dailyChallenge` → `DailyChallengeCard(...)`

---

## <span style="color:#0891B2;">7. Backend Notes</span>

- Which tables/collections are involved?
- Important business rules (e.g. “only 1 daily challenge per day”).
- Performance considerations: indexes, limits, caching.

---

## <span style="color:#10B981;">8. Change Log</span>

- `2025-11-16` – Initial version by &lt;name&gt;
- `YYYY-MM-DD` – …
