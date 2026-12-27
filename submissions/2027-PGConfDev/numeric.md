# Fast paths for numeric

People use the numeric type to represent money in PostgreSQL. Benchmarks show that operations on this type are much slower and use much more memory than operations on integer or double-precision types. It is sad, because the amounts defined by financial formats and regulations and stored in ERP systems are very rarely more than 18 digits, which fits well within the bounds of a bigint.

In that talk I’d like to discuss that decimal arithmetic isn’t the only issue. Memory allocation, the cost of unpacking the short on-disk format before almost any operation, the use of universal operators for comparison and hashing, and expensive per-group aggregate state add significant overhead. Real schemas use precision limits, so most values can be processed in a simpler way.

I will show four features currently under discussion on pgsql-hackers that speed up processing: using a stack buffer for short values, identifying equality and hashing without unpacking, employing int64 arithmetic for small operands, and an int128 accumulator for sum and avg.

All four optimisations follow the same pattern: check the header, take a fast path if the value is suitable, and fall back to the existing code, if needed. The question is whether it makes sense to apply these approaches to other types based on short varlena. That’s why I think the patch set is worth getting into core: it’s a reusable pattern, not just a faster numeric type.