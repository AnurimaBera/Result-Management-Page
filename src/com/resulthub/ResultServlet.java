package com.resulthub;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/results")
public class ResultServlet extends HttpServlet {

    // GET: Retrieve results from PostgreSQL
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String sql = """
            SELECT s.student_name, s.roll_number,
                   s.course, r.marks, r.total_marks, r.status
            FROM students s
            JOIN results r ON s.student_id = r.student_id
            ORDER BY r.result_id DESC
        """;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery();
             PrintWriter out = response.getWriter()) {

            out.print("[");

            boolean first = true;

            while (rs.next()) {

                if (!first) {
                    out.print(",");
                }

                first = false;

                out.print("{");
                out.print("\"name\":\"" + escape(rs.getString("student_name")) + "\",");
                out.print("\"roll\":\"" + escape(rs.getString("roll_number")) + "\",");
                out.print("\"course\":\"" + escape(rs.getString("course")) + "\",");
                out.print("\"marks\":" + rs.getInt("marks") + ",");
                out.print("\"totalMarks\":" + rs.getInt("total_marks") + ",");
                out.print("\"status\":\"" + escape(rs.getString("status")) + "\"");
                out.print("}");
            }

            out.print("]");

        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write(
                "{\"error\":\"" + escape(e.getMessage()) + "\"}"
            );
        }
    }


    // POST: Save student and result
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String roll = request.getParameter("roll");
        String course = request.getParameter("course");

        int marks;

        try {
            marks = Integer.parseInt(request.getParameter("marks"));

            if (name == null || name.isBlank()
                    || roll == null || roll.isBlank()
                    || course == null || course.isBlank()
                    || marks < 0 || marks > 100) {

                throw new IllegalArgumentException("Invalid student information.");
            }

        } catch (Exception e) {
            response.sendError(400, "Please enter valid student information.");
            return;
        }

        String status = marks >= 40 ? "Pass" : "Fail";

        String studentSQL = """
            INSERT INTO students (roll_number, student_name, course)
            VALUES (?, ?, ?)
            ON CONFLICT (roll_number)
            DO UPDATE SET
                student_name = EXCLUDED.student_name,
                course = EXCLUDED.course
            RETURNING student_id
        """;

        String resultSQL = """
            INSERT INTO results
            (student_id, subject, marks, total_marks, grade, status)
            VALUES (?, ?, ?, 100, ?, ?)
        """;

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false);

            try {
                int studentId;

                try (PreparedStatement ps =
                         con.prepareStatement(studentSQL)) {

                    ps.setString(1, roll);
                    ps.setString(2, name);
                    ps.setString(3, course);

                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        studentId = rs.getInt("student_id");
                    }
                }

                String grade = marks >= 80 ? "A"
                             : marks >= 60 ? "B"
                             : marks >= 40 ? "C" : "F";

                try (PreparedStatement ps =
                         con.prepareStatement(resultSQL)) {

                    ps.setInt(1, studentId);
                    ps.setString(2, "Overall");
                    ps.setInt(3, marks);
                    ps.setString(4, grade);
                    ps.setString(5, status);

                    ps.executeUpdate();
                }

                con.commit();

                response.setContentType("application/json");
                response.getWriter().write(
                    "{\"message\":\"Result saved successfully!\"}"
                );

            } catch (SQLException e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }

        } catch (SQLException e) {

            response.setStatus(500);
            response.setContentType("application/json");

            response.getWriter().write(
                "{\"error\":\"" + escape(e.getMessage()) + "\"}"
            );
        }
    }


    // Escape special characters for JSON
    private String escape(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("\\", "\\\\")
                    .replace("\"", "\\\"")
                    .replace("\n", "\\n")
                    .replace("\r", "\\r");
    }
}