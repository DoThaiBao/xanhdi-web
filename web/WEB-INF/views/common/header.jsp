<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${sessionScope.currentUser}" />
<c:set var="isStaff" value="${u != null && (u.role == 'ADMIN' || u.role == 'OPERATOR' || u.role == 'SUPPORT')}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${not empty pageTitle ? pageTitle : 'XanhDi - Thuê xe & Đặt xe toàn quốc'}" /></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/remixicon@4.2.0/fonts/remixicon.css" rel="stylesheet">
    <link href="<%= request.getContextPath() %>/assets/css/style.css?v=6" rel="stylesheet">
</head>
<body class="d-flex flex-column min-vh-100">

<nav class="navbar navbar-expand-lg bg-white border-bottom sticky-top py-2" style="border-color: var(--border-soft) !important;">
    <div class="container">
        <c:choose>
            <c:when test="${u != null && u.role == 'SUPPORT'}">
                <a class="navbar-brand brand-mark" href="${ctx}/support/desk">
                    <span class="brand-dot"><i class="ri-customer-service-2-line"></i></span>
                    XanhDi <span class="badge bg-success-subtle text-success ms-1" style="font-size: 0.7rem;">CSKH</span>
                </a>
            </c:when>
            <c:when test="${u != null && u.role == 'OPERATOR'}">
                <a class="navbar-brand brand-mark" href="${ctx}/operator/dashboard">
                    <span class="brand-dot"><i class="ri-dashboard-3-line"></i></span>
                    XanhDi <span class="badge bg-success-subtle text-success ms-1" style="font-size: 0.7rem;">Vận hành</span>
                </a>
            </c:when>
            <c:when test="${u != null && u.role == 'ADMIN'}">
                <a class="navbar-brand brand-mark" href="${ctx}/admin/dashboard">
                    <span class="brand-dot"><i class="ri-vip-crown-2-line"></i></span>
                    XanhDi <span class="badge bg-dark text-white ms-1" style="font-size: 0.7rem;">Super Admin</span>
                </a>
            </c:when>
            <c:when test="${u != null && u.role == 'OWNER'}">
                <a class="navbar-brand brand-mark" href="${ctx}/owner/dashboard">
                    <span class="brand-dot"><i class="ri-key-2-line"></i></span>
                    XanhDi <span class="badge bg-success-subtle text-success ms-1" style="font-size: 0.7rem;">Chủ xe</span>
                </a>
            </c:when>
            <c:otherwise>
                <a class="navbar-brand brand-mark" href="<%= request.getContextPath() %>/home">
                    <span class="brand-dot"><i class="ri-charging-pile-2-line"></i></span>
                    XanhDi
                </a>
            </c:otherwise>
        </c:choose>

        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
            <i class="ri-menu-line fs-4"></i>
        </button>

        <div class="collapse navbar-collapse" id="mainNav">
            <!-- MENU GIỮA -->
            <ul class="navbar-nav mx-auto gap-lg-3 small fw-semibold">
                <c:choose>
                    <c:when test="${isStaff}">
                        <c:if test="${u.role == 'ADMIN'}">
                            <li class="nav-item"><a class="nav-link" href="${ctx}/admin/dashboard"><i class="ri-vip-crown-2-line me-1"></i>Hệ thống &amp; Tài khoản</a></li>
                            <li class="nav-item"><a class="nav-link" href="${ctx}/operator/dashboard"><i class="ri-dashboard-3-line me-1"></i>Vận hành &amp; Voucher</a></li>
                            <li class="nav-item"><a class="nav-link" href="${ctx}/support/desk?scope=all"><i class="ri-customer-service-2-line me-1"></i>Giám sát CSKH</a></li>
                        </c:if>
                        <c:if test="${u.role == 'OPERATOR'}">
                            <li class="nav-item"><a class="nav-link" href="${ctx}/operator/dashboard"><i class="ri-dashboard-3-line me-1"></i>Bảng điều hành, Voucher &amp; Duyệt GPLX</a></li>
                        </c:if>
                        <c:if test="${u.role == 'SUPPORT'}">
                            <li class="nav-item"><a class="nav-link" href="${ctx}/support/desk"><i class="ri-chat-3-line me-1"></i>Bàn Hỗ trợ &amp; Chat trực tuyến</a></li>
                            <li class="nav-item"><a class="nav-link" href="${ctx}/support/desk#kpiSection"><i class="ri-bar-chart-box-line me-1"></i>Thống kê &amp; KPI cá nhân</a></li>
                        </c:if>
                    </c:when>
                    <c:when test="${u != null && u.role == 'OWNER'}">
                        <li class="nav-item">
                            <a class="nav-link" href="${ctx}/owner/dashboard#statsSection">
                                <i class="ri-bar-chart-2-line me-1"></i>Thống kê
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${ctx}/owner/dashboard#ordersSection">
                                <i class="ri-file-list-3-line me-1"></i>Đơn thuê
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${ctx}/owner/dashboard#carsSection">
                                <i class="ri-car-line me-1"></i>Xe của tôi
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${ctx}/wallet">
                                <i class="ri-wallet-3-line me-1"></i>Ví doanh thu
                            </a>
                        </li>
                    </c:when>
                    <c:when test="${u != null && u.role == 'DRIVER'}">
                        <%-- Ẩn 4 mục ở giữa cho Tài xế --%>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item"><a class="nav-link" href="${ctx}/cars">Thuê xe tự lái</a></li>
                        <li class="nav-item"><a class="nav-link" href="${ctx}/ride/book">Đặt xe có tài</a></li>
                        <li class="nav-item"><a class="nav-link" href="${ctx}/cars?fuel=ELECTRIC">Xe điện EV</a></li>
                        <li class="nav-item"><a class="nav-link" href="${ctx}/guide">Chính sách</a></li>
                    </c:otherwise>
                </c:choose>
            </ul>

            <!-- CỤM BÊN PHẢI -->
            <div class="d-flex align-items-center gap-2">
                <c:choose>
                    <c:when test="${u == null}">
                        <a href="${ctx}/login" class="btn btn-eco-outline btn-sm px-3">Đăng nhập</a>
                        <a href="${ctx}/register" class="btn btn-eco btn-sm px-3">Đăng ký</a>
                    </c:when>
                    <c:otherwise>
                        <c:if test="${!isStaff}">
                            <a href="${ctx}/wallet" class="wallet-nav-pill text-decoration-none d-inline-flex align-items-center gap-1 px-2 py-1 rounded-pill small fw-bold text-success bg-success-subtle">
                                <i class="ri-wallet-3-fill"></i>
                                <span><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</span>
                            </a>
                        </c:if>

                        <!-- CHUÔNG THÔNG BÁO -->
                        <div class="dropdown">
                            <button class="btn btn-light btn-sm rounded-circle position-relative" type="button" data-bs-toggle="dropdown" style="width: 36px; height: 36px;">
                                <i class="ri-notification-3-line"></i>
                                <c:if test="${unreadCount != null && unreadCount > 0}">
                                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size: 0.65rem;">
                                        ${unreadCount}
                                    </span>
                                </c:if>
                            </button>
                            <div class="dropdown-menu dropdown-menu-end shadow-lg border-0 rounded-4 p-0" style="width: 320px; max-height: 380px; overflow-y: auto;">
                                <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
                                    <strong class="small">Thông báo</strong>
                                    <form action="${ctx}/notifications" method="post" class="m-0">
                                        <button type="submit" class="btn btn-link btn-sm p-0 text-success text-decoration-none" style="font-size: 0.75rem;">Đánh dấu đã đọc</button>
                                    </form>
                                </div>
                                <c:choose>
                                    <c:when test="${empty notifications}">
                                        <div class="p-4 text-center small text-secondary">Chưa có thông báo mới.</div>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="n" items="${notifications}">
                                            <a href="${ctx}${n.targetUrl}" class="dropdown-item py-2 px-3 border-bottom text-wrap small ${!n.read ? 'bg-success-subtle bg-opacity-10' : ''}">
                                                <div class="fw-semibold text-dark"><c:out value="${n.title}" /></div>
                                                <div class="text-secondary" style="font-size: 0.76rem;"><c:out value="${n.message}" /></div>
                                                <div class="text-muted mt-1" style="font-size: 0.7rem;">${n.createdAt}</div>
                                            </a>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <!-- MENU TÀI KHOẢN -->
                        <div class="dropdown">
                            <button class="btn btn-outline-secondary btn-sm rounded-pill px-3 dropdown-toggle d-flex align-items-center gap-1" type="button" data-bs-toggle="dropdown">
                                <i class="ri-user-line"></i>
                                <span><c:out value="${u.fullName}" /></span>
                                <c:if test="${not empty u.staffCode}">
                                    <span class="badge bg-dark-subtle text-dark ms-1">${u.staffCode}</span>
                                </c:if>
                            </button>
                            <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 rounded-3 small">
                                <c:if test="${u.role == 'CUSTOMER'}">
                                    <li><a class="dropdown-item" href="${ctx}/customer/profile"><i class="ri-id-card-line me-2"></i>Hồ sơ &amp; GPLX</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/customer/rentals"><i class="ri-car-line me-2"></i>Đơn thuê tự lái</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/customer/rides"><i class="ri-taxi-line me-2"></i>Chuyến xe có tài</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/wallet"><i class="ri-wallet-3-line me-2"></i>Ví điện tử</a></li>
                                </c:if>
                                <c:if test="${u.role == 'DRIVER'}">
                                    <li><a class="dropdown-item" href="${ctx}/driver/waiting-rides"><i class="ri-steering-2-line me-2"></i>Kênh Tài xế</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/wallet"><i class="ri-wallet-3-line me-2"></i>Ví thu nhập</a></li>
                                </c:if>
                                <c:if test="${u.role == 'OWNER'}">
                                    <li><a class="dropdown-item" href="${ctx}/owner/dashboard"><i class="ri-key-2-line me-2"></i>Kênh Chủ xe</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/wallet"><i class="ri-wallet-3-line me-2"></i>Ví doanh thu</a></li>
                                </c:if>
                                <c:if test="${u.role == 'OPERATOR'}">
                                    <li><a class="dropdown-item" href="${ctx}/operator/dashboard"><i class="ri-dashboard-3-line me-2"></i>Trang Vận hành</a></li>
                                </c:if>
                                <c:if test="${u.role == 'ADMIN'}">
                                    <li><a class="dropdown-item" href="${ctx}/admin/dashboard"><i class="ri-vip-crown-2-line me-2"></i>Trang Super Admin</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/operator/dashboard"><i class="ri-dashboard-3-line me-2"></i>Trang Vận hành</a></li>
                                    <li><a class="dropdown-item" href="${ctx}/support/desk?scope=all"><i class="ri-customer-service-2-line me-2"></i>Bàn CSKH</a></li>
                                </c:if>
                                <c:if test="${u.role == 'SUPPORT'}">
                                    <li><a class="dropdown-item" href="${ctx}/support/desk"><i class="ri-customer-service-2-line me-2"></i>Bàn Hỗ trợ CSKH</a></li>
                                </c:if>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item text-danger" href="${ctx}/logout"><i class="ri-logout-box-r-line me-2"></i>Đăng xuất</a></li>
                            </ul>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</nav>