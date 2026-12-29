EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF) SELECT count(*) FROM data;

/*
-- Query without RLS:

 Finalize Aggregate (actual rows=1.00 loops=1)
   ->  Gather (actual rows=3.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         ->  Partial Aggregate (actual rows=1.00 loops=3)
               ->  Parallel Seq Scan on data (actual rows=666666.67 loops=3)
 Planning Time: 0.053 ms
 Execution Time: 25.101 ms

-- RLS in action:
 Aggregate (actual rows=1.00 loops=1)
   ->  Seq Scan on data (actual rows=97500.00 loops=1)
         Filter: EXISTS(SubPlan exists_1)
         Rows Removed by Filter: 1902500
         SubPlan exists_1
           ->  Hash Join (actual rows=0.05 loops=2000000)
                 Hash Cond: (anc_1.id = gg.org_id)
                 CTE anc
                   ->  Recursive Union (actual rows=2.67 loops=2000000)
                         Storage: Memory  Maximum Storage: 33kB
                         ->  Result (actual rows=1.00 loops=2000000)
                         ->  Hash Join (actual rows=0.64 loops=5237500)
                               Hash Cond: (o.id = anc.id)
                               ->  Seq Scan on orgs o (actual rows=198.69 loops=5237500)
                                     Filter: (parent_id IS NOT NULL)
                                     Rows Removed by Filter: 1
                               ->  Hash (actual rows=1.00 loops=5237500)
                                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                     ->  WorkTable Scan on anc (actual rows=1.00 loops=5237500)
                 ->  CTE Scan on anc anc_1 (actual rows=2.67 loops=2000000)
                       Storage: Memory  Maximum Storage: 17kB
                 ->  Hash (actual rows=6.75 loops=2000000)
                       Buckets: 1024  Batches: 1  Memory Usage: 9kB
                       ->  Nested Loop (actual rows=6.75 loops=2000000)
                             ->  Index Only Scan using user_groups_pkey on user_groups ug (actual rows=3.00 loops=2000000)
                                   Index Cond: (user_name = CURRENT_USER)
                                   Heap Fetches: 0
                                   Index Searches: 2000000
                             ->  Bitmap Heap Scan on group_grants gg (actual rows=2.25 loops=6000000)
                                   Recheck Cond: (group_id = ug.group_id)
                                   Filter: (level >= data.access_level)
                                   Rows Removed by Filter: 1
                                   Heap Blocks: exact=8000000
                                   ->  Bitmap Index Scan on group_grants_pkey (actual rows=3.33 loops=6000000)
                                         Index Cond: (group_id = ug.group_id)
                                         Index Searches: 6000000
 Planning Time: 0.438 ms
 Execution Time: 50918.791 ms
(38 rows)

-- Memoized subplan:

 Aggregate (actual rows=1.00 loops=1)
   ->  Seq Scan on data (actual rows=97500.00 loops=1)
         Filter: EXISTS(SubPlan exists_1)
         Rows Removed by Filter: 1902500
         SubPlan exists_1
           ->  Memoize (actual rows=0.05 loops=2000000)
                 Cache Key: data.org_id, data.access_level
                 Cache Mode: binary
                 Hits: 1999200  Misses: 800  Evictions: 0  Overflows: 0  Memory Usage: 58kB
                 CTE anc
                   ->  Recursive Union (actual rows=2.67 loops=800)
                         Storage: Memory  Maximum Storage: 33kB
                         ->  Result (actual rows=1.00 loops=800)
                         ->  Hash Join (actual rows=0.64 loops=2095)
                               Hash Cond: (o.id = anc.id)
                               ->  Seq Scan on orgs o (actual rows=198.69 loops=2095)
                                     Filter: (parent_id IS NOT NULL)
                                     Rows Removed by Filter: 1
                               ->  Hash (actual rows=1.00 loops=2095)
                                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                     ->  WorkTable Scan on anc (actual rows=1.00 loops=2095)
                 ->  Hash Join (actual rows=0.05 loops=800)
                       Hash Cond: (anc_1.id = gg.org_id)
                       ->  CTE Scan on anc anc_1 (actual rows=2.67 loops=800)
                             Storage: Memory  Maximum Storage: 17kB
                       ->  Hash (actual rows=6.75 loops=800)
                             Buckets: 1024  Batches: 1  Memory Usage: 9kB
                             ->  Nested Loop (actual rows=6.75 loops=800)
                                   ->  Index Only Scan using user_groups_pkey on user_groups ug (actual rows=3.00 loops=800)
                                         Index Cond: (user_name = CURRENT_USER)
                                         Heap Fetches: 0
                                         Index Searches: 800
                                   ->  Bitmap Heap Scan on group_grants gg (actual rows=2.25 loops=2400)
                                         Recheck Cond: (group_id = ug.group_id)
                                         Filter: (level >= data.access_level)
                                         Rows Removed by Filter: 1
                                         Heap Blocks: exact=3200
                                         ->  Bitmap Index Scan on group_grants_pkey (actual rows=3.33 loops=2400)
                                               Index Cond: (group_id = ug.group_id)
                                               Index Searches: 2400
 Planning Time: 0.641 ms
 Execution Time: 310.265 ms
(42 rows)

-- With a start date:

-- base execution:

 Aggregate (actual rows=1.00 loops=1)
   ->  Seq Scan on data (actual rows=75546.00 loops=1)
         Filter: EXISTS(SubPlan exists_1)
         Rows Removed by Filter: 1924454
         SubPlan exists_1
           ->  Hash Join (actual rows=0.04 loops=2000000)
                 Hash Cond: (anc_1.id = gg.org_id)
                 CTE anc
                   ->  Recursive Union (actual rows=2.68 loops=1776686)
                         Storage: Memory  Maximum Storage: 33kB
                         ->  Result (actual rows=1.00 loops=1776686)
                         ->  Hash Join (actual rows=0.64 loops=4685269)
                               Hash Cond: (o.id = anc.id)
                               ->  Seq Scan on orgs o (actual rows=198.70 loops=4685269)
                                     Filter: (parent_id IS NOT NULL)
                                     Rows Removed by Filter: 1
                               ->  Hash (actual rows=1.00 loops=4685269)
                                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                     ->  WorkTable Scan on anc (actual rows=1.00 loops=4685269)
                 ->  CTE Scan on anc anc_1 (actual rows=2.68 loops=1776686)
                       Storage: Memory  Maximum Storage: 17kB
                 ->  Hash (actual rows=4.91 loops=2000000)
                       Buckets: 1024  Batches: 1  Memory Usage: 9kB
                       ->  Nested Loop (actual rows=4.91 loops=2000000)
                             ->  Index Only Scan using user_groups_pkey on user_groups ug (actual rows=3.00 loops=2000000)
                                   Index Cond: (user_name = CURRENT_USER)
                                   Heap Fetches: 0
                                   Index Searches: 2000000
                             ->  Index Scan using group_grants_pkey on group_grants gg (actual rows=1.64 loops=6000000)
                                   Index Cond: (group_id = ug.group_id)
                                   Filter: ((level >= data.access_level) AND (valid_from <= data.created))
                                   Rows Removed by Filter: 2
                                   Index Searches: 6000000
 Planning Time: 0.988 ms
 Execution Time: 44409.721 ms
(35 rows)

-- Memoize:

 Aggregate (actual rows=1.00 loops=1)
   ->  Seq Scan on data (actual rows=75546.00 loops=1)
         Filter: EXISTS(SubPlan exists_1)
         Rows Removed by Filter: 1924454
         SubPlan exists_1
           ->  Memoize (actual rows=0.04 loops=2000000)
                 Cache Key: data.org_id, data.access_level, data.created
                 Cache Mode: binary
                 Hits: 1941600  Misses: 58400  Evictions: 0  Overflows: 0  Memory Usage: 4387kB
                 CTE anc
                   ->  Recursive Union (actual rows=2.68 loops=51881)
                         Storage: Memory  Maximum Storage: 33kB
                         ->  Result (actual rows=1.00 loops=51881)
                         ->  Hash Join (actual rows=0.64 loops=136812)
                               Hash Cond: (o.id = anc.id)
                               ->  Seq Scan on orgs o (actual rows=198.70 loops=136812)
                                     Filter: (parent_id IS NOT NULL)
                                     Rows Removed by Filter: 1
                               ->  Hash (actual rows=1.00 loops=136812)
                                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                     ->  WorkTable Scan on anc (actual rows=1.00 loops=136812)
                 ->  Hash Join (actual rows=0.04 loops=58400)
                       Hash Cond: (anc_1.id = gg.org_id)
                       ->  CTE Scan on anc anc_1 (actual rows=2.68 loops=51881)
                             Storage: Memory  Maximum Storage: 17kB
                       ->  Hash (actual rows=4.91 loops=58400)
                             Buckets: 1024  Batches: 1  Memory Usage: 9kB
                             ->  Nested Loop (actual rows=4.91 loops=58400)
                                   ->  Index Only Scan using user_groups_pkey on user_groups ug (actual rows=3.00 loops=58400)
                                         Index Cond: (user_name = CURRENT_USER)
                                         Heap Fetches: 0
                                         Index Searches: 58400
                                   ->  Index Scan using group_grants_pkey on group_grants gg (actual rows=1.64 loops=175200)
                                         Index Cond: (group_id = ug.group_id)
                                         Filter: ((level >= data.access_level) AND (valid_from <= data.created))
                                         Rows Removed by Filter: 2
                                         Index Searches: 175200
 Planning Time: 0.379 ms
 Execution Time: 1646.472 ms
(39 rows)
*/