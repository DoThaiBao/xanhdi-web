<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Super Admin - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-vip-crown-2-line text-success"></i> Super Admin • Mã NV: <c:out value="${sessionScope.currentUser.staffCode}" /></span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Trung tâm Quản trị Hệ thống (Super Admin)</h1>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/operator/dashboard" class="btn btn-eco-outline btn-sm"><i class="ri-dashboard-3-line me-1"></i>Giám sát Vận hành &amp; Voucher</a>
            <a href="${ctx}/support/desk?scope=all" class="btn btn-eco-outline btn-sm"><i class="ri-customer-service-2-line me-1"></i>Giám sát CSKH (${ticketsCount})</a>
        </div>
    </div>

    <c:if test="${param.msg == 'user_updated'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật vai trò &amp; trạng thái tài khoản vào MySQL thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_created'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-user-add-fill me-1"></i>Đã cấp mới tài khoản nhân viên nội bộ thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_error'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4">
            <i class="ri-error-warning-fill me-1"></i>Không thể tạo nhân viên (trùng SĐT hoặc thiếu thông tin).
        </div>
    </c:if>

    <!-- DẢI KPI TÀI CHÍNH & HỆ THỐNG -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Tổng GMV (${ordersCount + ridesCount} đơn/chuyến)</div>
                <div class="fs-4 fw-bold text-dark mt-1"><fmt:formatNumber value="${gmv}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Doanh thu thuần (Phí 10% - Trợ giá)</div>
                <div class="fs-4 fw-bold text-success mt-1"><fmt:formatNumber value="${netRevenue}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary">Phí sàn: <fmt:formatNumber value="${platformFee}" type="number" groupingUsed="true" />đ • Voucher: <fmt:formatNumber value="${voucherSubsidy}" type="number" groupingUsed="true" />đ</div>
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

    <div class="row g-4">
        <!-- CỘT TRÁI: CẤP NHÂN VIÊN NỘI BỘ & TỔNG QUAN BỘ MÁY -->
        <div class="col-lg-5">
            <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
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
                                <option value="OPERATOR">Admin Vận hành (Voucher &amp; Duyệt)</option>
                                <option value="SUPPORT">CSKH (Đội ngũ Hỗ trợ)</option>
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

            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h6 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-shield-check-line text-success me-1"></i>Tổng quan An ninh &amp; Bộ máy</h6>
                <div class="d-grid gap-2 small">
                    <div class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-secondary">Tổng nhân sự nội bộ (Admin / Vận hành / CSKH):</span>
                        <strong>${staffCount} tài khoản</strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-secondary">Tài khoản đang bị khóa / từ chối:</span>
                        <strong class="text-danger">${suspendedCount} tài khoản</strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-bottom">
                        <span class="text-secondary">Phiên hỗ trợ CSKH đang lưu trên MySQL:</span>
                        <strong>${ticketsCount} phiên</strong>
                    </div>
                    <div class="text-secondary pt-2" style="font-size: 0.78rem; line-height: 1.5;">
                        * Tác vụ phát hành / tắt Voucher, duyệt GPLX và gửi thông báo người dùng được ủy quyền cho cấp <strong>Admin Vận hành (/operator/dashboard)</strong>.
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: QUẢN LÝ PHÂN QUYỀN & KHÓA/MỞ TÀI KHOẢN -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-team-line text-success me-1"></i>Kiểm soát Tài khoản &amp; Phân quyền Toàn hệ thống</h5>
                <div class="table-responsive" style="max-height: 600px; overflow-y: auto;">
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