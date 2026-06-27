# Data Structures & Algorithms — Solutions

---

## Problem 1: Two Sum — O(n) time, O(n) space

```python
def two_sum(nums: list[int], k: int) -> tuple[int, int]:
    seen: dict[int, int] = {}
    for i, num in enumerate(nums):
        complement = k - num
        if complement in seen:
            return (seen[complement], i)
        seen[num] = i
    raise ValueError("No solution")
```

One pass with hash map — classic FAANG pattern.

---

## Problem 2: First Non-Repeating — O(n) time, O(n) space

```python
from collections import Counter


def first_unique(s: str) -> str | None:
    counts = Counter(s)
    for char in s:
        if counts[char] == 1:
            return char
    return None
```

Two passes but still O(n). Could use OrderedDict for one pass — not required here.

---

## Problem 3: Valid Parentheses — O(n) time, O(n) space

```python
def is_valid(s: str) -> bool:
    stack: list[str] = []
    pairs = {")": "(", "]": "[", "}": "{"}
    for char in s:
        if char in "([{":
            stack.append(char)
        elif char in ")]}":
            if not stack or stack[-1] != pairs[char]:
                return False
            stack.pop()
    return len(stack) == 0
```

Stack is LIFO — perfect for matching brackets.

---

## Problem 4: Merge Intervals — O(n log n) time

```python
def merge_intervals(intervals: list[list[int]]) -> list[list[int]]:
    if not intervals:
        return []
    intervals.sort(key=lambda x: x[0])
    merged = [intervals[0]]
    for start, end in intervals[1:]:
        if start <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], end)
        else:
            merged.append([start, end])
    return merged
```

Sort by start, then single pass merge — O(n log n) dominated by sort.

---

## Problem 5: Top K Frequent — O(n) average time

```python
from collections import Counter


def top_k_frequent(nums: list[int], k: int) -> list[int]:
    counts = Counter(nums)
    return [item for item, _ in counts.most_common(k)]
```

`most_common(k)` uses heap internally — O(n log k). For interviews, mention Counter + heap.

---

## Problem 6: BFS Shortest Path — O(V + E)

```python
from collections import deque


def shortest_path(graph: dict[str, list[str]], start: str, end: str) -> int:
    if start == end:
        return 0
    visited = {start}
    queue = deque([(start, 0)])
    while queue:
        node, dist = queue.popleft()
        for neighbor in graph.get(node, []):
            if neighbor == end:
                return dist + 1
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append((neighbor, dist + 1))
    return -1
```

BFS guarantees shortest path in unweighted graphs.

---

## Problem 7: Cycle Detection — O(V + E)

```python
def has_cycle(graph: dict[str, list[str]]) -> bool:
    WHITE, GRAY, BLACK = 0, 1, 2
    state = {node: WHITE for node in graph}

    def dfs(node: str) -> bool:
        state[node] = GRAY
        for neighbor in graph.get(node, []):
            if neighbor not in state:
                state[neighbor] = WHITE
            if state[neighbor] == GRAY:
                return True
            if state[neighbor] == WHITE and dfs(neighbor):
                return True
        state[node] = BLACK
        return False

    for node in graph:
        if state[node] == WHITE and dfs(node):
            return True
    return False
```

Three-color DFS: GRAY node revisited = back edge = cycle. Airflow uses this to reject cyclic DAGs.

---

## Problem 8: Big-O Analysis

| Scenario | Complexity | Acceptable for 100M rows? |
|----------|------------|---------------------------|
| Nested loop join | O(n×m) | **No** — use hash join or SQL |
| Single pass + dict lookup | O(n) | **Yes** — with streaming/distributed |
| Sort in Python memory | O(n log n) time, O(n) space | **Risky** — memory may OOM; use Spark/SQL |
| Binary search on partitions | O(log n) | **Yes** — tiny compared to n |

---

## Problem 9: Dedup Preserve Order — O(n) time

```python
def dedup_preserve_order(items: list) -> list:
    seen: set = set()
    result = []
    for item in items:
        if item not in seen:
            seen.add(item)
            result.append(item)
    return result
```

Hash set for O(1) membership check.

---

## Problem 10: Anagram Groups — O(n × k log k) where k = max string length

```python
from collections import defaultdict


def group_anagrams(words: list[str]) -> list[list[str]]:
    groups: dict[tuple[str, ...], list[str]] = defaultdict(list)
    for word in words:
        key = tuple(sorted(word))
        groups[key].append(word)
    return list(groups.values())
```

Sorted tuple as hash key — simple and correct. Could use character count tuple for O(n × k).

---

## Interview Tip

Always follow this structure in FAANG coding rounds:

1. Clarify inputs/edge cases
2. State brute force + complexity
3. Optimize with hash map / sort / two pointers
4. State final Big-O
5. Walk through an example
