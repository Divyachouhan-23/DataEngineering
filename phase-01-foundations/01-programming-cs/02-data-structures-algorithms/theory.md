# Data Structures & Algorithms — Theory

You don't need competitive programming mastery to be a data engineer. You **do** need to reason about performance when your Spark job runs for 6 hours instead of 20 minutes, or when your Python script OOMs on a 50 GB file.

---

## 1. Why DSA Matters for Data Engineers

| Scenario | DSA Concept |
|----------|-------------|
| "Why is my join so slow?" | Hash joins vs nested loop joins — O(n+m) vs O(n×m) |
| "Can I load this file in memory?" | Space complexity |
| "Which dedup strategy?" | Hash set — O(1) lookup |
| Spark stage planning | Graph traversal (DAG of transformations) |
| FAANG interviews | Easy/medium array, hash map, string problems |

---

## 2. Big-O Complexity (Essential)

| Notation | Name | Example |
|----------|------|---------|
| O(1) | Constant | Dict lookup, hash set membership |
| O(log n) | Logarithmic | Binary search on sorted data |
| O(n) | Linear | Single pass through a file |
| O(n log n) | Linearithmic | Efficient sorting (merge sort, timsort) |
| O(n²) | Quadratic | Nested loops comparing every pair |
| O(2ⁿ) | Exponential | Avoid — brute-force subsets |

**Rule of thumb at scale:**

- O(n) on 1 billion rows → feasible with distributed processing
- O(n²) on 1 billion rows → production incident

### Amortized Analysis

Python `list.append()` is O(1) amortized — occasional resize copies, but average case is constant.

---

## 3. Core Data Structures

### Arrays / Lists

- Index access: O(1)
- Search unsorted: O(n)
- Append: O(1) amortized

```python
rows = [1, 2, 3]
rows[0]  # O(1)
```

### Hash Maps (dict) & Hash Sets (set)

- Insert, lookup, delete: O(1) average
- **Most used structure in DE** — dedup, enrichment joins in memory, counting

```python
seen_ids: set[int] = set()
counts: dict[str, int] = {}
```

### Stacks & Queues

- Stack (LIFO): DFS, undo operations
- Queue (FIFO): BFS, job processing buffers

```python
from collections import deque
queue = deque()
queue.append(item)   # enqueue
queue.popleft()      # dequeue — O(1)
```

### Trees

- Binary search tree: O(log n) search if balanced
- **File systems, partition trees, decision trees in ML pipelines**
- B-trees: how database indexes work internally

### Graphs

- Nodes + edges
- **Lineage graphs, DAG dependencies (Airflow), network topologies**
- Traversal: BFS (shortest path unweighted), DFS (cycle detection)

---

## 4. Essential Algorithms

### Sorting

```python
sorted(rows, key=lambda r: r["timestamp"])  # O(n log n)
```

Know: Python uses Timsort. For large data, sort in SQL/Spark, not in Python memory.

### Binary Search

Find element in sorted array in O(log n):

```python
def binary_search(arr: list[int], target: int) -> int:
    lo, hi = 0, len(arr) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if arr[mid] == target:
            return mid
        if arr[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1
```

Use case: finding partition boundaries, time-range lookups.

### Two Pointers

Efficient for sorted arrays — O(n) instead of O(n²):

```python
def has_pair_with_sum(arr: list[int], target: int) -> bool:
    left, right = 0, len(arr) - 1
    while left < right:
        current = arr[left] + arr[right]
        if current == target:
            return True
        if current < target:
            left += 1
        else:
            right -= 1
    return False
```

### BFS & DFS

**BFS** — level-by-level, shortest path in unweighted graphs:

```python
from collections import deque

def bfs(graph: dict[str, list[str]], start: str) -> list[str]:
    visited = {start}
    queue = deque([start])
    order = []
    while queue:
        node = queue.popleft()
        order.append(node)
        for neighbor in graph.get(node, []):
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)
    return order
```

**DFS** — go deep first, cycle detection, topological sort (task dependencies):

```python
def dfs(graph: dict[str, list[str]], start: str, visited: set | None = None) -> list[str]:
    visited = visited or set()
    if start in visited:
        return []
    visited.add(start)
    order = [start]
    for neighbor in graph.get(start, []):
        order.extend(dfs(graph, neighbor, visited))
    return order
```

---

## 5. DE-Specific Applications

| Problem | Approach | Complexity |
|---------|----------|------------|
| Dedup 10M records by ID | `set` or Spark `dropDuplicates` | O(n) |
| Find overlapping date ranges | Sort + sweep line | O(n log n) |
| Count occurrences by key | `dict` counter / `Counter` | O(n) |
| Join two datasets in memory | Hash map on smaller dataset | O(n+m) |
| Detect circular pipeline deps | DFS cycle detection | O(V+E) |

---

## 6. What to Practice (and What to Skip)

**Practice:**
- Hash map problems (Two Sum, group anagrams)
- Array/string easy/medium
- Basic BFS/DFS on graphs
- Explaining Big-O of your solutions

**Skip (for now):**
- Hard dynamic programming
- Advanced graph algorithms (Dijkstra, Floyd-Warshall)
- Bit manipulation tricks

---

## Key Takeaways

1. Hash maps and sets are your daily tools — master O(1) lookups.
2. Nested loops on large datasets are a red flag — think O(n²).
3. BFS/DFS model real pipeline dependency graphs.
4. You must articulate *why* an approach is O(n) vs O(n²) in interviews.

**Next:** [exercises.md](./exercises.md)
