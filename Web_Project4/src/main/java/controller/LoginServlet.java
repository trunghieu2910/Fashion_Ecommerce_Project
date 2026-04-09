/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 16/02/2026
 * Description : Xu ly dang nhap nguoi dung (session, remember-me, kiem tra quyen).
 */
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import DAO.SystemLogDAO;
import model.UsersDTO;
import service.AuthService;
import service.RememberMeService;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 *
 * Author : LinhNTP
 * Date  : Feb 3, 2026
 * Desciption : 
 */
@WebServlet(name="LoginServlet", urlPatterns={"/login"})
public class LoginServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(LoginServlet.class.getName());
    private final AuthService authService = new AuthService();
    private final RememberMeService rememberMeService = new RememberMeService();
   
    /** 
     * Handles the HTTP <code>GET</code> method.
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/dispatchcontroller?button=LoginPage");
    } 

    /** 
     * Handles the HTTP <code>POST</code> method.
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        /* xu ly thong tin dang nhap va quan ly session, cookie remember-me */
        String loginKey = request.getParameter("username");
        String password = request.getParameter("password");
        String roleRaw = request.getParameter("role");
        String returnUrl = request.getParameter("returnUrl");

        if (returnUrl != null) {
            request.setAttribute("returnUrl", returnUrl);
        }

        request.setAttribute("oldUser", loginKey);
        request.setAttribute("oldPass", password);

        if (roleRaw == null) {
            request.setAttribute("mess", "Vui lòng chọn role!");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }

        int roleId;
        try {
            roleId = Integer.parseInt(roleRaw);
        } catch (NumberFormatException ex) {
            request.setAttribute("mess", "Vai trò đăng nhập không hợp lệ!");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }
        if (roleId == 2) {
            request.setAttribute("mess", "Vai trò Shop Manager đã bị loại bỏ khỏi hệ thống.");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }
        // Login key (username/email/phone) không tồn tại
        try {
            if (!authService.isLoginKeyExist(loginKey)) {
                request.setAttribute("mess", "Tài khoản không tồn tại!");
                request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
                return;
            }
        } catch (Exception ex) {
            request.setAttribute("mess", "Lỗi kết nối cơ sở dữ liệu khi kiểm tra tài khoản. Vui lòng thử lại.");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }

        Integer userStatus = authService.getUserStatusByLoginKey(loginKey);
        if (userStatus != null && userStatus == 0) {
            request.setAttribute("mess", "Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }

        // Sai mật khẩu
        UsersDTO acc = authService.authenticateByLoginKey(loginKey, password);
        if (acc == null) {
            request.setAttribute("mess", "Sai mật khẩu!");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }

        // Sai role
        if (acc.getRole_id() != roleId) {
            request.setAttribute("mess", "Sai quyền truy cập!");
            request.getRequestDispatcher("/dispatchcontroller?button=LoginPage").forward(request, response);
            return;
        }

        // Thành công
        request.getSession().setAttribute("acc", acc);
        // record login in system logs
        try {
            new SystemLogDAO().insertLog(acc.getId(), "User logged in");
        } catch (Exception e) {
            LOGGER.log(Level.FINE, "Failed to write login log", e);
        }
        // handle remember-me cookie
        String remember = request.getParameter("rememberMe");
        if ("on".equals(remember)) {
            rememberMeService.applyRememberCookies(response, request.getContextPath(), loginKey, password);
        } else {
            rememberMeService.clearRememberCookies(response, request.getContextPath());
        }
        if (acc.getRole_id() == 3 && isSafeReturn(returnUrl)) {
            response.sendRedirect(request.getContextPath() + returnUrl);
        } else if (acc.getRole_id() == 1) {
            response.sendRedirect(request.getContextPath() + "/dispatchcontroller?button=AdminUsers");
        } else if (acc.getRole_id() == 4) {
            // Director - redirect to dashboard to view revenue reports
            response.sendRedirect(request.getContextPath() + "/dispatchcontroller?button=AdminDashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/dispatchcontroller?button=Home");
        }
    }

    private boolean isSafeReturn(String returnUrl) {
        /* kiem tra returnUrl an toan de tranh open redirect */
        if (returnUrl == null || returnUrl.isBlank()) {
            return false;
        }
        if (!returnUrl.startsWith("/")) {
            return false;
        }
        if (returnUrl.startsWith("//") || returnUrl.contains("://")) {
            return false;
        }
        return true;
    }

    /** 
     * Returns a short description of the servlet.
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        /* thong tin ngan ve servlet */
        return "Short description";
    }

}
