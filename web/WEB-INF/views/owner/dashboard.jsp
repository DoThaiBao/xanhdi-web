<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="currentTab" value="${not empty activeTab ? activeTab : 'overview'}" />
<c:set var="currentPeriod" value="${not empty activePeriod ? activePeriod : 'month'}" />
<c:set var="pageTitle" value="Kênh Chủ xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<%-- Đếm nhanh số liệu đơn hàng --%>
<c:set var="totalOrderCount" value="0" />
<c:set var="pendingOrderCount" value="0" />
<c:set var="confirmedOrderCount" value="0" />
<c:set var="inProgressOrderCount" value="0" />
<c:set var="completedOrderCount" value="0" />
<c:set var="cancelledOrderCount" value="0" />
<c:set var="totalOwnerNet" value="0" />

<c:forEach var="ord" items="${ownerOrders}">
    <c:set var="totalOrderCount" value="${totalOrderCount + 1}" />
    <c:choose>
        <c:when test="${ord.status == 'PENDING_OWNER'}">
            <c:set var="pendingOrderCount" value="${pendingOrderCount + 1}" />
        </c:when>
        <c:when test="${ord.status == 'CONFIRMED' or ord.status == 'AWAITING_DEPOSIT'}">
            <c:set var="confirmedOrderCount" value="${confirmedOrderCount + 1}" />
            <c:set var="totalOwnerNet" value="${totalOwnerNet + ord.ownerNetAmount}" />
        </c:when>
        <c:when test="${ord.status == 'IN_PROGRESS'}">
            <c:set var="inProgressOrderCount" value="${inProgressOrderCount + 1}" />
            <c:set var="totalOwnerNet" value="${totalOwnerNet + ord.ownerNetAmount}" />
        </c:when>
        <c:when test="${ord.status == 'COMPLETED'}">
            <c:set var="completedOrderCount" value="${completedOrderCount + 1}" />
            <c:set var="totalOwnerNet" value="${totalOwnerNet + ord.ownerNetAmount}" />
        </c:when>
        <c:otherwise>
            <c:set var="cancelledOrderCount" value="${cancelledOrderCount + 1}" />
        </c:otherwise>
    </c:choose>
</c:forEach>

<%-- Đếm nhanh xe đang lên sàn / tạm ẩn --%>
<c:set var="onlineCarCount" value="0" />
<c:set var="pausedCarCount" value="0" />
<c:forEach var="carItem" items="${ownerCars}">
    <c:choose>
        <c:when test="${carItem.status == 'PAUSED' or carItem.status == 'INACTIVE'}">
            <c:set var="pausedCarCount" value="${pausedCarCount + 1}" />
        </c:when>
        <c:otherwise>
            <c:set var="onlineCarCount" value="${onlineCarCount + 1}" />
        </c:otherwise>
    </c:choose>
</c:forEach>

