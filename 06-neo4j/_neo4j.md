---
marp: true
theme: default
paginate: true
size: 16:9
---

<!--
_class: lead invert
_paginate: false
-->

# Graph Databases

**Course:** NoSQL Databases

---

# Graph

Data model made of **nodes** (entities) and **relationships** (connections) between them

> **Short definition:** A set of **nodes** linked by **relationships** to model and traverse connected data directly.

---

# Property Graph Core Concepts

- `Node` (Vertex): An entity in the domain (e.g., a person, family, employee, project).
- `Label`: A tag/category grouping nodes (e.g., `:Person`, `:family`) – a node can have multiple labels or none.
- `Relationship` (Edge): A named, directed connection between two nodes (`(a)-[:SON_OF]->(b)`) with a start node, end node, and type.
- `Property`: A key-value attribute stored on a node or relationship (e.g., `{name: "John", birthYear: 1990}`).

> _Property graph: network of nodes and directed, typed relationships with key-value properties on both ends and edges_

---

![h:580](property_graph_model.jpeg)

---

# Why Graph Databases?

**When are graphs preferred over relational tables?**

- `Connected Data & Deep Traversals`: Friends-of-friends, org charts, dependency trees, recommendations.
- `Avoiding Expensive Multi-JOINs`: Traversing relationships follows direct pointers/adjacency rather than joining large tables at query time.
- `Evolving Domain Models`: Adding new relationship types or node properties requires no `ALTER TABLE` or bridge tables.

---

# Relational (SQL) vs. Graph (Neo4j)

| Feature | Relational (PostgreSQL) | Graph (Neo4j) |
| --- | --- | --- |
| **Data Model** | Tables, rows, columns | Nodes, labels, directed relationships, properties |
| **Connections** | Foreign keys + JOIN at query time | First-class relationships traversed directly |
| **Schema** | Strict table/column defs | Flexible properties & labels |
| **Query Language** | SQL (SELECT, JOIN, GROUP) | Cypher (MATCH, WHERE, CREATE) |
| **Best Fit** | Tabular reporting, rigid schemas, set ops | Connected traversals, paths, social/network graphs |

---

# Cypher Language (CQL)

- Query Structure:

    ```sql
    MATCH (p:Person)-[:WORKS_ON {role: "Lead"}]->(pr:Project)
    WHERE pr.status = "ACTIVE"
    RETURN p.name AS person, pr.name AS project;
    ```
- Query Variables (e.g. `p`, `pr`):
  - Scoped to a **single query** – not stored as a node name in the database.
  - Use properties (e.g., `name`) or `elementId(n)` to identify nodes across queries.

---

# Query Result (`RETURN`)

```sql
MATCH (f:family { name: "Kowalscy" })
SET f.city = "Kraków", f.members = 4
RETURN f;
```

- `RETURN` specifies what values, nodes, relationships, or paths are sent back to the client (`cypher-shell`, Neo4j Browser, driver).
- Omitting `RETURN`:
  - in a write query: still applies changes, but returns only summary counters
  - on a read-only `MATCH`: causes a syntax error

---

# CQL Core Operations

- Pattern Matching & Filtering: `MATCH`, `WHERE`
- Reading & Shaping Output: `RETURN`, `AS`, `ORDER BY`, `LIMIT`, `DISTINCT`
- Graph Mutations: `CREATE`, `MERGE`, `SET`, `DELETE`, `DETACH DELETE`

---

# Creating Node (`CREATE`)

- Use `CREATE` and parentheses `(...)` to create a node:

    ```sql
    CREATE (n)
    RETURN n;
    ```


- `n` is a **query variable** (exists only during a single query) – it is **not** saved as a node name in the database.
- add `RETURN` to inspect the created node:


---

# Adding Labels (`:Label`)

- Labels group nodes by role or category (e.g., `:Person`, `:Employee`, `:Project`).
- Add a label when creating a node:

    ```sql
    CREATE (p:Person)
    RETURN p;
    ```

- Add or append labels to an **existing** node using `MATCH` + `SET`:

    ```sql
    MATCH (n)
    WHERE elementId(n) = "4:...:0"
    SET n:Person:Manager
    RETURN labels(n), n;
    ```

---

# Creating Relationship (`-[:TYPE]->`)

