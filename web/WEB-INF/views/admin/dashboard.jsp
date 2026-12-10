<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Super Admin - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-vip-crown-2-line text-success"></i> Quyền hạn cao nhất • Mã NV: <c:out value="${sessionScope.currentUser.staffCode}" /></span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Trung tâm Quản trị Super Admin</h1>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/operator/dashboard" class="btn btn-eco-outline btn-sm"><i class="ri-dashboard-3-line me-1"></i>Trang Vận hành</a>
            <a href="${ctx}/support/desk?scope=all" class="btn btn-eco-outline btn-sm"><i class="ri-customer-service-2-line me-1"></i>Giám sát CSKH (${ticketsCount})</a>
        </div>
    </div>

    <c:if test="${param.msg == 'settled' or param.msg == 'demo_settled'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-shield-check-fill me-1"></i>Đã quét giải ngân sau 24h và cộng phí sàn vào Quỹ Doanh thu cho <strong>${not empty param.count ? param.count : 0}</strong> đơn hàng!
        </div>
    </c:if>
    <c:if test="${param.msg == 'user_updated'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật vai trò &amp; trạng thái tài khoản vào MySQL!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_created'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-user-add-line me-1"></i>Đã cấp tài khoản nhân viên nội bộ mới thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_error'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4">
            <i class="ri-error-warning-fill me-1"></i>Không thể tạo nhân viên (SĐT đã tồn tại hoặc thiếu thông tin bắt buộc).
        </div>
    </c:if>

    <!-- DẢI KPI TÀI CHÍNH TOÀN HỆ THỐNG -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Tổng GMV (${ordersCount + ridesCount} đơn/chuyến)</div>
                <div class="fs-4 fw-bold text-dark mt-1"><fmt:formatNumber value="${gmv}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary">Nhân sự: <strong>${staffCount}</strong> • Bị khóa: <strong>${suspendedCount}</strong></div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Doanh thu dự kiến (Phí 10% - Voucher)</div>
                <div class="fs-4 fw-bold text-success mt-1"><fmt:formatNumber value="${netRevenue}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary">Phí sàn: <fmt:formatNumber value="${platformFee}" type="number" groupingUsed="true" />đ • Trợ giá: <fmt:formatNumber value="${voucherSubsidy}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Quỹ Tạm giữ an toàn (Escrow 24h)</div>
                <div class="fs-4 fw-bold text-primary mt-1"><fmt:formatNumber value="${totalEscrow}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Công nợ phí sàn Chủ xe / Tài xế</div>
                <div class="fs-4 fw-bold text-danger mt-1"><fmt:formatNumber value="${totalFeeDebt}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
    </div>

    <!-- KHỐI THỐNG KÊ DOANH THU PHÍ SÀN SAU 24H -->
    <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark);">
                    <i class="ri-funds-box-line text-success me-1"></i>Doanh thu Phí sàn XanhDi (Đã quyết toán sau 24h)
                </h5>
                <div class="small text-secondary">
                    Hết 24h tạm thu, tiền tự động về Ví chính Chủ xe/Tài xế và cộng 10% phí sàn vào quỹ doanh thu.
                </div>
            </div>
            <div class="d-flex gap-2">
                <form action="${ctx}/admin/dashboard" method="post" class="m-0">
                    <input type="hidden" name="action" value="settle24hNow">
                    <button type="submit" class="btn btn-eco-outline btn-sm">
                        <i class="ri-refresh-line me-1"></i>Quét giải ngân 24h
                    </button>
                </form>
                <form action="${ctx}/admin/dashboard" method="post" class="m-0"
                      data-confirm-title="Mô phỏng qua 24 giờ?"
                      data-confirm-msg="Giải ngân ngay các khoản đang khóa 24h về Ví Đối tác và cộng phí sàn vào Quỹ Doanh thu (phục vụ kiểm thử)."
                      data-confirm-btn="Giải ngân ngay">
                    <input type="hidden" name="action" value="demoFastForward24h">
                    <button type="submit" class="btn btn-warning btn-sm fw-semibold">
                        <i class="ri-fast-forward-line me-1"></i>Test qua 24h
                    </button>
                </form>
            </div>
        </div>

        <div class="row g-3 mb-4">
            <div class="col-md-3">
                <div class="p-3 rounded-3 border bg-success-subtle bg-opacity-10 h-100">
                    <div class="small text-secondary">Phí sàn thực nhận (Đã về quỹ)</div>
                    <div class="fs-5 fw-bold text-success mt-1">
                        <fmt:formatNumber value="${revSummary.totalSettledFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        Tự lái: <fmt:formatNumber value="${revSummary.rentalSettledFee}" type="number" groupingUsed="true" />đ
                        • Tài xế: <fmt:formatNumber value="${revSummary.rideSettledFee}" type="number" groupingUsed="true" />đ
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border h-100">
                    <div class="small text-secondary">Thực thu ròng (Phí sàn - Voucher)</div>
                    <div class="fs-5 fw-bold text-dark mt-1">
                        <fmt:formatNumber value="${revSummary.totalSettledNet}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        Đã quyết toán: <strong>${revSummary.totalSettledOrders}</strong> đơn/chuyến
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border h-100">
                    <div class="small text-secondary">Phí sàn Hôm nay / Tháng này</div>
                    <div class="fs-6 fw-bold text-primary mt-1">
                        Hôm nay: <fmt:formatNumber value="${revSummary.todayFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary">
                        Tháng này: <strong><fmt:formatNumber value="${revSummary.monthFee}" type="number" groupingUsed="true" />đ</strong>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border bg-warning-subtle bg-opacity-25 h-100">
                    <div class="small text-secondary">Phí sàn chờ quyết toán (Đang giữ 24h)</div>
                    <div class="fs-5 fw-bold text-warning-emphasis mt-1">
                        <fmt:formatNumber value="${revSummary.pendingHoldFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        ${revSummary.pendingHoldCount} khoản đang trong ngăn tạm thu
                    </div>
                </div>
            </div>
        </div>

        <div class="table-responsive" style="max-height: 300px; overflow-y: auto;">
            <table class="table table-sm table-hover align-middle small mb-0">
                <thead class="table-light sticky-top">
                    <tr>
                        <th>Mã đơn</th>
                        <th>Dịch vụ</th>
                        <th>Hình thức</th>
                        <th class="text-end">GMV đơn</th>
                        <th class="text-end">Phí sàn (10%)</th>
                        <th class="text-end">Trợ giá Voucher</th>
                        <th class="text-end">Thực thu sàn</th>
                        <th class="text-end">Thời điểm cộng quỹ</th>
                    </tr>
                </thead>
                <tbody>
                    <c:if test="${empty revenueLedger}">
                        <tr>
                            <td colspan="8" class="text-center text-secondary py-3">
                                Chưa có giao dịch nào hoàn tất mốc 24h để cộng phí sàn.
                            </td>
                        </tr>
                    </c:if>
                    <c:forEach var="rec" items="${revenueLedger}">
                        <tr>
                            <td><strong>#${rec.orderCode}</strong></td>
                            <td><span class="badge bg-light text-dark border">${rec.serviceLabel}</span></td>
                            <td class="text-secondary">${rec.settlementLabel}</td>
                            <td class="text-end"><fmt:formatNumber value="${rec.grossAmount}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end fw-semibold text-success">+<fmt:formatNumber value="${rec.platformFee}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end text-danger">-<fmt:formatNumber value="${rec.voucherSubsidy}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end fw-bold"><fmt:formatNumber value="${rec.netRevenue}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end text-secondary">${rec.settledAtText}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div class="row g-4">
        <!-- CẤP MỚI NHÂN VIÊN NỘI BỘ -->
        <div class="col-lg-5">
            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-user-add-line text-success me-1"></i>Cấp tài khoản nhân viên nội bộ</h5>
                <form action="${ctx}/admin/dashboard" method="post" class="d-grid gap-2">
                    <input type="hidden" name="action" value="createStaff">
                    <div class="row g-2">
                        <div class="col-5">
                            <label class="form-label small mb-1">Mã NV riêng *</label>
                            <input type="text" name="staffCode" class="form-control form-control-sm text-uppercase" placeholder="CS-006 / OP-002" required>
                        </div>
                        <div class="col-7">
                            <label class="form-label small mb-1">Phân hệ *</label>
                            <select name="role" class="form-select form-select-sm">
                                <option value="SUPPORT">CSKH (Đội ngũ Hỗ trợ)</option>
                                <option value="OPERATOR">Quản trị Vận hành</option>
                                <option value="ADMIN">Super Admin</option>
                            </select>
                        </div>
                    </div>
                    <input type="text" name="fullName" class="form-control form-control-sm" placeholder="Họ và tên nhân viên" required>
                    <div class="row g-2">
                        <div class="col-6"><input type="text" name="phone" class="form-control form-control-sm" placeholder="SĐT 10 số" required></div>
                        <div class="col-6"><input type="text" name="password" class="form-control form-control-sm" placeholder="Mật khẩu (mặc định Xanhdi123)"></div>
                    </div>
                    <input type="email" name="email" class="form-control form-control-sm" placeholder="Email nội bộ (tùy chọn)">
                    <button type="submit" class="btn btn-eco btn-sm mt-1">Tạo tài khoản nhân viên</button>
                </form>
            </div>
        </div>

        <!-- QUẢN LÝ PHÂN QUYỀN & KHÓA/MỞ TÀI KHOẢN -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-team-line text-success me-1"></i>Quản lý Tài khoản &amp; Phân quyền</h5>
                <div class="table-responsive" style="max-height: 520px; overflow-y: auto;">
                    <table class="table table-sm align-middle small">
                        <thead class="table-light sticky-top">
                            <tr>
                                <th>ID / Mã NV</th>
                                <th>Họ tên &amp; SĐT</th>
                                <th>Vai trò &amp; Trạng thái</th>
                                <th class="text-end">Lưu</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${allUsers}">
                                <c:if test="${u.id < 200}">
                                    <tr>
                                        <td>
                                            <strong>#${u.id}</strong>
                                            <c:if test="${not empty u.staffCode}">
                                                <div class="badge bg-dark-subtle text-dark">${u.staffCode}</div>
                                            </c:if>
                                        </td>
                                        <td>
                                            <div class="fw-semibold"><c:out value="${u.fullName}" /></div>
                                            <div class="text-secondary" style="font-size: 0.75rem;"><c:out value="${u.phone}" /></div>
                                        </td>
                                        <td colspan="2">
                                            <form action="${ctx}/admin/dashboard" method="post" class="d-flex gap-1 justify-content-end align-items-center m-0">
                                                <input type="hidden" name="action" value="updateUserAccess">
                                                <input type="hidden" name="userId" value="${u.id}">
                                                <select name="role" class="form-select form-select-sm" style="width: 115px;">
                                                    <option value="CUSTOMER" ${u.role == 'CUSTOMER' ? 'selected' : ''}>CUSTOMER</option>
                                                    <option value="DRIVER" ${u.role == 'DRIVER' ? 'selected' : ''}>DRIVER</option>
                                                    <option value="OWNER" ${u.role == 'OWNER' ? 'selected' : ''}>OWNER</option>
                                                    <option value="OPERATOR" ${u.role == 'OPERATOR' ? 'selected' : ''}>OPERATOR</option>
                                                    <option value="SUPPORT" ${u.role == 'SUPPORT' ? 'selected' : ''}>SUPPORT</option>
                                                    <option value="ADMIN" ${u.role == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                                                </select>
                                                <select name="approvalStatus" class="form-select form-select-sm" style="width: 115px;">
                                                    <option value="APPROVED" ${u.approvalStatus == 'APPROVED' ? 'selected' : ''}>APPROVED</option>
                                                    <option value="PENDING_APPROVAL" ${u.approvalStatus == 'PENDING_APPROVAL' ? 'selected' : ''}>PENDING</option>
                                                    <option value="SUSPENDED" ${u.approvalStatus == 'SUSPENDED' ? 'selected' : ''}>SUSPENDED</option>
                                                    <option value="REJECTED" ${u.approvalStatus == 'REJECTED' ? 'selected' : ''}>REJECTED</option>
                                                </select>
                                                <button type="submit" class="btn btn-eco btn-sm py-1 px-2" ${u.id == sessionScope.currentUser.id ? 'disabled' : ''}>Lưu</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />