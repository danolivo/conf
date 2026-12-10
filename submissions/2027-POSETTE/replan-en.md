# Prospects of Automated Query Replanning in PostgreSQL

Even with fresh, rich statistics, the PostgreSQL planner can pick a query plan that runs unacceptably long. Adaptive planning and run-time plan choice can ease the situation, but do not solve the problem as a whole.
For this reason, both research and practical implementations in PostgreSQL forks have recently appeared for query replanning. On a trigger, the replan module interrupts query execution, walks the PlanState tree, extracts instrumentation data about the work actually done by each plan node, and replans the query. A distinctive feature of this technique is its transparency for the user: unlike statement_timeout, it doesn't cancel the query, but increases the time spent waiting for a response.
During the development of pg_plan_advice, we added a significant part of the infrastructure to the Postgres core, substantially reducing the invasiveness of the patches in the fork.
In the talk, I will describe the design of the replanning mechanism and its main subsystems, discuss the tool's use cases, and describe the changes required in the PostgreSQL core to implement this functionality as an extension.

# Experience:

- Scientific conferences (English, 2004 - 2018)
- PG Confs/ PGDays (Russian, 2018 - 2022)
- PGDay Israel - 2023, 2024, 2026
- PGConf.EU - 2026

# Timezone

Madrid, CET