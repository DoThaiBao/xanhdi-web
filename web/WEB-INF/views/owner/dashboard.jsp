<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="user" value="${sessionScope.currentUser}" />
<c:set var="isPending" value="${user.approvalStatus == 'PENDING_APPROVAL'}" />
<c:set var="pageTitle" value="Kênh Chủ xe - XanhDi" scope="request" />

<!-- Tính chỉ số KPI -->
<c:set var="totalOrdersCount" value="0" />
<c:set var="pendingOrdersCount" value="0" />
<c:set var="totalOwnerNet" value="0" />
<c:set var="totalRemaining" value="0" />
<c:forEach var="o" items="${ownerOrders}">
    <c:set var="totalOrdersCount" value="${totalOrdersCount + 1}" />
    <c:if test="${o.status == 'PENDING_OWNER'}">
        <c:set var="pendingOrdersCount" value="${pendingOrdersCount + 1}" />
    </c:if>
    <c:if test="${o.status != 'REJECTED' && o.status != 'CANCELLED'}">
        <c:set var="totalOwnerNet" value="${totalOwnerNet + o.ownerNetAmount}" />
        <c:set var="totalRemaining" value="${totalRemaining + o.remainingAmount}" />
    </c:if>
</c:forEach>

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <!-- 1. HEADER GỌN -->
    <section class="bg-white border rounded-4 p-3 p-md-4 mb-4 shadow-sm" style="border-color: var(--border-soft) !important;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                    <span class="eco-pill"><i class="ri-car-line text-success"></i> Kênh Chủ xe</span>
                    <c:choose>
                        <c:when test="${isPending}">
                            <span class="badge rounded-pill text-bg-warning px-3 py-2">
                                <i class="ri-time-line me-1"></i>Chờ duyệt hồ sơ
                            </span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge rounded-pill bg-success-subtle text-success border border-success-subtle px-3 py-2">
                                <i class="ri-verified-badge-fill me-1"></i>Đã xác minh đối tác
                            </span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);">
                    Xin chào, <c:out value="${user.fullName}" />
                </h1>
                <p class="small text-secondary mb-0">
                    Quản lý xe ký gửi, duyệt yêu cầu thuê và theo dõi hóa đơn đối soát
                </p>
            </div>

            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm px-3">
                    <i class="ri-wallet-3-line me-1"></i>Ví: <strong><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</strong>
                </a>
                <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm px-3">
                    <i class="ri-eye-line me-1"></i>Xem sàn xe
                </a>
                <button type="button" class="btn btn-eco btn-sm px-3"
                        ${isPending ? 'disabled title="Mở khóa sau khi hồ sơ chủ xe được duyệt"' : ''}>
                    <i class="ri-${isPending ? 'lock-line' : 'add-circle-line'} me-1"></i>Đăng xe mới
                </button>
            </div>
        </div>
    </section>

    <!-- THÔNG BÁO THAO TÁC -->
    <c:if test="${param.updated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-checkbox-circle-fill fs-5"></i>
            <span>Đã cập nhật trạng thái đơn thuê và gửi thông báo tới khách hàng.</span>
        </div>
    </c:if>
    <c:if test="${param.cancelled == '1'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-close-circle-fill fs-5"></i>
            <span>Đã hủy đơn thành công, mở lại lịch xe và gửi thông báo lý do hủy về cho người thuê.</span>
        </div>
    </c:if>
    <c:if test="${param.pending == '1'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3 d-flex align-items-center gap-2">
            <i class="ri-lock-2-line fs-5"></i>
            <span>Hồ sơ chủ xe đang chờ duyệt nên chưa thể thực hiện thao tác duyệt/bàn giao đơn.</span>
        </div>
    </c:if>

    <!-- BANNER CHỜ DUYỆT -->
    <c:if test="${isPending}">
        <div class="p-3 p-md-4 rounded-4 mb-4" style="background: #FFFBEB; border: 1px solid #FDE68A;">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div>
                    <h6 class="fw-bold mb-1" style="color: #92400e;">
                        <i class="ri-file-shield-2-line me-1"></i>Hồ sơ ký gửi xe đang được đội ngũ hỗ trợ thẩm định
                    </h6>
                    <div class="small" style="color: #78350f;">
                        SĐT <strong><c:out value="${user.phone}" /></strong> đã xác thực OTP. Bộ phận CSKH đang kiểm tra giấy tờ xe <strong><c:out value="${user.vehicleInfo}" /></strong> (dự kiến 2–12 giờ).
                    </div>
                </div>
                <button type="button" class="btn btn-eco-outline btn-sm bg-white"
                        onclick="document.getElementById('chatToggleBtn').click()">
                    <i class="ri-customer-service-2-line me-1"></i>Hỏi tiến độ duyệt
                </button>
            </div>
        </div>
    </c:if>

    <!-- 2. DẢI 4 THẺ KPI -->
    <section class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-success-subtle text-success"><i class="ri-file-list-3-line"></i></div>
                <div class="min-w-0">
                    <div class="text-secondary" style="font-size: 0.75rem;">Tổng đơn thuê</div>
                    <div class="fw-bold fs-5 text-dark">${totalOrdersCount}</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-warning-subtle text-warning"><i class="ri-hourglass-line"></i></div>
                <div class="min-w-0">
                    <div class="text-secondary" style="font-size: 0.75rem;">Chờ duyệt</div>
                    <div class="fw-bold fs-5 text-dark">${pendingOrdersCount}</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-success-subtle text-success"><i class="ri-wallet-3-line"></i></div>
                <div class="min-w-0">
                    <div class="text-secondary" style="font-size: 0.75rem;">Thực nhận</div>
                    <div class="fw-bold fs-6 text-success text-truncate">
                        <fmt:formatNumber value="${totalOwnerNet}" type="number" groupingUsed="true" />đ
                    </div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-danger-subtle text-danger"><i class="ri-money-dollar-circle-line"></i></div>
                <div class="min-w-0">
                    <div class="text-secondary" style="font-size: 0.75rem;">Còn phải thu</div>
                    <div class="fw-bold fs-6 text-danger text-truncate">
                        <fmt:formatNumber value="${totalRemaining}" type="number" groupingUsed="true" />đ
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 3. BỐ CỤC CHÍNH -->
    <div class="row g-4">
        <!-- CỘT TRÁI -->
        <div class="col-lg-3 d-flex flex-column gap-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold pb-2 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                    <i class="ri-shield-user-line text-success me-1"></i>Hồ sơ Chủ xe
                </h6>
                <div class="d-grid gap-2 small">
                    <div class="d-flex justify-content-between gap-2">
                        <span class="text-secondary">SĐT:</span>
                        <strong class="text-end"><c:out value="${user.phone}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between gap-2">
                        <span class="text-secondary">CCCD:</span>
                        <strong class="text-end"><c:out value="${not empty user.idNumber ? user.idNumber : 'Chưa cập nhật'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between gap-2">
                        <span class="text-secondary">Khu vực:</span>
                        <strong class="text-end"><c:out value="${not empty user.operatingArea ? user.operatingArea : 'Toàn quốc'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between gap-2">
                        <span class="text-secondary">Tham gia:</span>
                        <span class="text-end"><c:out value="${user.createdAt}" /></span>
                    </div>
                </div>
            </div>

            <div class="bg-white border rounded-4 p-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold pb-2 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                    <i class="ri-roadster-line text-success me-1"></i>Xe ký gửi
                </h6>
                <div class="p-3 rounded-3" style="background: var(--eco-bg); border: 1px solid var(--border-soft);">
                    <div class="fw-bold small text-dark mb-1">
                        <c:out value="${not empty user.vehicleInfo ? user.vehicleInfo : 'VinFast VF 8 Plus - 30K-888.68'}" />
                    </div>
                    <div class="text-secondary mb-2" style="font-size: 0.78rem;">
                        <i class="ri-map-pin-2-line me-1"></i><c:out value="${not empty user.operatingArea ? user.operatingArea : 'Hà Nội'}" />
                    </div>
                    <c:choose>
                        <c:when test="${isPending}">
                            <span class="badge rounded-pill text-bg-warning">Chờ kiểm định</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge rounded-pill bg-success-subtle text-success">Đang hoạt động</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: DANH SÁCH ĐƠN -->
        <div class="col-lg-9">
            <div class="bg-white border rounded-4 p-3 p-md-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div>
                        <h6 class="fw-bold mb-0" style="color: var(--eco-dark);">
                            <i class="ri-bill-line text-success me-1"></i>Danh sách đơn thuê &amp; đối soát
                        </h6>
                        <div class="text-secondary" style="font-size: 0.78rem;" id="orderCountLabel">
                            Hiển thị ${totalOrdersCount} đơn hàng
                        </div>
                    </div>
                    <div class="input-group input-group-sm" style="max-width: 280px;">
                        <span class="input-group-text bg-light border-end-0"><i class="ri-search-line"></i></span>
                        <input type="text" id="orderSearchInput" class="form-control border-start-0 shadow-none"
                               placeholder="Tìm mã đơn, tên khách, SĐT, xe...">
                    </div>
                </div>

                <!-- Tab lọc nhanh -->
                <div class="d-flex gap-2 overflow-auto pb-2 mb-3 border-bottom" style="border-color: var(--border-soft) !important;" id="orderFilterTabs">
                    <button type="button" class="btn btn-sm btn-eco rounded-pill text-nowrap order-tab" data-status="ALL">Tất cả</button>
                    <button type="button" class="btn btn-sm btn-eco-outline rounded-pill text-nowrap order-tab" data-status="PENDING">Chờ duyệt</button>
                    <button type="button" class="btn btn-sm btn-eco-outline rounded-pill text-nowrap order-tab" data-status="ACTIVE">Đang hoạt động</button>
                    <button type="button" class="btn btn-sm btn-eco-outline rounded-pill text-nowrap order-tab" data-status="COMPLETED">Hoàn thành</button>
                    <button type="button" class="btn btn-sm btn-eco-outline rounded-pill text-nowrap order-tab" data-status="CANCELLED">Đã hủy / Từ chối</button>
                </div>

                <c:choose>
                    <c:when test="${empty ownerOrders}">
                        <div class="text-center py-5">
                            <i class="ri-inbox-2-line fs-1 text-secondary opacity-50 d-block mb-2"></i>
                            <div class="fw-semibold text-dark">Chưa có đơn đặt xe nào</div>
                            <div class="small text-secondary">Khi khách đặt xe, đơn hàng và hóa đơn sẽ hiện ngay tại đây.</div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div id="orderListContainer" class="d-grid gap-3">
                            <c:forEach var="o" items="${ownerOrders}">
                                <c:set var="filterGroup" value="ACTIVE" />
                                <c:if test="${o.status == 'PENDING_OWNER'}"><c:set var="filterGroup" value="PENDING" /></c:if>
                                <c:if test="${o.status == 'COMPLETED'}"><c:set var="filterGroup" value="COMPLETED" /></c:if>
                                <c:if test="${o.status == 'REJECTED' || o.status == 'CANCELLED'}"><c:set var="filterGroup" value="CANCELLED" /></c:if>

                                <c:set var="accentColor" value="#00B86B" />
                                <c:if test="${filterGroup == 'PENDING'}"><c:set var="accentColor" value="#F59E0B" /></c:if>
                                <c:if test="${filterGroup == 'CANCELLED'}"><c:set var="accentColor" value="#EF4444" /></c:if>

                                <div class="order-row-card rounded-3 p-3 border"
                                     data-group="${filterGroup}"
                                     data-search="${o.orderCode} ${o.carName} ${o.licensePlate} ${o.customerName} ${o.customerPhone}"
                                     style="border-color: var(--border-soft) !important; border-left: 4px solid ${accentColor} !important; background: #FCFDFC;">

                                    <div class="row g-3 align-items-center">
                                        <!-- Cột 1 -->
                                        <div class="col-md-5">
                                            <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                                <span class="fw-bold text-success small">#<c:out value="${o.orderCode}" /></span>
                                                <strong class="text-dark small"><c:out value="${o.carName}" /></strong>
                                                <span class="badge bg-light text-secondary border"><c:out value="${o.licensePlate}" /></span>
                                            </div>
                                            <div class="small text-secondary">
                                                <i class="ri-user-3-line me-1"></i><strong><c:out value="${o.customerName}" /></strong> • <c:out value="${o.customerPhone}" />
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.78rem;">
                                                <i class="ri-calendar-line me-1"></i><c:out value="${o.startTimeFormatted}" /> &rarr; <c:out value="${o.endTimeFormatted}" /> (${o.rentalDays} ngày)
                                            </div>
                                            <c:if test="${o.status == 'CANCELLED' && not empty o.cancelReason}">
                                                <div class="text-danger mt-1" style="font-size: 0.76rem;">
                                                    <i class="ri-information-line me-1"></i><strong>Lý do hủy:</strong> <c:out value="${o.cancelReason}" />
                                                </div>
                                            </c:if>
                                        </div>

                                        <!-- Cột 2 -->
                                        <div class="col-6 col-md-3">
                                            <div class="small text-secondary">Chủ xe thực nhận</div>
                                            <div class="fw-bold ${filterGroup == 'CANCELLED' ? 'text-secondary text-decoration-line-through' : 'text-success'}">
                                                <fmt:formatNumber value="${o.ownerNetAmount}" type="number" groupingUsed="true" />đ
                                            </div>
                                            <div style="font-size: 0.75rem;">
                                                <span class="text-secondary">Tổng: <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true" />đ</span>
                                                <c:if test="${o.remainingAmount > 0}">
                                                    <span class="text-danger fw-semibold d-block">Còn thu: <fmt:formatNumber value="${o.remainingAmount}" type="number" groupingUsed="true" />đ</span>
                                                </c:if>
                                            </div>
                                        </div>

                                        <!-- Cột 3: TẤT CẢ NÚT ĐỀU QUA XÁC NHẬN -->
                                        <div class="col-6 col-md-4 text-end">
                                            <div class="mb-2">
                                                <span class="badge rounded-pill ${filterGroup == 'CANCELLED' ? 'bg-danger-subtle text-danger' : (filterGroup == 'PENDING' ? 'bg-warning-subtle text-warning-emphasis' : 'bg-success-subtle text-success')} px-2 py-1">
                                                    <c:out value="${o.statusLabel}" />
                                                </span>
                                            </div>

                                            <div class="d-flex flex-wrap justify-content-end gap-1">
                                                <c:forEach var="inv" items="${o.invoices}">
                                                    <a href="${ctx}/invoice?code=${inv.invoiceCode}" class="btn btn-eco-outline btn-sm py-1 px-2" style="font-size: 0.74rem;" title="Xem hóa đơn chi tiết">
                                                        <i class="ri-file-text-line me-1"></i><c:out value="${inv.invoiceCode}" />
                                                    </a>
                                                </c:forEach>

                                                <c:if test="${o.status == 'PENDING_OWNER'}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="approve">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="button" class="btn btn-eco btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Xác nhận duyệt đơn #${o.orderCode}"
                                                                data-confirm-msg="Bạn chắc chắn đồng ý cho khách ${o.customerName} (${o.customerPhone}) thuê xe ${o.carName} theo lịch này?"
                                                                data-confirm-btn="Đồng ý duyệt đơn"
                                                                ${isPending ? 'disabled' : ''}>Duyệt</button>
                                                    </form>

                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="reject">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="button" class="btn btn-outline-danger btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Từ chối đơn #${o.orderCode}"
                                                                data-confirm-msg="Nếu từ chối đơn của khách ${o.customerName}, lịch xe sẽ mở lại và tiền khách đã trả online (nếu có) sẽ hoàn 100% về ví khách. Bạn chắc chắn chứ?"
                                                                data-confirm-btn="Xác nhận từ chối"
                                                                data-confirm-tone="danger"
                                                                ${isPending ? 'disabled' : ''}>Từ chối</button>
                                                    </form>
                                                </c:if>

                                                <c:if test="${o.remainingAmount > 0 && o.status == 'CONFIRMED'}">
                                                    <fmt:formatNumber var="remFormatted" value="${o.remainingAmount}" type="number" groupingUsed="true" />
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="confirmPickupPay">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="button" class="btn btn-eco btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Xác nhận đã thu đủ ${remFormatted}đ?"
                                                                data-confirm-msg="CẢNH BÁO: Chỉ bấm xác nhận khi bạn ĐÃ NHẬN ĐỦ ${remFormatted}đ từ khách ${o.customerName} và bàn giao xe ${o.carName}. Thao tác này chốt hóa đơn và không thể hoàn tác!"
                                                                data-confirm-btn="Tôi chắc chắn đã thu đủ"
                                                                ${isPending ? 'disabled' : ''}>Thu nốt &amp; giao xe</button>
                                                    </form>
                                                </c:if>

                                                <!-- NÚT HỦY ĐƠN CỦA CHỦ XE (KHI ĐƠN ĐÃ XÁC NHẬN NHƯNG CHƯA BÀN GIAO) -->
                                                <c:if test="${o.status == 'CONFIRMED'}">
                                                    <button type="button" class="btn btn-outline-danger btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                            data-bs-toggle="modal" data-bs-target="#ownerCancelModal"
                                                            onclick="openOwnerCancelModal('${o.orderCode}', '<c:out value="${o.carName}" />', '<c:out value="${o.customerName}" />', ${o.paidAmount})"
                                                            ${isPending ? 'disabled' : ''}>
                                                        <i class="ri-close-circle-line me-1"></i>Hủy đơn
                                                    </button>
                                                </c:if>

                                                <c:if test="${o.status == 'IN_PROGRESS' || (o.status == 'CONFIRMED' && o.remainingAmount == 0)}">
                                                    <form action="${ctx}/owner/dashboard" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="completeTrip">
                                                        <input type="hidden" name="orderCode" value="${o.orderCode}">
                                                        <button type="button" class="btn btn-eco-outline btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Hoàn tất chuyến #${o.orderCode}"
                                                                data-confirm-msg="Bạn chắc chắn khách ${o.customerName} đã trả xe ${o.carName} an toàn? Tiền đối soát online (nếu có) sẽ được giữ an toàn 24h trước khi chuyển về Ví chính."
                                                                data-confirm-btn="Xác nhận hoàn tất"
                                                                ${isPending ? 'disabled' : ''}>Hoàn tất</button>
                                                    </form>
                                                </c:if>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>

                        <div id="emptyFilterState" class="text-center py-4 small text-secondary d-none">
                            Không tìm thấy đơn hàng nào khớp với điều kiện lọc hiện tại.
                        </div>

                        <div id="orderPagination" class="d-flex justify-content-between align-items-center mt-3 pt-3 border-top small d-none" style="border-color: var(--border-soft) !important;">
                            <span class="text-secondary" id="pageInfoText">Trang 1 / 1</span>
                            <div class="d-flex gap-2">
                                <button type="button" id="prevPageBtn" class="btn btn-eco-outline btn-sm py-1 px-2">Trước</button>
                                <button type="button" id="nextPageBtn" class="btn btn-eco-outline btn-sm py-1 px-2">Sau</button>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</main>

