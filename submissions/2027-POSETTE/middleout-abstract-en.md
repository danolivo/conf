# Hybrid Query Planning: Bottom-Up and Back Again

Every query planning method has its limitations. Knowledge of a LIMIT clause, for example, is a valuable hint for the optimiser: the query does not need its full result, so the planner may choose methods with the lowest startup cost. However, it is unknown whether the query execution logic will allow the result to be returned before all rows have been examined: a selective filter or an aggregate higher in the plan renders the hint useless, and methods with the lowest total cost become the better choice. The PostgreSQL planner builds the plan bottom-up and makes this choice before it knows whether the LIMIT is applicable to a given node.

In this talk, I will show concrete cases where the optimiser's architecture narrows the search space or forces it to simply guess the shape of the final plan. Then I will present the hybrid planning method: the usual bottom-up pass is followed by a top-down pass over the chosen path tree. I will also explain which changes to the core the method needs before it can be used to its full extent.

Finally, a practical example of the method: caching the results of correlated subplans. The `pg_middleout` extension uses cost estimates to decide whether to place a Memoize node above a subplan. The extension is available on GitHub under the MIT licence.
