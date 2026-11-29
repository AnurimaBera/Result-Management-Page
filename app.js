// SAMPLE STUDENT DATA
// This version uses browser memory only.
// PostgreSQL connectivity will be added separately.

let students = [];
async function loadStudents() {
    try {
        const response = await fetch("results");

        if (!response.ok) {
            throw new Error("Unable to load student records");
        }

        students = await response.json();

        renderTables();

    } catch (error) {
        console.error("Database Error:", error);
        alert("Unable to load records from database.");
    }
}
// PAGE NAVIGATION

function showPage(pageName) {

    document.querySelectorAll(".page").forEach(page => {
        page.classList.remove("active-page");
    });

    document.querySelectorAll(".nav-link").forEach(link => {
        link.classList.remove("active");
    });

    document.getElementById(pageName + "-page")
        .classList.add("active-page");

    const activeLink = document.querySelector(
        `[data-page="${pageName}"]`
    );

    if (activeLink) {
        activeLink.classList.add("active");
    }

    const titles = {
        dashboard: "Dashboard",
        results: "Student Results",
        students: "Students"
    };

    document.getElementById("page-title").textContent =
        titles[pageName];

    document.querySelector(".breadcrumb").textContent =
        "Home / " + titles[pageName];
}


document.querySelectorAll(".nav-link").forEach(link => {

    link.addEventListener("click", function(event) {

        event.preventDefault();

        showPage(this.dataset.page);

    });

});


// DATE

document.getElementById("current-date").textContent =
    new Date().toLocaleDateString("en-IN", {
        day: "numeric",
        month: "short",
        year: "numeric"
    });


// STATISTICS

function updateStatistics() {

    const total = students.length;

    const passed = students.filter(
        student => student.marks >= 40
    ).length;

    const average = total
        ? students.reduce((sum, student) =>
            sum + student.marks, 0) / total
        : 0;

    const percentage = total
        ? (passed / total) * 100
        : 0;

    document.getElementById("total-students").textContent = total;

    document.getElementById("published-results").textContent = total;

    document.getElementById("pass-percentage").textContent =
        percentage.toFixed(1) + "%";

    document.getElementById("average-score").textContent =
        average.toFixed(1);
}


// CREATE TABLE ROW

function createRow(student, showCourse = true) {

    const status = student.marks >= 40 ? "Pass" : "Fail";

    const percentage = student.marks + "%";

    return `
        <tr>
            <td class="student-name">${escapeHTML(student.name)}</td>
            <td>${escapeHTML(student.roll)}</td>
            ${showCourse ? `<td>${escapeHTML(student.course)}</td>` : ""}
            <td>${student.marks}/100</td>
            ${showCourse ? `<td>${percentage}</td>` : ""}
            <td>
                <span class="status ${status.toLowerCase()}">
                    ${status}
                </span>
            </td>
        </tr>
    `;
}
function createStudentRow(student) {
    const status = student.status || (Number(student.marks) >= 40 ? "Pass" : "Fail");

    return `
        <tr>
            <td class="student-name">${escapeHTML(student.name)}</td>
            <td>${escapeHTML(student.roll)}</td>
            <td>${escapeHTML(student.course)}</td>
            <td>${Number(student.marks)}/100</td>
            <td>
                <span class="status ${status.toLowerCase()}">
                    ${escapeHTML(status)}
                </span>
            </td>
        </tr>
    `;
}


// BASIC HTML ESCAPING

function escapeHTML(value) {
    return String(value).replace(/[&<>"']/g, char => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[char]);
}


// RENDER TABLES

function renderTables() {

    const resultSearch =
        document.getElementById("search-results").value.toLowerCase();

    const studentSearch =
        document.getElementById("search-students").value.toLowerCase();

    const filteredResults = students.filter(student =>
        student.name.toLowerCase().includes(resultSearch) ||
        student.roll.toLowerCase().includes(resultSearch)
    );

    const filteredStudents = students.filter(student =>
        student.name.toLowerCase().includes(studentSearch) ||
        student.roll.toLowerCase().includes(studentSearch)
    );

    document.getElementById("results-table").innerHTML =
        filteredResults.length
            ? filteredResults.map(student => createRow(student)).join("")
            : `<tr><td colspan="6" class="empty-message">No results found</td></tr>`;

   document.getElementById("students-table").innerHTML =
    filteredStudents.length
        ? filteredStudents.map(student => `
            <tr>
                <td>${escapeHTML(student.name)}</td>
                <td>${escapeHTML(student.roll)}</td>
                <td>${escapeHTML(student.course)}</td>
                <td>${Number(student.marks)}/100</td>
                <td>
                    <span class="status ${Number(student.marks) >= 40 ? "pass" : "fail"}">
                        ${Number(student.marks) >= 40 ? "Pass" : "Fail"}
                    </span>
                </td>
            </tr>
        `).join("")
        : `<tr><td colspan="5">No students found</td></tr>`;

    document.getElementById("dashboard-table").innerHTML =
        students.slice(0, 5).length
            ? students.slice(0, 5).map(student =>
                createRow(student)).join("")
            : `<tr><td colspan="6" class="empty-message">No results available</td></tr>`;

    updateStatistics();
}


// OPEN AND CLOSE MODAL

function openModal() {
    document.getElementById("result-modal").classList.add("show");
}

function closeModal() {
    document.getElementById("result-modal").classList.remove("show");
}


// ADD RESULT

document.getElementById("result-form").addEventListener("submit", async function(event) {
    event.preventDefault();

    const data = new URLSearchParams({
        name: document.getElementById("student-name").value,
        roll: document.getElementById("roll-number").value,
        course: document.getElementById("course").value,
        marks: document.getElementById("marks").value
    });

    try {
        const response = await fetch("results", {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded"
            },
            body: data
        });

        if (!response.ok) {
            throw new Error("Unable to save result");
        }

        alert("Result saved successfully!");

        this.reset();
        await loadStudents();

    } catch (error) {
        console.error(error);
        alert("Error saving result. Please check the database.");
    }
});


// EXPORT CSV

function exportCSV() {

    const headings = [
        "Student Name",
        "Roll Number",
        "Course",
        "Marks",
        "Percentage",
        "Status"
    ];

    const rows = students.map(student => [
        student.name,
        student.roll,
        student.course,
        student.marks,
        student.marks + "%",
        student.marks >= 40 ? "Pass" : "Fail"
    ]);

    const csv = [headings, ...rows]
        .map(row =>
            row.map(value =>
                '"' + String(value).replace(/"/g, '""') + '"'
            ).join(",")
        )
        .join("\n");

    const blob = new Blob(
        ["\uFEFF" + csv],
        { type: "text/csv;charset=utf-8;" }
    );

    const link = document.createElement("a");

    link.href = URL.createObjectURL(blob);

    link.download = "Student_Results.csv";

    link.click();

    URL.revokeObjectURL(link.href);
}


// INITIALIZE WEBSITE

loadStudents();