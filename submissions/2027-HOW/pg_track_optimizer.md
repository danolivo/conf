Title:
Exposing Planner Misestimation to AI Monitoring Tools

Abstract:
AI-driven tools for monitoring and tuning PostgreSQL are becoming common, but most of them read the same sources a human DBA does: pg_stat_statements, the logs, and the occasional EXPLAIN. These sources tell an agent which queries consume time. They don't tell it whether the planner chose a poor plan, or why. A query that takes 20 ms instead of 2 ms, ten million times a day, looks perfectly healthy from the outside. Without a signal from inside the optimiser, an agent can only guess.

In this talk, I will discuss what makes a good sensor for automated analysis of planner decisions, using pg_track_optimizer as an example. Its metrics rest on three principles: log-scale normalisation of estimation errors, weighting by each node's share of the query, and dimensionless results. Together, they allow a 2 ms lookup and a ten-minute report to be ranked on the same scale.

I will also present the specific set of metrics that already lets us identify planning issues in the heavy stream of long, verbose queries typical of ERP systems. I will show how an agent or a DBA can use these metrics to find queries whose plans are worth fixing, and how fixing them speeds up query processing and cuts the compute bill.