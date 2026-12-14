package com.sency.controller;

import com.sency.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (ViewHelper.currentUser(req) != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        ViewHelper.consumeFlash(req);
        if ("1".equals(req.getParameter("deleted"))) {
            req.setAttribute("successMessage", "Akun dan seluruh catatan Anda telah dihapus.");
        }
        req.setAttribute("authMode", "login");
        req.getRequestDispatcher("/WEB-INF/views/auth.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        try {
            User user = AppServices.auth().login(username, password);
            if (user == null) {
                req.setAttribute("authMode", "login");
                req.setAttribute("usernameValue", username != null ? username : "");
                req.setAttribute("errorMessage", "Username atau password salah");
                req.getRequestDispatcher("/WEB-INF/views/auth.jsp").forward(req, resp);
                return;
            }
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("currentUser", user);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (Exception e) {
            req.setAttribute("authMode", "login");
            req.setAttribute("usernameValue", username != null ? username : "");
            req.setAttribute("errorMessage", "Terjadi kesalahan koneksi database: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/auth.jsp").forward(req, resp);
        }
    }
}
