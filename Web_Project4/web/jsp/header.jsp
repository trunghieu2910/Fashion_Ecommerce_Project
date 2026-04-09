<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN" scope="session"/>
<c:set var="acc" value="${sessionScope.acc}" />
<c:set var="roleId" value="${acc != null ? acc.role_id : null}" />
<c:set var="displayName" value="${acc != null and not empty acc.full_name ? acc.full_name : (acc != null ? acc.username : '')}" />
<c:set var="cartCount" value="${empty requestScope.cartCount ? 0 : requestScope.cartCount}" />
<header class="header">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fashionStyle.css?v=202060307b">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/header.css?v=202603070b">

    <div class="header-left">
        <a href="${pageContext.request.contextPath}/" class="logo">FASHION</a>
        <ul class="nav-menu">
            <c:if test="${roleId != null and roleId == 3}">
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/orders" class="nav-link">Đơn Hàng</a>
            </li>
            </c:if>
            <c:if test="${roleId != null and roleId == 4}">
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dispatchcontroller?button=AdminDashboard" class="nav-link">Báo cáo doanh thu</a>
            </li>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dispatchcontroller?button=AdminProducts" class="nav-link">Quản lý sản phẩm</a>
            </li>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/admin/orders" class="nav-link">Duyệt đơn hàng</a>
            </li>
            </c:if>
            <c:if test="${roleId != null and roleId == 1}">
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/dispatchcontroller?button=AdminUsers" class="nav-link">Quản lý user</a>
            </li>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/admin/systemlogs" class="nav-link">Lịch sử hệ thống</a>
            </li>
            </c:if>
            <li class="nav-item">
                <a class="nav-link">
                    Danh mục <i class="fa-solid fa-chevron-down" ></i>
                </a>
                <ul class="sub-menu">
                    <c:choose>
                        <c:when test="${not empty categories}">
                            <c:forEach items="${categories}" var="parent">
                                <c:if test="${empty parent.parentId}">
                                    <c:url var="parentUrl" value="/dispatchcontroller">
                                        <c:param name="button" value="ProductList"/>
                                        <c:param name="catName" value="${parent.name}"/>
                                    </c:url>
                                    <li class="has-child">
                                        <a href="${parentUrl}">
                                            ${parent.name}
                                            <i class="fa-solid fa-chevron-right arrow-right"></i>
                                        </a>
                                        <ul class="sub-menu-level2">
                                            <c:forEach items="${categories}" var="child">
                                                <c:if test="${child.parentId == parent.id}">
                                                    <c:url var="childUrl" value="/dispatchcontroller">
                                                        <c:param name="button" value="ProductList"/>
                                                        <c:param name="catName" value="${child.name}"/>
                                                    </c:url>
                                                    <li><a href="${childUrl}">${child.name}</a></li>
                                                </c:if>
                                            </c:forEach>
                                        </ul>
                                    </li>
                                </c:if>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <li><a href="${pageContext.request.contextPath}/dispatchcontroller?button=ProductList">Xem sản phẩm</a></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </li>
        </ul>
    </div>

    <div class="header-center">
        <form action="${pageContext.request.contextPath}/dispatchcontroller" class="search-box-large">
            <input type="text" name="q" placeholder="Tìm theo tên sản phẩm, category (vd: quần nam)...">
            <button class="search-btn-large" type="submit" name="button" value="ProductList">
                <i class="fa-solid fa-magnifying-glass"></i>
            </button>
        </form>
    </div>

    <div class="header-right">
        <c:if test="${acc != null}">
        <span class="header-user">Xin chào, <c:out value="${displayName}" /></span>
        <c:if test="${roleId != null and (roleId == 1 or roleId == 4)}">
        <a href="${pageContext.request.contextPath}/chatbot" class="icon-btn" title="AI Trợ lý" style="color: #667eea; font-weight: bold;">
            <i class="fas fa-robot"></i>
        </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/dispatchcontroller?button=Profile" class="icon-btn" title="Tai khoan">
            <i class="fa-regular fa-user"></i>
        </a>
        <a href="${pageContext.request.contextPath}/dispatchcontroller?button=Logout" class="icon-btn" title="Dang xuat">
            <i class="fa-solid fa-right-from-bracket"></i>
        </a>
        </c:if>
        <c:if test="${acc == null}">
        <a href="${pageContext.request.contextPath}/dispatchcontroller?button=LoginPage" class="icon-btn" title="Dang nhap">
            <i class="fa-regular fa-user"></i>
        </a>
        <a href="${pageContext.request.contextPath}/dispatchcontroller?button=RegisterEmail" class="nav-pill">Đăng ký</a>
        </c:if>
        <c:if test="${roleId == null or roleId == 3}">
        <a href="${pageContext.request.contextPath}/cart" class="icon-btn" title="Gio hang">
            <i class="fa-solid fa-bag-shopping"></i>
            <span class="cart-badge"><c:out value="${cartCount}" /></span>
        </a>
        </c:if>
    </div>
</header>