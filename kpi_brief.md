# KPI Brief — Levant Tech Solutions

---

## KPI 1: Employee Project Utilization Rate

**Definition:**
The percentage of employees assigned to at least one active project.
Calculated as: `(Total employees − Unassigned employees) ÷ Total employees × 100`.
Derived from Q7 (unassigned employees via LEFT JOIN + NULL check on `project_assignments`) against the full `employees` headcount.

**Current value:** 83.3% (50 of 60 employees assigned to ≥ 1 project)

**Interpretation:** While most of the workforce is engaged in project work, the remaining 16.7% — the entire Customer Support department — carries zero project assignments, representing an untapped capacity pool that could be directed toward cross-functional initiatives or internal improvement projects.

---

## KPI 2: Average Project Team Size

**Definition:**
The mean number of employees assigned per project, calculated only over projects that have at least one assignment.
Formula: `Total assignment records ÷ Number of staffed projects`.
Sourced from Q4 (LEFT JOIN of `projects` to `project_assignments`, grouped by project).

**Current value:** 6.15 employees per project (80 assignments across 13 staffed projects)

**Interpretation:** Projects average just over 6 team members, but 2 of 15 projects — Blockchain Pilot and Quantum Computing Research — have zero staffing despite combined budgets of $800,000, indicating a critical resource allocation gap that needs immediate attention before those projects can begin.

---

## KPI 3: Company-Wide Average Salary

**Definition:**
The mean employee salary across all departments.
Formula: `Total salary expenditure ÷ Total headcount`.
Derived from Q5 (CTE computing company-wide average from the `employees` table) and Q2 (department-level totals).

**Current value:** $63,200 per employee (total payroll: $3,792,000 across 60 employees)

**Interpretation:** Only 4 of 8 departments — Engineering, Research, Finance, and Marketing — pay above the company average, while the 4 below-average departments (Sales, HR, Operations, Customer Support) may face retention risk if compensation gaps go unaddressed.

---

## KPI 4: Engineering Salary Concentration Ratio

**Definition:**
The share of total company payroll consumed by the Engineering department.
Formula: `Engineering total salary ÷ Company total salary × 100`.
Derived from Q2 (department salary totals from `employees` JOIN `departments`) filtered to Engineering.

**Current value:** 24.7% ($938,000 of $3,792,000 total payroll, across 12 employees — 20% of headcount)

**Interpretation:** Engineering consumes nearly a quarter of the entire payroll with only a fifth of the headcount, which is typical of tech-first companies, but the disproportionate concentration warrants monitoring as the company scales hiring in lower-cost departments like Customer Support and Operations.