// =============================================================================
// Neo4j (Cypher) Seed Script:
// 1. Ensures TechCorp, Alice Smith (Task 1), and Bob Jones (Task 2) exist
// 2. Creates two :Project nodes
// 3. Links 10 employees to TechCorp and assigns 7 to Project Alpha, 3 to Project Beta
// Uses MERGE + ON CREATE SET to stay idempotent on repeated execution.
// =============================================================================

// Ensure Company exists (Task 1)
MERGE (c:Company {name: "TechCorp"})
ON CREATE SET c.industry = "Software", c.city = "New York"

// Ensure Alice Smith & WORKS_FOR exist (Task 1)
MERGE (alice:Person {name: "Alice Smith"})
ON CREATE SET alice.role = "Backend Developer", alice.salary = 85000, alice.remote = true
MERGE (alice)-[ra:WORKS_FOR]->(c)
ON CREATE SET ra.since = 2021, ra.employment_type = "Full-time"

// Ensure Bob Jones & WORKS_FOR exist (Task 2)
MERGE (bob:Person {name: "Bob Jones"})
ON CREATE SET bob.role = "Frontend Developer", bob.salary = 78000, bob.remote = false
MERGE (bob)-[rb:WORKS_FOR]->(c)
ON CREATE SET rb.since = 2022, rb.employment_type = "Full-time"

// Create two Project nodes
MERGE (proj1:Project {name: "Project Alpha"})
ON CREATE SET proj1.status = "Active", proj1.budget = 250000, proj1.priority = "High"

MERGE (proj2:Project {name: "Project Beta"})
ON CREATE SET proj2.status = "Planning", proj2.budget = 120000, proj2.priority = "Medium"

// 1. Carol Davis (Project Alpha - 1/7)
MERGE (p1:Person {name: "Carol Davis"})
ON CREATE SET p1.role = "Data Engineer", p1.salary = 92000, p1.remote = true
MERGE (p1)-[r1:WORKS_FOR]->(c)
ON CREATE SET r1.since = 2021, r1.employment_type = "Full-time"
MERGE (p1)-[a1:ASSIGNED_TO]->(proj1)
ON CREATE SET a1.allocation = 100, a1.role_on_project = "Data Lead"

// 2. David Miller (Project Alpha - 2/7)
MERGE (p2:Person {name: "David Miller"})
ON CREATE SET p2.role = "DevOps Engineer", p2.salary = 96000, p2.remote = true
MERGE (p2)-[r2:WORKS_FOR]->(c)
ON CREATE SET r2.since = 2020, r2.employment_type = "Full-time"
MERGE (p2)-[a2:ASSIGNED_TO]->(proj1)
ON CREATE SET a2.allocation = 80, a2.role_on_project = "Cloud Infrastructure"

// 3. Eve Wilson (Project Alpha - 3/7)
MERGE (p3:Person {name: "Eve Wilson"})
ON CREATE SET p3.role = "QA Automation Engineer", p3.salary = 74000, p3.remote = false
MERGE (p3)-[r3:WORKS_FOR]->(c)
ON CREATE SET r3.since = 2022, r3.employment_type = "Full-time"
MERGE (p3)-[a3:ASSIGNED_TO]->(proj1)
ON CREATE SET a3.allocation = 100, a3.role_on_project = "Test Automation"

// 4. Frank Moore (Project Alpha - 4/7)
MERGE (p4:Person {name: "Frank Moore"})
ON CREATE SET p4.role = "Security Analyst", p4.salary = 89000, p4.remote = true
MERGE (p4)-[r4:WORKS_FOR]->(c)
ON CREATE SET r4.since = 2023, r4.employment_type = "Full-time"
MERGE (p4)-[a4:ASSIGNED_TO]->(proj1)
ON CREATE SET a4.allocation = 50, a4.role_on_project = "AppSec Review"

// 5. Grace Taylor (Project Alpha - 5/7)
MERGE (p5:Person {name: "Grace Taylor"})
ON CREATE SET p5.role = "Product Manager", p5.salary = 98000, p5.remote = false
MERGE (p5)-[r5:WORKS_FOR]->(c)
ON CREATE SET r5.since = 2020, r5.employment_type = "Full-time"
MERGE (p5)-[a5:ASSIGNED_TO]->(proj1)
ON CREATE SET a5.allocation = 75, a5.role_on_project = "Product Owner"

// 6. Henry Anderson (Project Alpha - 6/7)
MERGE (p6:Person {name: "Henry Anderson"})
ON CREATE SET p6.role = "Backend Developer", p6.salary = 83000, p6.remote = false
MERGE (p6)-[r6:WORKS_FOR]->(c)
ON CREATE SET r6.since = 2023, r6.employment_type = "Full-time"
MERGE (p6)-[a6:ASSIGNED_TO]->(proj1)
ON CREATE SET a6.allocation = 100, a6.role_on_project = "Core API Engineer"

// 7. Ivy Thomas (Project Alpha - 7/7)
MERGE (p7:Person {name: "Ivy Thomas"})
ON CREATE SET p7.role = "Frontend Developer", p7.salary = 80000, p7.remote = true
MERGE (p7)-[r7:WORKS_FOR]->(c)
ON CREATE SET r7.since = 2022, r7.employment_type = "Part-time"
MERGE (p7)-[a7:ASSIGNED_TO]->(proj1)
ON CREATE SET a7.allocation = 60, a7.role_on_project = "UI Engineer"

// 8. Jack Jackson (Project Beta - 1/3)
MERGE (p8:Person {name: "Jack Jackson"})
ON CREATE SET p8.role = "Machine Learning Engineer", p8.salary = 105000, p8.remote = true
MERGE (p8)-[r8:WORKS_FOR]->(c)
ON CREATE SET r8.since = 2021, r8.employment_type = "Full-time"
MERGE (p8)-[a8:ASSIGNED_TO]->(proj2)
ON CREATE SET a8.allocation = 100, a8.role_on_project = "ML Lead"

// 9. Kate White (Project Beta - 2/3)
MERGE (p9:Person {name: "Kate White"})
ON CREATE SET p9.role = "UX Designer", p9.salary = 76000, p9.remote = false
MERGE (p9)-[r9:WORKS_FOR]->(c)
ON CREATE SET r9.since = 2023, r9.employment_type = "Full-time"
MERGE (p9)-[a9:ASSIGNED_TO]->(proj2)
ON CREATE SET a9.allocation = 70, a9.role_on_project = "UX Researcher"

// 10. Liam Harris (Project Beta - 3/3)
MERGE (p10:Person {name: "Liam Harris"})
ON CREATE SET p10.role = "Site Reliability Engineer", p10.salary = 94000, p10.remote = true
MERGE (p10)-[r10:WORKS_FOR]->(c)
ON CREATE SET r10.since = 2022, r10.employment_type = "Full-time"
MERGE (p10)-[a10:ASSIGNED_TO]->(proj2)
ON CREATE SET a10.allocation = 50, a10.role_on_project = "Reliability Advisor"

RETURN c.name AS company, proj1.name AS first_project, proj2.name AS second_project;