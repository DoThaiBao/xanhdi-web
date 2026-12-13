<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="selectedType" value="${empty selectedAdminType ? 'OPERATOR' : selectedAdminType}" />
<c:set var="pageTitle" value="Cổng Đăng nhập Quản trị - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-5 flex-grow-1 d-flex align-items-center justify-content-center">
    <div class="bg-white border rounded-4 shadow-sm p-4 p-md-5 w-100" style="max-width: 520px; border-color: var(--border-soft) !important;">
        <div class="text-center mb-4">
            <span class="eco-pill mb-2"><i class="ri-shield-keyhole-line text-success"></i> Hệ thống Nội bộ XanhDi</span>
            <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);">Đăng nhập Quản trị viên</h1>
            <p class="small text-secondary mb-0">Chọn đúng phân hệ quản trị và nhập mã số nhân viên được cấp.</p>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">
                <i class="ri-error-warning-fill me-1"></i><c:out value="${error}" />
            </div>
        </c:if>

        <form action="${ctx}/admin/login" method="post" class="d-grid gap-3">
            <div>
                <label class="form-label small fw-semibold text-secondary mb-2">Chọn cấp quản trị đăng nhập</label>
                <div class="row g-2">
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="adminType" id="typeOperator" value="OPERATOR"
                               ${selectedType == 'OPERATOR' ? 'checked' : ''}>
                        <label class="btn btn-outline-success w-100 py-3 rounded-3 d-flex flex-column align-items-center gap-1" for="typeOperator">
                            <i class="ri-dashboard-3-line fs-4"></i>
                            <span class="fw-bold small">Quản trị Vận hành</span>
                            <span style="font-size: 0.72rem;" class="opacity-75">Xác minh &amp; điều phối</span>
                        </label>
                    </div>
                    <div class="col-6">
                        <input type="radio" class="btn-check" name="adminType" id="typeSuperAdmin" value="ADMIN"
                               ${selectedType == 'ADMIN' ? 'checked' : ''}>
                        <label class="btn btn-outline-dark w-100 py-3 rounded-3 d-flex flex-column align-items-center gap-1" for="typeSuperAdmin">
                            <i class="ri-vip-crown-2-line fs-4"></i>
                            <span class="fw-bold small">Super Admin</span>
                            <span style="font-size: 0.72rem;" class="opacity-75">Quyền hạn cao nhất</span>
                        </label>
                    </div>
                </div>
            </div>

            <div class="eco-input-group">
                <label>Mã số nhân viên riêng</label>
                <input type="text" name="staffCode" class="form-control text-uppercase"
                       value="<c:out value='${fStaffCode}'/>" placeholder="VD: OP-001 hoặc SA-001" required>
            </div>

            <div class="eco-input-group">
                <label>Số điện thoại đăng ký nội bộ</label>
                <input type="text" name="phone" class="form-control"
                       value="<c:out value='${fPhone}'/>" placeholder="Nhập số điện thoại 10 số" required>
            </div>

            <div class="eco-input-group">
                <label>Mật khẩu</label>
                <input type="password" name="password" class="form-control" placeholder="Nhập mật khẩu" required>
            </div>

            <button type="submit" class="btn btn-eco w-100 py-2 fw-semibold mt-1" style="height: 46px;">
                <i class="ri-login-box-line me-1"></i>Đăng nhập vào phân hệ
            </button>
        </form>

        <div class="mt-4 pt-3 border-top d-flex justify-content-between align-items-center small text-secondary" style="border-color: var(--border-soft) !important;">
            <span><i class="ri-lock-2-line me-1"></i>Tài khoản do hệ thống cấp</span>
            <a href="${ctx}/support/login" class="text-decoration-none fw-semibold text-success">
                Cổng Đội ngũ Hỗ trợ <i class="ri-arrow-right-line"></i>
            </a>
        </div>
    </div>
</main>
<script>
    window.addEventListener('pageshow', function (event) {
        if (event.persisted) {
            window.location.reload();
        }
    });
</script>
<jsp:include page="/WEB-INF/views/common/footer.jsp" />