- Relationships are **named** and **directed** (`->` or `<-`).
- Match existing nodes first, then create the relationship in `CREATE`:

    ```sql
    MATCH (a:Employee { name: "Anna" }), (p:Project { name: "Core API" })
    CREATE (a)-[r:WORKS_ON]->(p)
    RETURN a, r, p;
    ```

- Use `MERGE` instead of `CREATE` if you want to avoid creating duplicate relationships on repeated runs:

    ```sql
    MATCH (a:Employee { name: "Anna" }), (p:Project { name: "Core API" })
    MERGE (a)-[r:WORKS_ON]->(p)
    RETURN a, r, p;
    ```

---

# Adding Properties on Nodes & Relationships

- Properties are key-value attributes stored in `{ ... }` (strings, numbers, booleans, arrays).
- **On a node** (at creation or later via `SET` / `+=`):

    ```sql
    CREATE (e:Employee { name: "Anna", hireYear: 2022 })
    RETURN e;
    ```

    ```sql
    MATCH (e:Employee { name: "Anna" })
    SET e += { department: "Engineering", isRemote: true }
    RETURN e;
    ```
---

- **On a relationship** (at creation or later via `SET`):

    ```sql
    MATCH (e:Employee { name: "Anna" }), (p:Project { name: "Core API" })
    CREATE (e)-[r:WORKS_ON { role: "Lead", allocation: 0.5 }]->(p)
    SET r.since = 2024
    RETURN e, r, p;
    ```

---

# Retrieving Nodes (`MATCH`, `WHERE`, `RETURN`)

- **Match all nodes or nodes with a specific label**:

    ```sql
    MATCH (n)
    RETURN n;
    ```

    ```sql
    MATCH (e:Employee)
    RETURN e.name AS name, e.department AS department;
    ```

---

- **Filter nodes using inline properties or a `WHERE` clause**:

    ```sql
    MATCH (e:Employee { department: "Engineering" })
    WHERE e.isRemote = true AND e.hireYear >= 2022
    RETURN e.name, e.hireYear;
    ```

---

- **Inspect distinct values, sort, or limit results**:

    ```cypher
    MATCH (e:Employee)
    RETURN DISTINCT e.department AS department
    ORDER BY department ASC
    LIMIT 5;
    ```

---

# Neo4j Tutorials

**Tutorials**
- <https://www.tutorialspoint.com/neo4j/index.htm>
- <https://www.geeksforgeeks.org/dbms/neo4j-introduction/>
- <https://youtu.be/T6L9EoBy8Zk?si=h0unM5GQ4-OhtWy0>

**Cheat Sheets**
- <https://neo4j.com/docs/cypher-manual/current/cheat-sheet/>
- <https://piazza.com/class_profile/get_resource/jsd7vhgcid7jj/jvyxpxy1wss6y3>


---

<!--
_class: lead invert
_paginate: false
-->

# Practical Tasks

---

# Running Neo4j

1. Open a terminal window on a Linux desktop.
2. Clone repository (this creates the nosql directory on desktop):
   `git clone https://github.com/stalj/nosql.git`
3. Open a terminal window in the `neo4j` folder.
4. Start Neo4j: `docker compose up -d`
5. Verify that the container is running: `docker ps`

---

# Connect to Neo4j with Browser

1. Open a browser window and go to:

   `http://localhost:7474`

2. Log in to Neo4j Browser (default username is `neo4j` and password is `password`).
3. Create a new query tab next to the Stream tab:
   - Click the + button to the right of the Stream tab to open a new query tab.
   - Rename the new tab to `MyQueries`.
4. Use this window (`MyQueries`) to write and run your Cypher queries.

---

# Task 1: Nodes, Properties & Relationship

**Scenario:** Model **Alice Smith** (`Person`) working at **TechCorp** (`Company`).

1. **Create `Person` node** (`name: "Alice Smith"`, `role: "Backend Developer"`, `salary: 85000`, `remote: true`)
2. **Create `Company` node** (`name: "TechCorp"`, `industry: "Software"`, `city: "New York"`)
3. **Connect them** with `[:WORKS_FOR]` (`since: 2021`, `employment_type: "Full-time"`) and `RETURN` the result

---

# Task 2: Add Employee & View Full Graph

**Scenario:** Add **Bob Jones** (`Person`) and link him to existing **TechCorp** (`Company`).