<!-- THANH / MODAL HỦY ĐƠN CỦA CHỦ XE -->
<div class="modal fade" id="ownerCancelModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/owner/dashboard" method="post" id="ownerCancelForm">
                <input type="hidden" name="action" value="ownerCancel">
                <input type="hidden" name="orderCode" id="ocOrderCode">

                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger">
                        <i class="ri-close-circle-line me-1"></i>Hủy đơn thuê <span id="ocOrderLabel"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body small d-grid gap-3">
                    <div class="p-3 rounded-3" style="background: #FEF2F2; border: 1px solid #FECACA;">
                        <div>Xe: <strong id="ocCarName"></strong> • Khách thuê: <strong id="ocCustomerName"></strong></div>
                        <div class="mt-1 text-danger" id="ocRefundNote"></div>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Chọn lý do hủy đơn *</label>
                        <div class="d-grid gap-2">
                            <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                                <input class="form-check-input mt-0" type="radio" name="reasonCode" value="NO_SHOW" checked>
                                <span>Không thấy người thuê đến nhận xe (quá giờ hẹn)</span>
                            </label>
                            <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                                <input class="form-check-input mt-0" type="radio" name="reasonCode" value="CUSTOMER_NOT_NEED">
                                <span>Người thuê báo không cần thuê xe nữa</span>
                            </label>
                            <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                                <input class="form-check-input mt-0" type="radio" name="reasonCode" value="WRONG_DOCS">
                                <span>Người thuê không đủ giấy tờ hợp lệ (CCCD / GPLX)</span>
                            </label>
                            <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                                <input class="form-check-input mt-0" type="radio" name="reasonCode" value="CAR_ISSUE">
                                <span>Xe gặp sự cố kỹ thuật đột xuất</span>
                            </label>
                            <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                                <input class="form-check-input mt-0" type="radio" name="reasonCode" value="OTHER">
                                <span>Lý do khác (ghi rõ bên dưới)</span>
                            </label>
                        </div>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Ghi chú chi tiết gửi về cho người thuê</label>
                        <textarea name="cancelNote" id="ocCancelNote" rows="2" class="form-control form-control-sm"
                                  placeholder="VD: Đã gọi điện 3 lần quá 60 phút không thấy khách đến nhận xe..."></textarea>
                    </div>
                </div>

                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Quay lại</button>
                    <button type="submit" class="btn btn-danger btn-sm">
                        <i class="ri-send-plane-line me-1"></i>Xác nhận hủy &amp; Báo khách
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openOwnerCancelModal(orderCode, carName, customerName, paidAmount) {
        document.getElementById('ocOrderCode').value = orderCode;
        document.getElementById('ocOrderLabel').textContent = '#' + orderCode;
        document.getElementById('ocCarName').textContent = carName;
        document.getElementById('ocCustomerName').textContent = customerName;
        document.getElementById('ocCancelNote').value = '';

        const paid = Number(paidAmount || 0);
        const noteEl = document.getElementById('ocRefundNote');
        if (paid > 0) {
            noteEl.textContent = 'Hệ thống sẽ tự động hoàn 100% (' + paid.toLocaleString('vi-VN')
                + 'đ) về Ví XanhDi của khách, mở lại lịch xe và gửi thông báo hủy ngay lập tức.';
        } else {
            noteEl.textContent = 'Đơn chưa phát sinh cọc. Hệ thống sẽ mở lại lịch xe và gửi thông báo hủy kèm lý do về cho người thuê.';
        }
    }

    (function initOwnerOrdersUI() {
        const cards = Array.from(document.querySelectorAll('.order-row-card'));
        if (!cards.length) return;

        const tabs = document.querySelectorAll('.order-tab');
        const searchInput = document.getElementById('orderSearchInput');
        const countLabel = document.getElementById('orderCountLabel');
        const emptyState = document.getElementById('emptyFilterState');
        const paginationWrap = document.getElementById('orderPagination');
        const pageInfoText = document.getElementById('pageInfoText');
        const prevBtn = document.getElementById('prevPageBtn');
        const nextBtn = document.getElementById('nextPageBtn');

        const PAGE_SIZE = 5;
        let currentStatus = 'ALL';
        let currentPage = 1;

        function render() {
            const kw = (searchInput.value || '').trim().toLowerCase();
            const matched = cards.filter(card => {
                const matchStatus = (currentStatus === 'ALL' || card.dataset.group === currentStatus);
                const matchKw = !kw || card.dataset.search.toLowerCase().includes(kw);
                return matchStatus && matchKw;
            });

            const totalPages = Math.max(1, Math.ceil(matched.length / PAGE_SIZE));
            if (currentPage > totalPages) currentPage = totalPages;

            const startIdx = (currentPage - 1) * PAGE_SIZE;
            const endIdx = startIdx + PAGE_SIZE;

            cards.forEach(c => c.classList.add('d-none'));
            matched.slice(startIdx, endIdx).forEach(c => c.classList.remove('d-none'));

            countLabel.textContent = 'Tìm thấy ' + matched.length + ' đơn hàng';
            emptyState.classList.toggle('d-none', matched.length > 0);

            if (matched.length > PAGE_SIZE) {
                paginationWrap.classList.remove('d-none');
                pageInfoText.textContent = 'Trang ' + currentPage + ' / ' + totalPages;
                prevBtn.disabled = currentPage <= 1;
                nextBtn.disabled = currentPage >= totalPages;
            } else {
                paginationWrap.classList.add('d-none');
            }
        }

        tabs.forEach(tab => {
            tab.addEventListener('click', () => {
                tabs.forEach(t => {
                    t.classList.remove('btn-eco');
                    t.classList.add('btn-eco-outline');
                });
                tab.classList.remove('btn-eco-outline');
                tab.classList.add('btn-eco');
                currentStatus = tab.dataset.status;
                currentPage = 1;
                render();
            });
        });

        searchInput.addEventListener('input', () => {
            currentPage = 1;
            render();
        });

        prevBtn.addEventListener('click', () => {
            if (currentPage > 1) { currentPage--; render(); }
        });
        nextBtn.addEventListener('click', () => {
            currentPage++; render();
        });

        render();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />