# Trust, but Diff: Proving Two PostgreSQL Tables Are Identical

The major upgrade is done, logical replication has caught up, and monitoring looks good. But are the tables on both sides really identical? The question comes up after every migration, before traffic moves to a logical replica, and constantly in multi-region clusters where the same rows live on several nodes.

The naive answer is to fetch every row from both sides and compare them on the client, which is how GUI tools such as DBeaver Data Compare work. Hashing blocks of rows on the server is not new either: pg_comparator did it two decades ago. In this talk, I will take the method apart: how to split a table into key ranges, hash each range where the data lives, and search further only where the hashes disagree; when a Merkle tree over those hashes pays for itself and when it does not; and what each approach costs in CPU, memory and network traffic.

Most of the talk is about why a "match" can lie. Identical data can look different, like canonical cases with numeric 1.0 versus 1.00, float, or timestamptz text output that depends on session settings. But sometimes real differences can stay hidden because of output or hash functions implementation.

Every technique in the talk can be tried with ACE, pgEdge's open-source consistency checker (PostgreSQL License), but none of them depends on it.
