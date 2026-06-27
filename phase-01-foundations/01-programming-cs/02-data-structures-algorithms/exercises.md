# Data Structures & Algorithms — Exercises

For each problem, state the **time complexity** of your solution before checking [solutions.md](./solutions.md).

---

## Problem 1: Two Sum (Hash Map Classic)

Given a list of integers `nums` and target `k`, return indices of two numbers that add up to `k`. Exactly one solution exists.

```python
two_sum([2, 7, 11, 15], 9)  # → (0, 1)
```

---

## Problem 2: First Non-Repeating Character

Given a string, return the first character that appears only once. Return `None` if none exists.

```python
first_unique("leetcode")  # → 'l'
first_unique("aabb")      # → None
```

---

## Problem 3: Valid Parentheses

Given a string of `()[]{}`, determine if brackets are balanced.

```python
is_valid("({[]})")  # → True
is_valid("([)]")    # → False
```

---

## Problem 4: Merge Intervals

Given `[start, end]` intervals, merge overlapping ones.

```python
merge_intervals([[1,3],[2,6],[8,10],[15,18]])
# → [[1,6],[8,10],[15,18]]
```

**DE context:** Merging overlapping event time ranges in sessionization.

---

## Problem 5: Top K Frequent Elements

Return the `k` most frequent elements in a list.

```python
top_k_frequent([1,1,1,2,2,3], k=2)  # → [1, 2] (order may vary)
```

**DE context:** Finding top N products by order count.

---

## Problem 6: BFS — Shortest Path

Given an unweighted graph (adjacency list) and start/end nodes, return the shortest path length. Return `-1` if unreachable.

```python
graph = {
    "A": ["B", "C"],
    "B": ["D"],
    "C": ["D"],
    "D": [],
}
shortest_path(graph, "A", "D")  # → 2
```

---

## Problem 7: DFS — Detect Cycle in Pipeline DAG

Given a directed graph representing task dependencies (`task → [depends_on...]`), return `True` if a circular dependency exists.

```python
tasks = {
    "extract": [],
    "transform": ["extract"],
    "load": ["transform"],
}
has_cycle(tasks)  # → False

tasks_cycle = {
    "A": ["B"],
    "B": ["C"],
    "C": ["A"],
}
has_cycle(tasks_cycle)  # → True
```

---

## Problem 8: Big-O Analysis (No Code)

For each scenario, state the complexity and whether it's acceptable for 100 million rows:

1. Nested loop join of two tables without indexes
2. Single pass through a file with dict lookup per row
3. Sort entire dataset in Python memory
4. Binary search on sorted partition list

---

## Problem 9: Dedup With Order Preserved

Remove duplicates from a list while preserving first occurrence order. Do better than O(n²).

```python
dedup_preserve_order([3, 1, 2, 1, 3, 4])  # → [3, 1, 2, 4]
```

---

## Problem 10: Anagram Groups

Group a list of strings that are anagrams of each other.

```python
group_anagrams(["eat","tea","tan","ate","nat","bat"])
# → [["eat","tea","ate"], ["tan","nat"], ["bat"]]
```

**DE context:** Grouping equivalent records for fuzzy dedup.

---

## Reflection

Which problems used hash maps? Which used sorting? When did BFS beat DFS?
