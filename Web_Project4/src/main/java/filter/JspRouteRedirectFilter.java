/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 05/04/2026
 * Description : Redirect mem cac URL JSP truc tiep sang route controller tuong ung.
 */
package filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebFilter(filterName = "JspRouteRedirectFilter", urlPatterns = {"/jsp/*"})
public class JspRouteRedirectFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String uri = req.getRequestURI();
        String context = req.getContextPath();
        String jspPath = uri.substring(context.length());
        String query = req.getQueryString();

        // Browser URL does not support wildcard path like /jsp/*.jsp; redirect to a safe route.
        if (jspPath.contains("*")) {
            res.sendRedirect(context + "/home");
            return;
        }

        String target = mapTarget(jspPath);
        if (target != null) {
            String redirectUrl = context + appendQuery(target, query);
            res.sendRedirect(redirectUrl);
            return;
        }

        chain.doFilter(request, response);
    }

    private String mapTarget(String jspPath) {
        switch (jspPath) {
            case "/jsp/login.jsp":
                return "/dispatchcontroller?button=LoginPage";
            case "/jsp/register.jsp":
                return "/dispatchcontroller?button=RegisterPage";
            case "/jsp/conformEmail.jsp":
                return "/dispatchcontroller?button=RegisterEmail";
            case "/jsp/forgot.jsp":
                return "/dispatchcontroller?button=ForgotPage";
            case "/jsp/HomePage.jsp":
                return "/home";
            case "/jsp/ProductList.jsp":
                return "/products";
            case "/jsp/productDetail.jsp":
                return "/product";
            case "/jsp/cart.jsp":
                return "/cart";
            case "/jsp/checkout.jsp":
                return "/checkout";
            case "/jsp/orders.jsp":
                return "/orders";
            case "/jsp/profile.jsp":
                return "/profile";
            case "/jsp/admin_dashboard.jsp":
                return "/admin/dashboard";
            case "/jsp/adminUsers.jsp":
                return "/admin/users";
            case "/jsp/adminProducts.jsp":
                return "/admin/products";
            case "/jsp/admin_orders.jsp":
                return "/admin/orders";
            case "/jsp/adminCategories.jsp":
                return "/admin/categories";
            case "/jsp/systemlogs.jsp":
                return "/admin/systemlogs";
            case "/jsp/chatbot.jsp":
                return "/chatbot";
            case "/jsp/terms.jsp":
                return "/terms";
            case "/jsp/shopping_guide.jsp":
                return "/shopping-guide";
            case "/jsp/shopProducts.jsp":
                return "/admin/products";
            case "/jsp/shopProductFormNew.jsp":
                return "/admin/products?mode=add";
            default:
                return null;
        }
    }

    private String appendQuery(String target, String query) {
        if (query == null || query.isBlank()) {
            return target;
        }
        return target.contains("?") ? target + "&" + query : target + "?" + query;
    }
}
