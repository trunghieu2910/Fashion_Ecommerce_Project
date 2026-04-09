/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 05/04/2026
 * Description : Route controller cho trang chatbot, tranh truy cap truc tiep JSP.
 */
package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.UsersDTO;

@WebServlet(name = "ChatbotPageServlet", urlPatterns = {"/chatbot"})
public class ChatbotPageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        UsersDTO acc = session == null ? null : (UsersDTO) session.getAttribute("acc");

        if (acc == null || (acc.getRole_id() != 1 && acc.getRole_id() != 4)) {
            response.sendRedirect(request.getContextPath() + "/dispatchcontroller?button=LoginPage");
            return;
        }

        request.getRequestDispatcher("/jsp/chatbot.jsp").forward(request, response);
    }
}
