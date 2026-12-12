<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Kênh Chủ cho thuê xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<c:set var="totalOrderCount" value="0" />
<c:set var="pendingOrderCount" value="0" />
<c:set var="activeOrderCount" value="0" />
<c:set var="totalOwnerNet" value="0" />
<c:forEach var="ord" items="${ownerOrders}">
    <c:set var="totalOrderCount" value="${totalOrderCount + 1}" />
    <c:if test="${ord.status == 'PENDING_OWNER'}">
        <c:set var="pendingOrderCount" value="${pendingOrderCount + 1}" />
    </c:if>
    <c:if test="${ord.status == 'CONFIRMED' or ord.status == 'IN_PROGRESS' or ord.status == 'COMPLETED'}">
        <c:set var="activeOrderCount" value="${activeOrderCount + 1}" />
        <c:set var="totalOwnerNet" value="${totalOwnerNet + ord.ownerNetAmount}" />
    </c:if>
</c:forEach>

<style>
    html {
        scroll-behavior: smooth;
    }
    .owner-hero {
        background: linear-gradient(135deg, #ecfdf5 0%, #f0fdf4 55%, #ffffff 100%);
        border: 1px solid #bbf7d0;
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
    .owner-filter-btn.active {
        background-color: var(--eco-primary, #16a34a);
        color: #ffffff;
        border-color: var(--eco-primary, #16a34a);
    }
</style>

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- BANNER CHÀO MỪNG CHỦ XE -->
    <div class="owner-hero rounded-4 p-4 p-md-5 mb-4 shadow-sm">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <span class="eco-pill mb-2">
                    <i class="ri-key-2-fill text-success"></i> Kênh Chủ cho thuê xe • XanhDi Partner
                </span>
                <h1 class="h3 fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                    Xin chào, <c:out value="${sessionScope.currentUser.fullName}" />
                </h1>
                <p class="text-secondary small mb-0">
                    Theo dõi hiệu suất cho thuê, duyệt lịch đặt xe, chốt bàn giao và đối soát doanh thu minh bạch.
                </p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/wallet" class="btn btn-eco btn-sm px-3 py-2 fw-semibold">
                    <i class="ri-wallet-3-line me-1"></i>Ví doanh thu:
                    <fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ
                </a>
                <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm px-3 py-2 fw-semibold">
                    <i class="ri-roadster-line me-1"></i>Xem sàn xe
                </a>
            </div>
        </div>
    </div>

    <!-- THÔNG BÁO TRẠNG THÁI -->
    <c:if test="${param.updated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật trạng thái đơn thuê và đồng bộ thông báo thành công!
        </div>
    </c:if>
    <c:if test="${param.cancelled == '1'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4">
            <i class="ri-information-fill me-1"></i>Đã ghi nhận hủy đơn và giải phóng lịch xe.
        </div>
    </c:if>
    <c:if test="${param.pending == '1'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4">
            <i class="ri-lock-2-line me-1"></i>Hồ sơ chủ xe của bạn đang chờ thẩm định trước khi thực hiện thao tác nghiệp vụ.
        </div>
    </c:if>

    <!-- KHU THỐNG KÊ TỔNG QUAN -->
    <section id="statsSection" class="mb-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="fw-bold mb-0" style="color: var(--eco-dark, #0f291e);">
                <i class="ri-bar-chart-2-line text-success me-1"></i>Thống kê vận hành &amp; doanh thu
            </h5>
            <span class="small text-secondary">Cập nhật theo dữ liệu đơn hiện tại</span>
        </div>

        <div class="row g-3">
            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="small text-secondary">Tổng đơn thuê</div>
                            <div class="fs-3 fw-bold text-dark mt-1">${totalOrderCount}</div>
                        </div>
                        <span class="owner-kpi-icon bg-primary-subtle text-primary">
                            <i class="ri-file-list-3-line"></i>
                        </span>
                    </div>
                    <div class="small text-secondary mt-2">Tất cả yêu cầu gửi tới xe của bạn</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="small text-secondary">Chờ duyệt lịch</div>
                            <div class="fs-3 fw-bold text-warning-emphasis mt-1">${pendingOrderCount}</div>
                        </div>
                        <span class="owner-kpi-icon bg-warning-subtle text-warning-emphasis">
                            <i class="ri-time-line"></i>
                        </span>
                    </div>
                    <div class="small text-secondary mt-2">Cần phản hồi sớm để giữ lịch cho khách</div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="bg-white border rounded-4 p-4 shadow-sm h-100 owner-kpi-card">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <div class="small text-secondary">Đã xác nhận / Hoàn tất</div>
                            <div class="fs-3 fw-bold text-success mt-1">${activeOrderCount}</div>
                        </div>
                        <span class="owner-kpi-icon bg-success-subtle text-success">
                            <i class="ri-checkbox-circle-line"></i>
                        </span>
                    </div>
                    <div class="small text-secondary mt-2">Đơn đang chạy hoặc đã bàn giao</div>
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
                        <span class="owner-kpi-icon bg-success-subtle text-success">
                            <i class="ri-money-dollar-circle-line"></i>
                        </span>
                    </div>
                    <div class="small text-secondary mt-2">Sau ưu đãi EV &amp; phí sàn theo quy định</div>
                </div>
            </div>
        </div>
    </section>

    <!-- KHU QUẢN LÝ ĐƠN THUÊ & ĐỐI SOÁT -->
    <section id="ordersSection" class="bg-white border rounded-4 p-4 shadow-sm mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                    <i class="ri-calendar-check-line text-success me-1"></i>Đơn thuê xe &amp; Xử lý bàn giao
                </h5>
                <div class="small text-secondary">Duyệt đơn, xác nhận thu tiền khi giao xe hoặc hoàn tất chuyến.</div>
            </div>

            <div class="d-flex flex-wrap gap-1" id="ownerOrderFilters">
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn active" data-filter="ALL">Tất cả</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="PENDING_OWNER">Chờ duyệt</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="CONFIRMED">Đã xác nhận</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="IN_PROGRESS">Đang thuê</button>
                <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill owner-filter-btn" data-filter="COMPLETED">Hoàn tất</button>
            </div>
        </div>

        <c:choose>
            <c:when test="${empty ownerOrders}">
                <div class="text-center py-5 text-secondary small">
                    <i class="ri-inbox-line fs-2 d-block mb-2"></i>
                    Chưa có đơn thuê xe nào trong danh sách.
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover align-middle small mb-0" id="ownerOrdersTable">
                        <thead class="table-light">
                            <tr>
                                <th>Mã đơn &amp; Xe</th>
                                <th>Khách thuê</th>
                                <th>Thời gian thuê</th>
                                <th class="text-end">Tổng / Thực nhận</th>
                                <th>Trạng thái</th>
                                <th class="text-end">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="o" items="${ownerOrders}">
                                <tr class="owner-order-row" data-status="${o.status}">
                                    <td>
                                        <div class="fw-bold text-dark">#<c:out value="${o.orderCode}" /></div>
                                        <div class="text-secondary"><c:out value="${o.carName}" /> <span class="badge bg-light text-dark border">${o.licensePlate}</span></div>
                                    </td>
                                    <td>
                                        <div class="fw-semibold"><c:out value="${o.customerName}" /></div>
                                        <div class="text-secondary">${o.customerPhone}</div>
                                    </td>
                                    <td class="text-secondary">
                                        <div>Từ: <c:out value="${o.startTime}" /></div>
                                        <div>Đến: <c:out value="${o.endTime}" /> (${o.rentalDays} ngày)</div>
                                    </td>
                                    <td class="text-end">
                                        <div class="fw-bold text-dark"><fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true" />đ</div>
                                        <div class="text-success small">Nhận: <fmt:formatNumber value="${o.ownerNetAmount}" type="number" groupingUsed="true" />đ</div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${o.status == 'PENDING_OWNER'}">
                                                <span class="badge bg-warning-subtle text-warning-emphasis">Chờ duyệt</span>
                                            </c:when>
                                            <c:when test="${o.status == 'CONFIRMED' or o.status == 'AWAITING_DEPOSIT'}">
                                                <span class="badge bg-primary-subtle text-primary">Đã xác nhận</span>
                                            </c:when>
                                            <c:when test="${o.status == 'IN_PROGRESS'}">
                                                <span class="badge bg-info-subtle text-info-emphasis">Đang thuê</span>
                                            </c:when>
                                            <c:when test="${o.status == 'COMPLETED'}">
                                                <span class="badge bg-success-subtle text-success">Hoàn tất</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary-subtle text-secondary">${o.status}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-inline-flex flex-wrap justify-content-end gap-1">
                                            <c:if test="${o.status == 'PENDING_OWNER'}">
                                                <form action="${ctx}/owner/dashboard" method="post" class="m-0"
                                                      data-confirm-title="Duyệt đơn #${o.orderCode}?"
                                                      data-confirm-msg="Xác nhận giữ lịch cho khách ${o.customerName}?"
                                                      data-confirm-btn="Duyệt đơn">
                                                    <input type="hidden" name="action" value="approve">
                                                    <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                    <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Duyệt</button>
                                                </form>
                                                <form action="${ctx}/owner/dashboard" method="post" class="m-0"
                                                      data-confirm-title="Từ chối đơn #${o.orderCode}?"
                                                      data-confirm-msg="Từ chối đơn này và mở lại lịch xe?"
                                                      data-confirm-btn="Từ chối">
                                                    <input type="hidden" name="action" value="reject">
                                                    <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm py-1 px-2">Từ chối</button>
                                                </form>
                                            </c:if>

                                            <c:if test="${o.status == 'CONFIRMED'}">
                                                <form action="${ctx}/owner/dashboard" method="post" class="m-0"
                                                      data-confirm-title="Xác nhận giao xe #${o.orderCode}?"
                                                      data-confirm-msg="Xác nhận đã thu đủ tiền và bàn giao xe cho khách?"
                                                      data-confirm-btn="Giao xe">
                                                    <input type="hidden" name="action" value="confirmPickupPay">
                                                    <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                    <button type="submit" class="btn btn-primary btn-sm py-1 px-2">Giao xe</button>
                                                </form>
                                            </c:if>

                                            <c:if test="${o.status == 'IN_PROGRESS'}">
                                                <form action="${ctx}/owner/dashboard" method="post" class="m-0"
                                                      data-confirm-title="Hoàn tất chuyến #${o.orderCode}?"
                                                      data-confirm-msg="Xác nhận khách đã trả xe và hoàn tất chuyến thuê?"
                                                      data-confirm-btn="Hoàn tất">
                                                    <input type="hidden" name="action" value="completeTrip">
                                                    <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                    <button type="submit" class="btn btn-eco btn-sm py-1 px-2">Hoàn tất</button>
                                                </form>
                                            </c:if>

                                            <a href="${ctx}/invoice?orderCode=${o.orderCode}" class="btn btn-light border btn-sm py-1 px-2" title="Xem hóa đơn">
                                                <i class="ri-file-text-line"></i>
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

    <!-- KHU XE CỦA TÔI -->
    <section id="carsSection" class="bg-white border rounded-4 p-4 shadow-sm">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0f291e);">
                    <i class="ri-car-line text-success me-1"></i>Danh sách xe ký gửi của bạn
                </h5>
                <div class="small text-secondary">Kiểm tra nhanh tình trạng xe, khu vực hoạt động và đơn giá/ngày.</div>
            </div>
            <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm">
                <i class="ri-search-line me-1"></i>Xem hiển thị trên sàn
            </a>
        </div>

        <c:choose>
            <c:when test="${empty ownerCars}">
                <div class="p-4 rounded-3 bg-light text-center small text-secondary">
                    Hiện chưa có danh sách xe riêng truyền vào biến <code>ownerCars</code>. Các đơn thuê ở khu vực phía trên vẫn đang đồng bộ theo xe của chủ xe.
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-3">
                    <c:forEach var="car" items="${ownerCars}">
                        <div class="col-md-6 col-lg-4">
                            <div class="border rounded-4 p-3 h-100 d-flex flex-column justify-content-between">
                                <div>
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                        <div class="fw-bold text-dark"><c:out value="${car.name}" /></div>
                                        <span class="badge bg-success-subtle text-success">${car.fuelType}</span>
                                    </div>
                                    <div class="small text-secondary mb-2">
                                        Biển số: <strong><c:out value="${car.licensePlate}" /></strong> • <c:out value="${car.provinceName}" />
                                    </div>
                                </div>
                                <div class="d-flex justify-content-between align-items-center pt-2 border-top small">
                                    <span class="fw-bold text-success">
                                        <fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ/ngày
                                    </span>
                                    <a href="${ctx}/car/detail?id=${car.id}" class="text-decoration-none fw-semibold">Chi tiết →</a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </section>
</main>

<script>
(function () {
    const buttons = document.querySelectorAll(".owner-filter-btn");
    const rows = document.querySelectorAll(".owner-order-row");
    buttons.forEach(function (btn) {
        btn.addEventListener("click", function () {
            const filter = btn.dataset.filter;
            buttons.forEach(function (b) { b.classList.remove("active"); });
            btn.classList.add("active");

            rows.forEach(function (row) {
                const status = row.dataset.status;
                const match = (filter === "ALL") || (status === filter);
                row.classList.toggle("d-none", !match);
            });
        });
    });
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
