# SQL Work Split – 4 Members

All SQL is written for **Microsoft SQL Server**.

The complete working script is still available at:

```
database/schema_sqlserver.sql
```

Below is how the 4 SQL members should divide ownership.

---

## Recommended Execution Order

1. **Member 1** runs table + index scripts  
2. **Member 2** runs sample data scripts  
3. **Member 3** runs functions + triggers  
4. **Member 4** runs views + stored procedures  

Or simply run the single file `database/schema_sqlserver.sql` once everything is ready (easiest for final testing).

---

## Member 1 – Tables & Constraints
**Folder:** `sql/01_tables/`

| File | Content |
|------|---------|
| `01_create_tables.sql` | All 13 CREATE TABLE statements |
| `02_indexes.sql` | Performance indexes |

**Also deliver:**
- ER / EER Diagram → `docs/ER_Diagram.png`
- Data Dictionary → `docs/Data_Dictionary.md`

---

## Member 2 – Sample Data
**Folder:** `sql/02_sample_data/`

You can either:
- Copy the INSERT sections from `database/schema_sqlserver.sql` into separate files, **or**
- Keep one clean file: `02_sample_data/all_sample_data.sql`

Minimum required inserts:
- AISkill (≥ 10)
- AIService (≥ 10)
- Client (≥ 10)
- Freelancer (≥ 10)
- FreelancerSkill, FreelancerService
- Project (≥ 10)
- ProjectSkill
- Proposal (≥ 10)
- Assignment, Payment, Review

---

## Member 3 – Triggers & Functions
**Folder:** `sql/03_triggers_functions/`

| File | Content |
|------|---------|
| `01_functions.sql` | `fn_freelancer_avg_rating`, `fn_remaining_payment` |
| `02_triggers.sql` | `trg_after_assignment_insert`, `trg_after_payment_insert` |

Copy the corresponding sections from `database/schema_sqlserver.sql`.

---

## Member 4 – Views & Stored Procedures
**Folder:** `sql/04_views_procedures/`

| File | Content |
|------|---------|
| `01_views.sql` | All 4 views |
| `02_stored_procedures.sql` | All 4 stored procedures |

Copy the corresponding sections from `database/schema_sqlserver.sql`.

---

## How to extract your part from the full script

1. Open `database/schema_sqlserver.sql` in SSMS or any text editor.
2. Find the section header that matches your responsibility.
3. Copy only that section into your own file under the correct folder.
4. Add a comment at the top: `-- Member X: <your name>`
5. Commit only your files.

This keeps Git history clean and shows clear individual contribution.