<style>
    .owner-hero {
        background: linear-gradient(135deg, #ecfdf5 0%, #f0fdf4 55%, #ffffff 100%);
        border: 1px solid #bbf7d0;
    }
    .owner-subnav {
        background: #ffffff;
        border: 1px solid #e2e8f0;
        border-radius: 16px;
        padding: 6px;
    }
    .owner-subnav .nav-link {
        color: #475569;
        font-weight: 600;
        font-size: 0.9rem;
        border-radius: 12px;
        padding: 0.55rem 1rem;
        transition: all 0.16s ease;
    }
    .owner-subnav .nav-link:hover {
        background: #f1f5f9;
        color: #0f291e;
    }
    .owner-subnav .nav-link.active {
        background: var(--eco-primary, #16a34a);
        color: #ffffff;
    }
    .owner-kpi-card {
        transition: transform 0.16s ease, box-shadow 0.16s ease;
    }
    .owner-kpi-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 0.5rem 1.25rem rgba(15, 41, 30, 0.08) !important;
    }
    .owner-kpi-icon {
        width: 44px;
        height: 44px;
        border-radius: 12px;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        font-size: 1.25rem;
    }
    .approval-card {
        border-left: 4px solid #f59e0b !important;
        background-color: #fffdf7;
    }
    .owner-filter-btn.active {
        background-color: var(--eco-primary, #16a34a);
        color: #ffffff;
        border-color: var(--eco-primary, #16a34a);
    }
    .owner-car-thumb {
        width: 100%;
        height: 160px;
        object-fit: cover;
        border-radius: 12px;
        background: #f1f5f9;
    }
    .owner-car-paused {
        opacity: 0.78;
        background: #f8fafc !important;
    }
    .owner-car-paused .owner-car-thumb {
        filter: grayscale(70%);
    }
    .chart-box {
        position: relative;
        height: 300px;
        width: 100%;
    }
</style>

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- BANNER ĐẦU TRANG -->
    <div class="owner-hero rounded-4 p-4 mb-4 shadow-sm">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <div class="d-flex flex-wrap gap-2 mb-2">
                    <span class="eco-pill"><i class="ri-key-2-fill text-success"></i> Kênh Chủ xe XanhDi</span>
                    <c:if test="${pendingOrderCount > 0}">
                        <span class="badge bg-warning-subtle text-warning-emphasis px-3 py-2 rounded-pill">
                            <i class="ri-notification-3-fill me-1"></i>${pendingOrderCount} đơn chờ phê duyệt
                        </span>
                    </c:if>
                </div>
                <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                    Xin chào, <c:out value="${sessionScope.currentUser.fullName}" />
                </h1>
                <p class="text-secondary small mb-0">
                    Quản trị tập trung: phê duyệt đơn thuê, báo cáo kế toán doanh thu và kiểm soát đội xe lên sàn.
                </p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm px-3 py-2 fw-semibold">
                    <i class="ri-wallet-3-line me-1"></i>Ví:
                    <fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ
                </a>
                <button type="button" class="btn btn-eco btn-sm px-3 py-2 fw-semibold" data-bs-toggle="modal" data-bs-target="#addCarModal">
                    <i class="ri-add-circle-line me-1"></i>Đăng xe mới
                </button>
            </div>
        </div>
    </div>

    <!-- THANH CHUYỂN TAB NGHIỆP VỤ -->
    <ul class="nav owner-subnav mb-4 gap-1 flex-wrap shadow-sm">
        <li class="nav-item">
            <a class="nav-link ${currentTab == 'overview' ? 'active' : ''}" href="${ctx}/owner/dashboard">
                <i class="ri-shield-check-line me-1"></i>Tổng quan &amp; Phê duyệt
                <c:if test="${pendingOrderCount > 0}">
                    <span class="badge bg-warning text-dark ms-1">${pendingOrderCount}</span>
                </c:if>
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link ${currentTab == 'stats' ? 'active' : ''}" href="${ctx}/owner/dashboard?tab=stats">
                <i class="ri-pie-chart-2-line me-1"></i>Thống kê kế toán
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link ${currentTab == 'orders' ? 'active' : ''}" href="${ctx}/owner/dashboard?tab=orders">
                <i class="ri-file-list-3-line me-1"></i>Đơn thuê (${totalOrderCount})
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link ${currentTab == 'cars' ? 'active' : ''}" href="${ctx}/owner/dashboard?tab=cars">
                <i class="ri-car-line me-1"></i>Xe của tôi (${ownerCars.size()})
            </a>
        </li>
    </ul>

    <!-- THÔNG BÁO HỆ THỐNG -->
    <c:if test="${param.carAdded == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã đăng ký xe mới vào cơ sở dữ liệu thành công!
        </div>
    </c:if>
    <c:if test="${param.carStatusUpdated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật trạng thái lên sàn / tạm ẩn của xe thành công!
        </div>
    </c:if>
    <c:if test="${param.carError == 'duplicate'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4">
            <i class="ri-error-warning-fill me-1"></i>Biển số xe này đã tồn tại trong cơ sở dữ liệu.
        </div>
    </c:if>
    <c:if test="${param.carError == 'invalid' or param.carError == 'db'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4">
            <i class="ri-error-warning-fill me-1"></i>Không thể xử lý dữ liệu xe. Vui lòng kiểm tra lại thông tin.
        </div>
    </c:if>
    <c:if test="${param.updated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật trạng thái đơn thuê và gửi thông báo cho khách hàng!
        </div>
    </c:if>
    <c:if test="${param.pending == '1'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4">
            <i class="ri-lock-2-line me-1"></i>Hồ sơ chủ xe đang chờ thẩm định trước khi duyệt đơn.
        </div>
    </c:if>

    <!-- =================================================================== -->
    <!-- TAB 1: TỔNG QUAN (KHÔNG HIỂN THỊ XE - CHỈ TÓM TẮT & PHÊ DUYỆT ĐƠN) -->
    <!-- =================================================================== -->
    <c:if test="${currentTab == 'overview'}">
        <section class="mb-4">
            <div class="row g-3">
                <div class="col-sm-6 col-xl-3">
                    <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="small text-secondary">Đơn cần phê duyệt</div>
                                <div class="fs-3 fw-bold text-warning-emphasis mt-1">${pendingOrderCount}</div>
                            </div>
                            <span class="owner-kpi-icon bg-warning-subtle text-warning-emphasis"><i class="ri-hourglass-line"></i></span>
                        </div>
                        <div class="small text-secondary mt-2">Cần phản hồi sớm cho khách thuê</div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="small text-secondary">Chờ giao / Đang thuê</div>
                                <div class="fs-3 fw-bold text-primary mt-1">${confirmedOrderCount} / ${inProgressOrderCount}</div>
                            </div>
                            <span class="owner-kpi-icon bg-primary-subtle text-primary"><i class="ri-steering-2-line"></i></span>
                        </div>
                        <div class="small text-secondary mt-2">Đơn đang vận hành thực tế</div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="small text-secondary">Đơn đã hoàn tất</div>
                                <div class="fs-3 fw-bold text-dark mt-1">${completedOrderCount} <span class="fs-6 text-secondary fw-normal">/ ${totalOrderCount}</span></div>
                            </div>
                            <span class="owner-kpi-icon bg-info-subtle text-info-emphasis"><i class="ri-checkbox-multiple-line"></i></span>
                        </div>
                        <div class="small text-secondary mt-2">Tổng chuyến đã bàn giao xong</div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="small text-secondary">Thực nhận đối soát</div>
                                <div class="fs-4 fw-bold text-success mt-1">
                                    <fmt:formatNumber value="${totalOwnerNet}" type="number" groupingUsed="true" />đ
                                </div>
                            </div>
                            <span class="owner-kpi-icon bg-success-subtle text-success"><i class="ri-money-dollar-circle-line"></i></span>
                        </div>
                        <div class="small text-secondary mt-2">
                            <a href="${ctx}/owner/dashboard?tab=stats" class="text-success text-decoration-none fw-semibold">Xem báo cáo kế toán →</a>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- KHU PHÊ DUYỆT ĐƠN -->
        <section class="bg-white border rounded-4 p-4 shadow-sm mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                        <i class="ri-shield-check-line text-warning me-1"></i>Đơn thuê cần phê duyệt (${pendingOrderCount})
                    </h5>
                    <div class="small text-secondary">Duyệt hoặc từ chối ngay các yêu cầu đặt xe mới của khách hàng.</div>
                </div>
                <a href="${ctx}/owner/dashboard?tab=orders" class="btn btn-outline-secondary btn-sm">Xem tất cả đơn thuê →</a>
            </div>

            <c:choose>
                <c:when test="${pendingOrderCount == 0}">
                    <div class="p-4 rounded-3 bg-light text-center small text-secondary">
                        <i class="ri-checkbox-circle-line text-success fs-3 d-block mb-1"></i>
                        Tất cả đơn thuê đã được xử lý. Hiện không có đơn nào chờ phê duyệt.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="o" items="${ownerOrders}">
                            <c:if test="${o.status == 'PENDING_OWNER'}">
                                <div class="border rounded-3 p-3 approval-card">
                                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                                        <div class="small">
                                            <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                                <span class="fw-bold text-dark fs-6">#<c:out value="${o.orderCode}" /></span>
                                                <span class="badge bg-warning-subtle text-warning-emphasis">Chờ duyệt</span>
                                                <span class="fw-semibold text-dark"><c:out value="${o.carName}" /></span>
                                                <span class="badge bg-white text-dark border"><c:out value="${o.licensePlate}" /></span>
                                            </div>
                                            <div class="text-secondary">
                                                Khách thuê: <strong class="text-dark"><c:out value="${o.customerName}" /></strong> (<c:out value="${o.customerPhone}" />)
                                                <span class="mx-2">|</span>
                                                Lịch: <c:out value="${o.startTimeFormatted}" /> → <c:out value="${o.endTimeFormatted}" /> (${o.rentalDays} ngày)
                                            </div>
                                            <div class="mt-1">
                                                Tổng đơn: <strong class="text-dark"><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true" />đ</strong>
                                                <span class="mx-2 text-secondary">•</span>
                                                Thực nhận: <strong class="text-success"><fmt:formatNumber value="${o.ownerNetAmount}" type="number" groupingUsed="true" />đ</strong>
                                            </div>
                                        </div>
                                        <div class="d-flex gap-2">
                                            <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                <input type="hidden" name="action" value="approve">
                                                <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                <button type="submit" class="btn btn-eco btn-sm px-3 fw-semibold">
                                                    <i class="ri-check-line me-1"></i>Phê duyệt
                                                </button>
                                            </form>
                                            <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                <input type="hidden" name="action" value="reject">
                                                <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                <button type="submit" class="btn btn-outline-danger btn-sm px-3 fw-semibold">
                                                    <i class="ri-close-line me-1"></i>Từ chối
                                                </button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </c:if>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <!-- TÓM TẮT NHANH ĐƠN CẦN BÀN GIAO / ĐANG CHẠY -->
        <section class="bg-white border rounded-4 p-4 shadow-sm">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h6 class="fw-bold mb-0"><i class="ri-steering-2-line text-primary me-1"></i>Đơn sắp giao &amp; Đang chạy</h6>
                <a href="${ctx}/owner/dashboard?tab=orders" class="small text-success text-decoration-none fw-semibold">Quản lý chi tiết →</a>
            </div>
            <c:choose>
                <c:when test="${confirmedOrderCount == 0 and inProgressOrderCount == 0}">
                    <div class="text-secondary small text-center py-3">Chưa có đơn nào đang chờ giao hoặc đang chạy.</div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-sm table-hover align-middle small mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Mã đơn</th>
                                    <th>Khách thuê</th>
                                    <th>Thời gian</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác nhanh</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="o" items="${ownerOrders}">
                                    <c:if test="${o.status == 'CONFIRMED' or o.status == 'IN_PROGRESS'}">
                                        <tr>
                                            <td class="fw-bold">#<c:out value="${o.orderCode}" /></td>
                                            <td><c:out value="${o.customerName}" /> • <span class="text-secondary"><c:out value="${o.customerPhone}" /></span></td>
                                            <td class="text-secondary"><c:out value="${o.startTimeFormatted}" /> → <c:out value="${o.endTimeFormatted}" /></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${o.status == 'CONFIRMED'}"><span class="badge bg-primary-subtle text-primary">Chờ giao xe</span></c:when>
                                                    <c:otherwise><span class="badge bg-info-subtle text-info-emphasis">Đang thuê</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-end">
                                                <c:if test="${o.status == 'CONFIRMED'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0 d-inline">
                                                        <input type="hidden" name="action" value="confirmPickupPay">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-primary btn-sm py-1 px-2">Xác nhận giao xe</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${o.status == 'IN_PROGRESS'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0 d-inline">
                                                        <input type="hidden" name="action" value="completeTrip">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Hoàn tất chuyến</button>
                                                    </form>
                                                </c:if>
                                            </td>
                                        </tr>
                                    </c:if>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </c:if>

    <!-- =================================================================== -->
    <!-- TAB 2: THỐNG KÊ KẾ TOÁN (TUẦN / THÁNG / QUÝ + BIỂU ĐỒ + SỔ CÁI)     -->
    <!-- =================================================================== -->
    <c:if test="${currentTab == 'stats'}">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                    <i class="ri-bar-chart-grouped-line text-success me-1"></i>Báo cáo Kế toán &amp; Doanh thu Chủ xe
                </h5>
                <div class="small text-secondary">Số liệu tổng hợp trực tiếp từ CSDL theo kỳ báo cáo tài chính.</div>
            </div>
            <div class="btn-group shadow-sm" role="group">
                <a href="${ctx}/owner/dashboard?tab=stats&period=week"
                   class="btn btn-sm ${currentPeriod == 'week' ? 'btn-eco fw-semibold' : 'btn-white border'}">Theo Tuần (8 tuần)</a>
                <a href="${ctx}/owner/dashboard?tab=stats&period=month"
                   class="btn btn-sm ${currentPeriod == 'month' ? 'btn-eco fw-semibold' : 'btn-white border'}">Theo Tháng (6 tháng)</a>
                <a href="${ctx}/owner/dashboard?tab=stats&period=quarter"
                   class="btn btn-sm ${currentPeriod == 'quarter' ? 'btn-eco fw-semibold' : 'btn-white border'}">Theo Quý (Năm nay)</a>
            </div>
        </div>

        <!-- 4 KPI KẾ TOÁN -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="small text-secondary">Doanh thu gộp (Gross)</div>
                    <div class="fs-4 fw-bold text-dark mt-1">
                        <fmt:formatNumber value="${accountingReport.totalGrossRevenue}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary mt-2">Tổng tiền khách thanh toán kỳ này</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="small text-secondary">Phí nền tảng XanhDi</div>
                    <div class="fs-4 fw-bold text-danger mt-1">
                        -<fmt:formatNumber value="${accountingReport.totalPlatformFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary mt-2">Khấu trừ hoa hồng &amp; vận hành sàn</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="small text-secondary">Doanh thu thực nhận (Net)</div>
                    <div class="fs-4 fw-bold text-success mt-1">
                        <fmt:formatNumber value="${accountingReport.totalNetRevenue}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary mt-2">TB <fmt:formatNumber value="${accountingReport.avgOrderValue}" type="number" groupingUsed="true" />đ / đơn hợp lệ</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="small text-secondary">Tỷ lệ hoàn thành đơn</div>
                    <div class="fs-4 fw-bold text-primary mt-1">${accountingReport.completionRate}%</div>
                    <div class="small text-secondary mt-2">${accountingReport.completedOrders} hoàn tất / ${accountingReport.totalOrders} tổng đơn</div>
                </div>
            </div>
        </div>

        <!-- BIỂU ĐỒ CỘT + BIỂU ĐỒ TRÒN -->
        <div class="row g-4 mb-4">
            <div class="col-lg-8">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold mb-0">Biểu đồ Doanh thu gộp vs Thực nhận</h6>
                        <span class="badge bg-light text-secondary border">Đơn vị: VNĐ</span>
                    </div>
                    <div class="chart-box">
                        <canvas id="revenueBarChart"></canvas>
                    </div>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100">
                    <h6 class="fw-bold mb-3">Cơ cấu trạng thái đơn hàng</h6>
                    <div class="chart-box">
                        <canvas id="orderStatusPieChart"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <!-- BẢNG SỔ CÁI KẾ TOÁN THEO KỲ -->
        <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
            <h6 class="fw-bold mb-3"><i class="ri-table-line text-success me-1"></i>Bảng đối soát sổ cái theo kỳ</h6>
            <div class="table-responsive">
                <table class="table table-hover align-middle small mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Kỳ báo cáo</th>
                            <th class="text-center">Tổng đơn</th>
                            <th class="text-center">Hoàn tất</th>
                            <th class="text-end">Doanh thu gộp</th>
                            <th class="text-end">Phí sàn</th>
                            <th class="text-end">Thực nhận (Net)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty accountingReport.periodRows}">
                                <tr><td colspan="6" class="text-center text-secondary py-4">Chưa phát sinh giao dịch trong kỳ báo cáo này.</td></tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="r" items="${accountingReport.periodRows}">
                                    <tr>
                                        <td class="fw-semibold text-dark"><c:out value="${r.label}" /></td>
                                        <td class="text-center">${r.orderCount}</td>
                                        <td class="text-center"><span class="badge bg-success-subtle text-success">${r.completedCount}</span></td>
                                        <td class="text-end"><fmt:formatNumber value="${r.grossRevenue}" type="number" groupingUsed="true" />đ</td>
                                        <td class="text-end text-danger">-<fmt:formatNumber value="${r.platformFee}" type="number" groupingUsed="true" />đ</td>
                                        <td class="text-end fw-bold text-success"><fmt:formatNumber value="${r.netRevenue}" type="number" groupingUsed="true" />đ</td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- BẢNG HIỆU SUẤT DOANH THU TỪNG XE -->
        <div class="bg-white border rounded-4 p-4 shadow-sm">
            <h6 class="fw-bold mb-3"><i class="ri-award-line text-success me-1"></i>Hiệu suất sinh lời theo từng xe trong kỳ</h6>
            <div class="table-responsive">
                <table class="table table-hover align-middle small mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Xe &amp; Biển số</th>
                            <th class="text-center">Số đơn trong kỳ</th>
                            <th class="text-end">Doanh thu gộp</th>
                            <th class="text-end">Thực nhận</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty accountingReport.carRows}">
                                <tr><td colspan="4" class="text-center text-secondary py-4">Chưa có dữ liệu doanh thu theo xe.</td></tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="cr" items="${accountingReport.carRows}">
                                    <tr>
                                        <td>
                                            <span class="fw-semibold text-dark"><c:out value="${cr.carName}" /></span>
                                            <span class="badge bg-light text-dark border ms-1"><c:out value="${cr.licensePlate}" /></span>
                                        </td>
                                        <td class="text-center">${cr.trips}</td>
                                        <td class="text-end"><fmt:formatNumber value="${cr.grossRevenue}" type="number" groupingUsed="true" />đ</td>
                                        <td class="text-end fw-bold text-success"><fmt:formatNumber value="${cr.netRevenue}" type="number" groupingUsed="true" />đ</td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
        <script>
        (function () {
            const labels = [
                <c:forEach var="r" items="${accountingReport.periodRows}" varStatus="st">
                    "<c:out value='${r.label}' />"${!st.last ? ',' : ''}
                </c:forEach>
            ];
            const grossData = [
                <c:forEach var="r" items="${accountingReport.periodRows}" varStatus="st">
                    ${r.grossRevenue}${!st.last ? ',' : ''}
                </c:forEach>
            ];
            const netData = [
                <c:forEach var="r" items="${accountingReport.periodRows}" varStatus="st">
                    ${r.netRevenue}${!st.last ? ',' : ''}
                </c:forEach>
            ];

            const barCtx = document.getElementById("revenueBarChart");
            if (barCtx) {
                new Chart(barCtx, {
                    type: "bar",
                    data: {
                        labels: labels.length ? labels : ["Chưa có dữ liệu"],
                        datasets: [
                            {
                                label: "Doanh thu gộp (đ)",
                                data: grossData.length ? grossData : [0],
                                backgroundColor: "rgba(148, 163, 184, 0.45)",
                                borderRadius: 6
                            },
                            {
                                label: "Thực nhận (đ)",
                                data: netData.length ? netData : [0],
                                backgroundColor: "#16a34a",
                                borderRadius: 6
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { position: "bottom" } },
                        scales: {
                            y: {
                                beginAtZero: true,
                                ticks: {
                                    callback: function (v) { return v.toLocaleString("vi-VN") + "đ"; }
                                }
                            }
                        }
                    }
                });
            }

            const pieCtx = document.getElementById("orderStatusPieChart");
            if (pieCtx) {
                new Chart(pieCtx, {
                    type: "doughnut",
                    data: {
                        labels: ["Hoàn tất", "Đang chạy / Chờ giao", "Chờ duyệt", "Hủy / Từ chối"],
                        datasets: [{
                            data: [
                                ${accountingReport.completedOrders},
                                ${accountingReport.activeOrders},
                                ${accountingReport.pendingOrders},
                                ${accountingReport.cancelledOrders}
                            ],
                            backgroundColor: ["#16a34a", "#0284c7", "#f59e0b", "#ef4444"],
                            borderWidth: 2
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        cutout: "62%",
                        plugins: { legend: { position: "bottom" } }
                    }
                });
            }
        })();
        </script>
    </c:if>

    <!-- =================================================================== -->
    <!-- TAB 3: QUẢN LÝ ĐƠN THUÊ (ĐANG THUÊ, ĐÃ THUÊ, CHỜ DUYỆT, TÌM KIẾM)   -->
    <!-- =================================================================== -->
    <c:if test="${currentTab == 'orders'}">
        <section class="bg-white border rounded-4 p-4 shadow-sm">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-3">
                <div>
                    <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                        <i class="ri-calendar-check-line text-success me-1"></i>Quản lý toàn bộ đơn thuê
                    </h5>
                    <div class="small text-secondary">Theo dõi đơn đang thuê, đơn đã thuê hoàn tất, lịch giao nhận và đối soát.</div>
                </div>
                <div style="min-width: 240px;">
                    <input type="text" id="ownerOrderSearch" class="form-control form-control-sm" placeholder="Tìm mã đơn, tên khách, biển số...">
                </div>
            </div>

            <div class="d-flex flex-wrap gap-1 mb-3" id="ownerOrderFilters">
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn active" data-filter="ALL">Tất cả (${totalOrderCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="IN_PROGRESS">Đang thuê (${inProgressOrderCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="COMPLETED">Đã thuê / Hoàn tất (${completedOrderCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="PENDING_OWNER">Chờ duyệt (${pendingOrderCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="CONFIRMED">Chờ giao xe (${confirmedOrderCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="CANCELLED">Hủy / Từ chối (${cancelledOrderCount})</button>
            </div>

            <c:choose>
                <c:when test="${empty ownerOrders}">
                    <div class="text-center py-5 text-secondary small">
                        <i class="ri-inbox-line fs-2 d-block mb-2"></i>Chưa có đơn thuê nào.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle small mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Mã đơn &amp; Xe</th>
                                    <th>Khách thuê</th>
                                    <th>Lịch thuê</th>
                                    <th class="text-end">Tổng / Phí / Thực nhận</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="o" items="${ownerOrders}">
                                    <tr class="owner-order-row"
                                        data-status="${o.status}"
                                        data-search="${o.orderCode} ${o.customerName} ${o.customerPhone} ${o.carName} ${o.licensePlate}">
                                        <td>
                                            <div class="fw-bold text-dark">#<c:out value="${o.orderCode}" /></div>
                                            <div class="text-secondary">
                                                <c:out value="${o.carName}" />
                                                <span class="badge bg-light text-dark border"><c:out value="${o.licensePlate}" /></span>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="fw-semibold"><c:out value="${o.customerName}" /></div>
                                            <div class="text-secondary"><c:out value="${o.customerPhone}" /></div>
                                        </td>
                                        <td class="text-secondary">
                                            <div>Nhận: <c:out value="${o.startTimeFormatted}" /></div>
                                            <div>Trả: <c:out value="${o.endTimeFormatted}" /> <span class="badge bg-light text-dark">${o.rentalDays} ngày</span></div>
                                        </td>
                                        <td class="text-end">
                                            <div class="fw-bold text-dark"><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true" />đ</div>
                                            <div class="text-secondary" style="font-size: 0.78rem;">
                                                Phí: <fmt:formatNumber value="${o.totalAmount - o.ownerNetAmount}" type="number" groupingUsed="true" />đ
                                            </div>
                                            <div class="text-success fw-semibold">Nhận: <fmt:formatNumber value="${o.ownerNetAmount}" type="number" groupingUsed="true" />đ</div>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${o.status == 'PENDING_OWNER'}"><span class="badge bg-warning-subtle text-warning-emphasis">Chờ duyệt</span></c:when>
                                                <c:when test="${o.status == 'CONFIRMED' or o.status == 'AWAITING_DEPOSIT'}"><span class="badge bg-primary-subtle text-primary">Chờ giao xe</span></c:when>
                                                <c:when test="${o.status == 'IN_PROGRESS'}"><span class="badge bg-info-subtle text-info-emphasis">Đang thuê</span></c:when>
                                                <c:when test="${o.status == 'COMPLETED'}"><span class="badge bg-success-subtle text-success">Đã thuê (Hoàn tất)</span></c:when>
                                                <c:otherwise><span class="badge bg-danger-subtle text-danger"><c:out value="${o.status}" /></span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex flex-wrap justify-content-end gap-1">
                                                <c:if test="${o.status == 'PENDING_OWNER'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="approve">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Duyệt</button>
                                                    </form>
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="reject">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-outline-danger btn-sm py-1 px-2">Từ chối</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${o.status == 'CONFIRMED'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="confirmPickupPay">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-primary btn-sm py-1 px-2">Giao xe</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${o.status == 'IN_PROGRESS'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="completeTrip">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Hoàn tất</button>
                                                    </form>
                                                </c:if>
                                                <a href="${ctx}/invoice?orderCode=${o.orderCode}" class="btn btn-outline-secondary btn-sm py-1 px-2" title="Xem hóa đơn">
                                                    <i class="ri-bill-line"></i>
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </c:if>

    <!-- =================================================================== -->
    <!-- TAB 4: XE CỦA TÔI (LÊN SÀN / TẠM HẠ SÀN / ĐĂNG XE MỚI)             -->
    <!-- =================================================================== -->
    <c:if test="${currentTab == 'cars'}">
        <section class="bg-white border rounded-4 p-4 shadow-sm">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-3">
                <div>
                    <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                        <i class="ri-car-line text-success me-1"></i>Đội xe của tôi (${ownerCars.size()})
                    </h5>
                    <div class="small text-secondary">
                        Quản lý xe thuộc tài khoản của bạn. Có thể tạm hạ xe khỏi sàn bất cứ lúc nào khi xe bảo dưỡng hoặc bận việc gia đình.
                    </div>
                </div>
                <button type="button" class="btn btn-eco btn-sm px-3 fw-semibold" data-bs-toggle="modal" data-bs-target="#addCarModal">
                    <i class="ri-add-line me-1"></i>Đăng xe mới
                </button>
            </div>

            <div class="d-flex flex-wrap gap-1 mb-4" id="ownerCarFilters">
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn active" data-car-filter="ALL">Tất cả (${ownerCars.size()})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-car-filter="ONLINE">Đang lên sàn (${onlineCarCount})</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-car-filter="PAUSED">Đang tạm ẩn (${pausedCarCount})</button>
            </div>

            <c:choose>
                <c:when test="${empty ownerCars}">
                    <div class="p-5 rounded-3 bg-light text-center small text-secondary">
                        Bạn chưa đăng ký xe nào. Bấm <strong>Đăng xe mới</strong> để bắt đầu cho thuê.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-3">
                        <c:forEach var="car" items="${ownerCars}">
                            <c:set var="isPaused" value="${car.status == 'PAUSED' or car.status == 'INACTIVE'}" />
                            <div class="col-md-6 col-lg-4 owner-car-card" data-car-state="${isPaused ? 'PAUSED' : 'ONLINE'}">
                                <div class="border rounded-4 p-3 h-100 d-flex flex-column justify-content-between bg-white ${isPaused ? 'owner-car-paused' : ''}">
                                    <div>
                                        <div class="position-relative mb-3">
                                            <img src="${not empty car.imageUrl ? car.imageUrl : 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80'}"
                                                 alt="<c:out value='${car.name}' />"
                                                 class="owner-car-thumb">
                                            <span class="position-absolute top-0 end-0 m-2 badge ${isPaused ? 'bg-secondary' : 'bg-success'}">
                                                <c:choose>
                                                    <c:when test="${isPaused}"><i class="ri-pause-circle-line me-1"></i>Tạm hạ sàn</c:when>
                                                    <c:otherwise><i class="ri-broadcast-line me-1"></i>Đang lên sàn</c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>

                                        <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                                            <div class="fw-bold text-dark"><c:out value="${car.name}" /></div>
                                            <span class="badge ${car.fuelType == 'ELECTRIC' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'}">
                                                ${car.fuelType == 'ELECTRIC' ? 'Xe điện EV' : 'Xe xăng'}
                                            </span>
                                        </div>
                                        <div class="small text-secondary mb-2">
                                            Biển số: <strong class="text-dark"><c:out value="${car.licensePlate}" /></strong> • ${car.seats} chỗ
                                        </div>
                                        <div class="small text-secondary mb-2">
                                            <i class="ri-map-pin-line me-1"></i><c:out value="${car.provinceName}" />
                                            <c:if test="${not empty car.districtName}"> • <c:out value="${car.districtName}" /></c:if>
                                        </div>
                                    </div>

                                    <div class="pt-3 mt-2 border-top d-flex justify-content-between align-items-center gap-2">
                                        <span class="fw-bold text-success fs-6">
                                            <fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ/ngày
                                        </span>

                                        <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                            <input type="hidden" name="action" value="toggleCarStatus">
                                            <input type="hidden" name="carId" value="${car.id}">
                                            <input type="hidden" name="putOnline" value="${isPaused ? '1' : '0'}">
                                            <c:choose>
                                                <c:when test="${isPaused}">
                                                    <button type="submit" class="btn btn-eco btn-sm fw-semibold">
                                                        <i class="ri-play-circle-line me-1"></i>Đưa lên sàn
                                                    </button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="submit" class="btn btn-outline-warning btn-sm fw-semibold text-dark"
                                                            onclick="return confirm('Tạm hạ xe này khỏi sàn? Khách hàng sẽ tạm thời không thấy xe này để đặt.');">
                                                        <i class="ri-pause-circle-line me-1"></i>Tạm hạ sàn
                                                    </button>
                                                </c:otherwise>
                                            </c:choose>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </c:if>
</main>

<!-- MODAL ĐĂNG XE MỚI (DÙNG CHUNG) -->
<div class="modal fade" id="addCarModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content rounded-4 border-0 shadow">
            <form action="${ctx}/owner/dashboard" method="post">
                <input type="hidden" name="action" value="addCar">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Đăng ký xe mới lên sàn XanhDi</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body row g-3">
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Tên xe / Dòng xe</label>
                        <input type="text" name="name" class="form-control" placeholder="VD: VinFast VF 8 Plus" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-semibold">Biển số xe</label>
                        <input type="text" name="licensePlate" class="form-control text-uppercase" placeholder="VD: 75A-888.88" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Nhiên liệu</label>
                        <select name="fuelType" class="form-select">
                            <option value="ELECTRIC">Xe điện (ELECTRIC)</option>
                            <option value="GASOLINE">Xe xăng (GASOLINE)</option>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Số chỗ</label>
                        <select name="seats" class="form-select">
                            <option value="4">4 chỗ</option>
                            <option value="5" selected>5 chỗ</option>
                            <option value="7">7 chỗ</option>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Giá thuê / ngày (đ)</label>
                        <input type="number" name="pricePerDay" class="form-control" min="100000" step="10000" placeholder="1200000" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Tỉnh / Thành phố</label>
                        <input type="text" name="provinceName" class="form-control" value="TP. Huế" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Quận / Huyện / Xã</label>
                        <input type="text" name="districtName" class="form-control" placeholder="VD: Thuận Hóa">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label small fw-semibold">Hộp số</label>
                        <select name="transmission" class="form-select">
                            <option value="Số tự động" selected>Số tự động</option>
                            <option value="Số sàn">Số sàn</option>
                        </select>
                    </div>
                    <div class="col-12">
                        <label class="form-label small fw-semibold">Link ảnh xe (tùy chọn)</label>
                        <input type="text" name="imageUrl" class="form-control" placeholder="https://...">
                    </div>
                    <div class="col-12">
                        <label class="form-label small fw-semibold">Mô tả xe &amp; điều kiện giao nhận</label>
                        <textarea name="description" rows="2" class="form-control" placeholder="Tình trạng xe, mức pin/xăng bàn giao, lưu ý thuê xe..."></textarea>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-eco fw-semibold">Lưu &amp; Đưa xe lên sàn</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
(function () {
    // 1. Lọc & tìm kiếm đơn thuê ở Tab Đơn thuê
    const filterButtons = document.querySelectorAll("#ownerOrderFilters .owner-filter-btn");
    const orderRows = document.querySelectorAll(".owner-order-row");
    const searchInput = document.getElementById("ownerOrderSearch");
    let activeStatusFilter = "ALL";

    function applyOrderFilter() {
        const keyword = searchInput ? searchInput.value.trim().toLowerCase() : "";
        orderRows.forEach(function (row) {
            const status = row.dataset.status || "";
            const searchText = (row.dataset.search || "").toLowerCase();
            const matchStatus = (activeStatusFilter === "ALL")
                || (status === activeStatusFilter)
                || (activeStatusFilter === "CONFIRMED" && status === "AWAITING_DEPOSIT")
                || (activeStatusFilter === "CANCELLED" && (status === "CANCELLED" || status === "REJECTED"));
            const matchKeyword = !keyword || searchText.includes(keyword);
            row.classList.toggle("d-none", !(matchStatus && matchKeyword));
        });
    }

    filterButtons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            activeStatusFilter = btn.dataset.filter;
            filterButtons.forEach(function (b) { b.classList.remove("active"); });
            btn.classList.add("active");
            applyOrderFilter();
        });
    });
    if (searchInput) {
        searchInput.addEventListener("input", applyOrderFilter);
    }

    // 2. Lọc xe Đang lên sàn / Đang tạm ẩn ở Tab Xe của tôi
    const carButtons = document.querySelectorAll("#ownerCarFilters .owner-filter-btn");
    const carCards = document.querySelectorAll(".owner-car-card");
    carButtons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            const filter = btn.dataset.carFilter;
            carButtons.forEach(function (b) { b.classList.remove("active"); });
            btn.classList.add("active");
            carCards.forEach(function (card) {
                const state = card.dataset.carState;
                card.classList.toggle("d-none", !(filter === "ALL" || state === filter));
            });
        });
    });
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />