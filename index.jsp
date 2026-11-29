<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ResultHub | Result Management System</title>
    <link rel="stylesheet" href="style.css">
</head>

<body>

<div class="dashboard">

    <!-- SIDEBAR -->
    <aside class="sidebar">
        <div class="logo">
            <div class="logo-icon">R</div>
            <span>ResultHub</span>
        </div>

        <p class="menu-title">MAIN MENU</p>

        <nav>
            <a href="#" class="nav-link active" data-page="dashboard">
                <span>▦</span> Dashboard
            </a>

            <a href="#" class="nav-link" data-page="results">
                <span>▤</span> Student Results
            </a>

            <a href="#" class="nav-link" data-page="students">
                <span>♙</span> Students
            </a>
        </nav>

        <div class="sidebar-bottom">
            <div class="admin-card">
                <div class="admin-avatar">A</div>
                <div>
                    <h4>Administrator</h4>
                    <p>Admin Account</p>
                </div>
            </div>
        </div>
    </aside>


    <!-- MAIN CONTENT -->
    <main class="main-content">

        <!-- TOPBAR -->
        <header class="topbar">
            <div>
                <h2 id="page-title">Dashboard</h2>
                <p class="breadcrumb">Home / Dashboard</p>
            </div>

            <div class="topbar-right">
                <div class="date-label" id="current-date"></div>
                <div class="profile">
                    <div class="profile-avatar">A</div>
                    <div>
                        <h4>Admin</h4>
                        <p>Administrator</p>
                    </div>
                </div>
            </div>
        </header>


        <!-- DASHBOARD PAGE -->
        <section id="dashboard-page" class="page active-page">

            <div class="welcome-section">
                <div>
                    <p class="welcome-label">WELCOME BACK!</p>
                    <h1>Result Management</h1>
                    <p>Manage student academic results easily and efficiently.</p>
                    <button class="primary-btn" onclick="openModal()">
                        + Add New Result
                    </button>
                </div>
                <div class="welcome-art">🎓</div>
            </div>


            <!-- STATISTICS -->
            <div class="stats-grid">

                <div class="stat-card">
                    <div class="stat-icon blue">♙</div>
                    <p>Total Students</p>
                    <h2 id="total-students">0</h2>
                    <span>Registered students</span>
                </div>

                <div class="stat-card">
                    <div class="stat-icon green">✓</div>
                    <p>Results Published</p>
                    <h2 id="published-results">0</h2>
                    <span>Available results</span>
                </div>

                <div class="stat-card">
                    <div class="stat-icon purple">%</div>
                    <p>Pass Percentage</p>
                    <h2 id="pass-percentage">0%</h2>
                    <span>Overall pass rate</span>
                </div>

                <div class="stat-card">
                    <div class="stat-icon orange">★</div>
                    <p>Average Score</p>
                    <h2 id="average-score">0</h2>
                    <span>Average marks</span>
                </div>

            </div>


            <!-- RECENT RESULTS -->
            <div class="content-card">

                <div class="section-heading">
                    <div>
                        <h2>Recent Student Results</h2>
                        <p>Overview of recently added results</p>
                    </div>

                    <button class="outline-btn" onclick="showPage('results')">
                        View All →
                    </button>
                </div>

                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Student Name</th>
                                <th>Roll Number</th>
                                <th>Course</th>
                                <th>Marks</th>
                                <th>Percentage</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="dashboard-table"></tbody>
                    </table>
                </div>

            </div>

        </section>


        <!-- RESULTS PAGE -->
        <section id="results-page" class="page">

            <div class="content-card">

                <div class="section-heading">
                    <div>
                        <h2>Student Results</h2>
                        <p>Manage and view all academic results</p>
                    </div>

                    <button class="primary-btn" onclick="openModal()">
                        + Add Result
                    </button>
                </div>

                <div class="table-controls">
                    <input type="text" id="search-results"
                        placeholder="Search by name or roll number..."
                        oninput="renderTables()">

                    <button class="outline-btn" onclick="exportCSV()">
                        ↓ Export CSV
                    </button>
                </div>

                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Student Name</th>
                                <th>Roll Number</th>
                                <th>Course</th>
                                <th>Marks</th>
                                <th>Percentage</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="results-table"></tbody>
                    </table>
                </div>

            </div>

        </section>


        <!-- STUDENTS PAGE -->
        <section id="students-page" class="page">

            <div class="content-card">

                <div class="section-heading">
                    <div>
                        <h2>Students Directory</h2>
                        <p>View registered student information</p>
                    </div>
                </div>

                <div class="table-controls">
                    <input type="text" id="search-students"
                        placeholder="Search student..."
                        oninput="renderTables()">
                </div>

                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Student Name</th>
                                <th>Roll Number</th>
                                <th>Course</th>
                                <th>Marks</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="students-table"></tbody>
                    </table>
                </div>

            </div>

        </section>

    </main>

</div>


<!-- ADD RESULT MODAL -->
<div class="modal-overlay" id="result-modal">

    <div class="modal">

        <div class="modal-header">
            <div>
                <h2>Add New Result</h2>
                <p>Enter student academic information</p>
            </div>

            <button class="close-btn" onclick="closeModal()">×</button>
        </div>

        <form id="result-form" action="results" method="post">

            <label>Student Name</label>
            <input type="text" id="student-name" name="name"
             placeholder="Enter student name" required>

            <label>Roll Number</label>
            <input type="text" id="roll-number" name="roll"
             placeholder="Enter roll number" required>

            <label>Course / Department</label>
            <input type="text" id="course" name="course"
            placeholder="Enter course name" required>

            <label>Total Marks</label>
            <input type="number" id="marks" name="marks"
             placeholder="Enter marks (out of 100)"
               min="0" max="100" required>
            <div class="modal-actions">
                <button type="button" class="cancel-btn"
                    onclick="closeModal()">Cancel</button>

                <button type="submit" class="primary-btn">
                    Save Result
                </button>
            </div>

        </form>

    </div>

</div>


<script src="app.js"></script>

</body>
</html>