# Trust, but Diff: Proving Two PostgreSQL Tables Are Identical

The major upgrade is done, logical replication has caught up, and monitoring looks good. But are the tables on both sides really identical? The question usually comes up after migration, before switching traffic to a logical replica, and increasingly in multi-region setups where the same data lives on several nodes. Yet the Postgres community has surprisingly few tools to answer it.

The naive approach is to fetch every row from both sides and compare them one by one. In this talk, I'll show how to beat that baseline by hashing data in blocks on the server and sending only the hashes over the network, keeping CPU, memory and traffic low. I'll show benchmarks against existing tools and the naive row-by-row approach.

I'll also cover hidden issues that can make comparisons unreliable, like false positives, where identical data looks different, and false negatives, where real differences go unnoticed. Finally, I'll talk about comparing a primary and a replica on the fly, when there's no maintenance window available.