1. **`MATCH` existing company** where `name: "TechCorp"` (do not create a new company)
2. **`CREATE` Bob Jones** (`name: "Bob Jones"`, `role: "Frontend Developer"`, `salary: 78000`, `remote: false`)
3. Link employee with the company: `[:WORKS_FOR]` (`since: 2022`, `employment_type: "Full-time"`)
4. Display a full graph.

---

# Task 3: Projects, Seed Data & `MERGE`

**Scenario:** Load **10 employees** (`WORKS_FOR` **TechCorp**) and **2 projects** (`Project Alpha`, `Project Beta`).

1. **Run `employees.cypher`**
   - uses `MERGE` + `ON CREATE SET` for idempotency
2. **Verify project split**
   - display full graph with **7** employees on `Project Alpha`, **3** employees on `Project Beta` (`[:ASSIGNED_TO]`)
3. **Re-run the script** and confirm no duplicate nodes or relationships appear

---

# Task 4: Filtering Assigned Employees (`WHERE`)

**Scenario:** Find remote employees assigned to `Project Alpha` earning at least `90000`.

1. Match `:Person` assigned via `[:ASSIGNED_TO]` to `Project Alpha`
2. Filter with `WHERE` (`p.remote = true` and `p.salary >= 90000`)
3. Return `name`, `role`, and `salary` sorted by `salary` descending


---

# Task 5: Returning Filtered Nodes & Relationships

**Scenario:** View the graph structure for remote employees assigned to `Project Alpha` earning at least `90000`.

1. Match `:Person` linked via `[r:ASSIGNED_TO]` to `Project Alpha`
2. Filter with `WHERE` (`p.remote = true` and `p.salary >= 90000`)
3. Return the graph elements (`p`, `r`, `proj`) to inspect nodes and relationships

---

# Task 6: Counting Employees per Project (`count()`)

**Scenario:** Count how many employees are assigned to each project (`Project Alpha` vs `Project Beta`).

1. Match `:Person` nodes connected via `[:ASSIGNED_TO]` to `:Project` nodes
2. Group implicitly by `proj.name` and count matched employees with `count(p)`
3. Order results descending by `assigned_count`

---

# Task 7: Average Salary per Project (`avg()`)

**Scenario:** Calculate the average salary of employees assigned to each project.

1. Match `:Person` nodes connected via `[:ASSIGNED_TO]` to `:Project` nodes
2. Group implicitly by `proj.name` and compute average salary with `avg(p.salary)`
3. Order results descending by `avg_salary`

---

# Task 8: Updating Node Properties (`SET`)

**Scenario:** Give a salary raise (`+5000`) to all remote employees assigned to `Project Alpha`.

1. Match `:Person` nodes linked via `[:ASSIGNED_TO]` to `Project Alpha`
2. Filter with `WHERE` for remote employees (`p.remote = true`)
3. Update `p.salary` with `SET` on all matched employees and return the results

---

# Task 9: Deleting a Relationship (`DELETE`)

**Scenario:** Unassign one employee from `Project Beta` while keeping both the `:Person` and `:Project` nodes in the graph.

1. Match a `:Person` connected via `[r:ASSIGNED_TO]` to `Project Beta`
2. Filter with `WHERE` to select the target employee (`p.name = "Bob Jones"`)
3. Delete only the relationship `r` with `DELETE` and return the project name

---

# Task 10: Collecting Values into a List (`collect()`)

**Scenario:** List the names of all employees currently assigned to each project.

1. Match `:Person` nodes connected via `[:ASSIGNED_TO]` to `:Project` nodes
2. Group implicitly by `proj.name` and gather employee names with `collect(p.name)`
3. Return each project's name alongside its `team_members` list

---

# Task 11: Filtering Aggregated Results (`WITH` + `count()`)

**Scenario:** Find projects that have at least `3` assigned employees (`assigned_count >= 3`).

1. Match `:Person` nodes connected via `[:ASSIGNED_TO]` to `:Project` nodes
2. Pass `proj.name` and `count(p)` through `WITH` to compute each project's team size
3. Filter with `WHERE assigned_count >= 3` and return the matching projects

---

# Task 12: Finding Unassigned Employees (`OPTIONAL MATCH` + `IS NULL`)

**Scenario:** Find all employees who are not assigned to any project.

1. Match all `:Person` nodes with `MATCH (p:Person)`
2. Optionally match outgoing `[:ASSIGNED_TO]` relationships to `:Project` nodes (`OPTIONAL MATCH`)
3. Filter with `WHERE proj IS NULL` and return the unassigned employees

