/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 18/02/2026
 * Description : Dang xuat: huy session, xoa cookie remember-me va redirect ve trang chu.
 */
package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import service.RememberMeService;

@WebServlet(name = "LogoutServlet", urlPatterns = {"/logout"})
public class LogoutServlet extends HttpServlet {

    private final RememberMeService rememberMeService = new RememberMeService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        /* huy session, xoa cookie remember-me va chuyen huong ve trang chu */
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        rememberMeService.clearRememberCookies(response, request.getContextPath());
        // After logout, redirect to root with a flash message
        response.sendRedirect(request.getContextPath() + "/?msg=logout_success");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        /* xu ly POST nhu GET de dang xuat */
        doGet(request, response);
    }
}
