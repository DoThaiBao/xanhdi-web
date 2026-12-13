<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Super Admin - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- HEADER: CHỈ DÀNH CHO SUPER ADMIN, KHÔNG CÓ NÚT ĐIỀU HƯỚNG SANG TRANG KHÁC -->
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2 bg-dark text-white"><i class="ri-vip-crown-2-fill text-warning"></i> Quyền hạn Tối cao • Mã: <c:out value="${sessionScope.currentUser.staffCode}" /></span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Hệ thống Quản trị XanhDi</h1>
            <p class="text-secondary small mb-0 mt-1">Kiểm soát dòng tiền toàn cầu, quản lý nhân sự nội bộ và cấu hình hệ thống cốt lõi.</p>
        </div>
    </div>

    <!-- ALERTS -->
    <c:if test="${param.msg == 'settled' or param.msg == 'demo_settled'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-shield-check-fill me-1"></i>Hệ thống đã giải ngân thành công cho <strong>${not empty param.count ? param.count : 0}</strong> đơn hàng.
        </div>
    </c:if>
    <c:if test="${param.msg == 'user_updated'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-checkbox-circle-fill me-1"></i>Cập nhật quyền hạn tài khoản thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_created'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-user-add-line me-1"></i>Đã cấp tài khoản nhân sự mới!
        </div>
    </c:if>
    <c:if test="${param.msg == 'staff_error'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4 shadow-sm border-danger">
            <i class="ri-error-warning-fill me-1"></i>Lỗi: SĐT đã tồn tại hoặc thiếu thông tin bắt buộc.
        </div>
    </c:if>

    <!-- DẢI KPI TÀI CHÍNH TOÀN HỆ THỐNG -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100 border-start border-4 border-primary">
                <div class="small text-secondary fw-semibold">Tổng GMV Toàn sàn</div>
                <div class="fs-4 fw-bold text-dark mt-1"><fmt:formatNumber value="${gmv}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary mt-1">Giao dịch: <strong>${ordersCount + ridesCount}</strong> • Nhân sự: <strong>${staffCount}</strong></div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100 border-start border-4 border-success">
                <div class="small text-secondary fw-semibold">Doanh thu ròng (Phí 10%)</div>
                <div class="fs-4 fw-bold text-success mt-1"><fmt:formatNumber value="${netRevenue}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary mt-1">Phí sàn: <fmt:formatNumber value="${platformFee}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100 border-start border-4 border-warning">
                <div class="small text-secondary fw-semibold">Quỹ Tạm giữ (Escrow)</div>
                <div class="fs-4 fw-bold text-warning-emphasis mt-1"><fmt:formatNumber value="${totalEscrow}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary mt-1">Đang khóa chờ 24h</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100 border-start border-4 border-danger">
                <div class="small text-secondary fw-semibold">Công nợ (Chủ xe/Tài xế)</div>
                <div class="fs-4 fw-bold text-danger mt-1"><fmt:formatNumber value="${totalFeeDebt}" type="number" groupingUsed="true" />đ</div>
                <div style="font-size: 0.75rem;" class="text-secondary mt-1">Cần thu hồi</div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <!-- CỘT TRÁI: QUẢN LÝ TÀI KHOẢN NỘI BỘ (CHỈ ADMIN, OPERATOR, SUPPORT) -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="fw-bold mb-0" style="color: var(--eco-dark);"><i class="ri-shield-user-line text-success me-1"></i>Phân quyền Nhân sự Nội bộ</h5>
                </div>
                
                <div class="table-responsive" style="max-height: 520px; overflow-y: auto;">
                    <table class="table table-sm align-middle small table-hover">
                        <thead class="table-light sticky-top">
                            <tr>
                                <th>Nhân sự</th>
                                <th>Phân quyền</th>
                                <th class="text-end">Trạng thái & Lưu</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${allUsers}">
                                <!-- CHỈ HIỂN THỊ NHÂN SỰ NỘI BỘ, KHÔNG HIỂN THỊ KHÁCH HÀNG/CHỦ XE/ TÀI XẾ -->
                                <c:if test="${u.role == 'ADMIN' || u.role == 'OPERATOR' || u.role == 'SUPPORT'}">
                                    <tr>
                                        <td>
                                            <div class="fw-bold text-dark">${u.staffCode}</div>
                                            <div class="text-secondary"><c:out value="${u.fullName}" /> • ${u.phone}</div>
                                        </td>
                                        <td colspan="2">
                                            <form action="${ctx}/admin/dashboard" method="post" class="d-flex gap-1 justify-content-end align-items-center m-0">
                                                <input type="hidden" name="action" value="updateUserAccess">
                                                <input type="hidden" name="userId" value="${u.id}">
                                                
                                                <!-- CHỈ CHO PHÉP THAY ĐỔI GIỮA CÁC ROLE NỘI BỘ -->
                                                <select name="role" class="form-select form-select-sm" style="width: 120px;">
                                                    <option value="SUPPORT" ${u.role == 'SUPPORT' ? 'selected' : ''}>SUPPORT</option>
                                                    <option value="OPERATOR" ${u.role == 'OPERATOR' ? 'selected' : ''}>OPERATOR</option>
                                                    <option value="ADMIN" ${u.role == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
                                                </select>
                                                
                                                <select name="approvalStatus" class="form-select form-select-sm" style="width: 120px;">
                                                    <option value="APPROVED" ${u.approvalStatus == 'APPROVED' ? 'selected' : ''}>Hoạt động</option>
                                                    <option value="SUSPENDED" ${u.approvalStatus == 'SUSPENDED' ? 'selected' : ''}>Đình chỉ</option>
                                                </select>
                                                <button type="submit" class="btn btn-eco btn-sm py-1 px-2" ${u.id == sessionScope.currentUser.id ? 'disabled title="Không thể tự sửa quyền của mình"' : ''}>Lưu</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                <div class="alert alert-light border small mt-3 mb-0">
                    <i class="ri-information-line me-1 text-primary"></i>Lưu ý: Phân hệ này chỉ quản lý tài khoản Nội bộ (Admin, Vận hành, CSKH). Tài khoản Khách hàng, Chủ xe và Tài xế do Ban Vận hành (Operator) phê duyệt ở trang Vận hành.
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: CẤP MỚI NHÂN SỰ & QUỸ DÒNG TIỀN -->
        <div class="col-lg-5">
            <!-- FORM CẤP TÀI KHOẢN -->
            <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-user-add-line text-success me-1"></i>Cấp tài khoản Nội bộ</h5>
                <form action="${ctx}/admin/dashboard" method="post" class="d-grid gap-2">
                    <input type="hidden" name="action" value="createStaff">
                    <div class="row g-2">
                        <div class="col-5">
                            <label class="form-label small mb-1">Mã NV *</label>
                            <input type="text" name="staffCode" class="form-control form-control-sm text-uppercase" placeholder="VD: OP-002" required>
                        </div>
                        <div class="col-7">
                            <label class="form-label small mb-1">Chức vụ *</label>
                            <select name="role" class="form-select form-select-sm">
                                <option value="SUPPORT">Chăm sóc KH (CSKH)</option>
                                <option value="OPERATOR">Quản trị Vận hành</option>
                                <option value="ADMIN">Quản trị viên (Admin)</option>
                            </select>
                        </div>
                    </div>
                    <input type="text" name="fullName" class="form-control form-control-sm" placeholder="Họ và tên nhân sự" required>
                    <div class="row g-2">
                        <div class="col-6"><input type="text" name="phone" class="form-control form-control-sm" placeholder="SĐT 10 số" required></div>
                        <div class="col-6"><input type="text" name="password" class="form-control form-control-sm" placeholder="Mật khẩu (mặc định Xanhdi123)"></div>
                    </div>
                    <button type="submit" class="btn btn-eco btn-sm mt-1">Khởi tạo tài khoản</button>
                </form>
            </div>

            <!-- KHỐI QUẢN LÝ QUỸ (RÚT GỌN LẠI THÀNH CÁC NÚT HÀNH ĐỘNG) -->
            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-database-2-line text-primary me-1"></i>Quản lý Quỹ & Kế toán</h5>
                <div class="d-grid gap-2">
                    <form action="${ctx}/admin/dashboard" method="post" class="m-0">
                        <input type="hidden" name="action" value="settle24hNow">
                        <button type="submit" class="btn btn-outline-primary w-100 btn-sm">
                            <i class="ri-refresh-line me-1"></i>Quét giải ngân quỹ Escrow (Qua 24h)
                        </button>
                    </form>
                    <form action="${ctx}/admin/dashboard" method="post" class="m-0"
                          data-confirm-title="Mô phỏng qua 24 giờ?"
                          data-confirm-msg="Hệ thống sẽ lập tức giải ngân toàn bộ tiền đang tạm giữ về Ví đối tác và cộng phí sàn vào Quỹ (Dùng cho môi trường Test)."
                          data-confirm-btn="Đồng ý giải ngân"
                          data-confirm-tone="danger">
                        <input type="hidden" name="action" value="demoFastForward24h">
                        <button type="submit" class="btn btn-outline-warning w-100 btn-sm fw-semibold">
                            <i class="ri-fast-forward-line me-1"></i>Mô phỏng giải ngân (Test)
                        </button>
                    </form>
                </div>
                <div class="text-secondary mt-3 text-center" style="font-size: 0.75rem;">
                    Hệ thống tự động quét và giải ngân lúc 00:00 hàng ngày. Các nút trên dùng để kích hoạt thủ công.
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />