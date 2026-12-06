<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${profileUser}" />
<c:set var="pageTitle" value="Hồ sơ & Giấy phép lái xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-id-card-line text-success"></i> Định danh &amp; Giấy phép lái xe</span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Hồ sơ cá nhân &amp; GPLX</h1>
        </div>
        <div class="d-flex gap-2">
            <button type="button" id="btnEnableEditProfile" class="btn btn-eco btn-sm px-3">
                <i class="ri-edit-line me-1"></i>Sửa hồ sơ
            </button>
            <button type="button" id="btnCancelEditProfile" class="btn btn-eco-outline btn-sm px-3 d-none">
                <i class="ri-close-line me-1"></i>Hủy sửa
            </button>
            <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm">
                <i class="ri-key-2-line me-1"></i>Thuê xe tự lái
            </a>
        </div>
    </div>

    <c:if test="${param.saved == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 d-flex align-items-center gap-2">
            <i class="ri-checkbox-circle-fill fs-5"></i>
            <span>Đã lưu cập nhật thông tin Giấy phép lái xe &amp; hồ sơ của bạn!</span>
        </div>
    </c:if>
    <c:if test="${not empty profileError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${profileError}" /></span>
        </div>
    </c:if>

    <div class="row g-4">
        <!-- CỘT TRÁI: TRẠNG THÁI XÁC THỰC & GPLX -->
        <div class="col-lg-4">
            <div class="bg-white border rounded-4 p-4 shadow-sm mb-3" style="border-color: var(--border-soft) !important;">
                <div class="d-flex align-items-center gap-3 mb-3">
                    <div class="rounded-circle d-flex align-items-center justify-content-center fw-bold fs-4 text-white"
                         style="width: 56px; height: 56px; background: var(--eco-primary);">
                        <c:out value="${u.fullName.substring(0, 1)}" />
                    </div>
                    <div>
                        <h6 class="fw-bold mb-1 text-dark"><c:out value="${u.fullName}" /></h6>
                        <div class="small text-secondary"><c:out value="${u.phone}" /> • Vai trò: <strong><c:out value="${u.role}" /></strong></div>
                    </div>
                </div>

                <div class="d-grid gap-2 small pt-3 border-top" style="border-color: var(--border-soft) !important;">
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="text-secondary">Số điện thoại OTP:</span>
                        <span class="badge bg-success-subtle text-success rounded-pill">${u.phoneVerified ? 'Đã xác thực' : 'Chưa xác thực'}</span>
                    </div>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="text-secondary">Trạng thái GPLX:</span>
                        <span class="badge rounded-pill ${u.licenseStatus == 'VERIFIED' ? 'bg-success-subtle text-success' : (u.licenseStatus == 'REJECTED' ? 'bg-danger-subtle text-danger' : 'bg-warning-subtle text-warning-emphasis')}">
                            <c:out value="${u.licenseStatusLabel}" />
                        </span>
                    </div>
                    <div class="d-flex justify-content-between">
                        <span class="text-secondary">Hạng bằng hiện tại:</span>
                        <strong><c:out value="${not empty u.licenseClass ? u.licenseClass : 'Chưa chọn'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between">
                        <span class="text-secondary">Ngày hết hạn GPLX:</span>
                        <strong><c:out value="${not empty u.licenseExpiry ? u.licenseExpiry : 'Chưa nhập'}" /></strong>
                    </div>
                </div>
            </div>

            <div class="p-3 rounded-4 small" style="background: var(--eco-bg); border: 1px solid var(--border-soft);">
                <div class="fw-bold mb-1" style="color: var(--eco-dark);"><i class="ri-shield-check-line text-success me-1"></i>Nguyên tắc cập nhật hồ sơ</div>
                <div class="text-secondary" style="line-height: 1.55;">
                    Bấm <strong>Sửa hồ sơ</strong> để mở khóa cập nhật thông tin Giấy phép lái xe và khu vực. Các trường định danh gốc (Họ tên, Email, CCCD) được khóa cố định để đảm bảo tính xác thực.
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: CHẾ ĐỘ XEM / CHỈNH SỬA HỒ SƠ & GPLX -->
        <div class="col-lg-8">
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pb-3 mb-4 border-bottom" style="border-color: var(--border-soft) !important;">
                    <h5 class="fw-bold mb-0" style="color: var(--eco-dark);">
                        Chi tiết định danh &amp; Giấy phép lái xe
                    </h5>
                    <span id="profileModeBadge" class="badge bg-light text-secondary border px-3 py-2">
                        <i class="ri-lock-line me-1"></i>Chế độ chỉ xem
                    </span>
                </div>

                <form action="${ctx}/customer/profile" method="post" id="profileUpdateForm" class="d-grid gap-3">
                    <!-- 3 TRƯỜNG ĐỊNH DANH CỐ ĐỊNH: KHÔNG ĐƯỢC SỬA KỂ KHI BẤM SỬA HỒ SƠ -->
                    <div class="row g-3">
                        <div class="col-md-4 eco-input-group">
                            <label>Họ và tên đầy đủ <i class="ri-lock-2-line text-secondary ms-1" title="Không thể tự sửa"></i></label>
                            <input type="text" name="fullName" class="form-control bg-light text-secondary"
                                   value="<c:out value='${u.fullName}'/>" readonly>
                            <div class="text-secondary mt-1" style="font-size: 0.7rem;">Cố định theo hồ sơ gốc</div>
                        </div>

                        <div class="col-md-4 eco-input-group">
                            <label>Email liên hệ <i class="ri-lock-2-line text-secondary ms-1" title="Không thể tự sửa"></i></label>
                            <input type="email" name="email" class="form-control bg-light text-secondary"
                                   value="<c:out value='${u.email}'/>" placeholder="Chưa đăng ký email" readonly>
                            <div class="text-secondary mt-1" style="font-size: 0.7rem;">Cố định theo tài khoản</div>
                        </div>

                        <div class="col-md-4 eco-input-group">
                            <label>Số CCCD gắn chip (12 số) <i class="ri-lock-2-line text-secondary ms-1" title="Không thể tự sửa"></i></label>
                            <input type="text" name="idNumber" class="form-control bg-light text-secondary" maxlength="12"
                                   value="<c:out value='${u.idNumber}'/>" placeholder="Chưa cập nhật CCCD" readonly>
                            <div class="text-secondary mt-1" style="font-size: 0.7rem;">Cố định sau định danh</div>
                        </div>
                    </div>

                    <!-- CÁC TRƯỜNG ĐƯỢC PHÉP CẬP NHẬT KHI BẤM "SỬA HỒ SƠ" -->
                    <div class="pt-2 border-top" style="border-color: var(--border-soft) !important;">
                        <h6 class="fw-bold mb-3" style="color: var(--eco-dark);">
                            <i class="ri-steering-2-line text-success me-1"></i>Giấy phép lái xe (GPLX) &amp; Khu vực
                        </h6>
                        <div class="row g-3">
                            <div class="col-md-6 eco-input-group">
                                <label>Khu vực thường trú / hoạt động</label>
                                <input type="text" name="operatingArea" class="form-control editable-profile-field bg-light"
                                       value="<c:out value='${u.operatingArea}'/>" placeholder="VD: TP. Huế / TP. Hồ Chí Minh" readonly>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Số Giấy phép lái xe</label>
                                <input type="text" name="licenseNumber" class="form-control editable-profile-field bg-light"
                                       value="<c:out value='${u.licenseNumber}'/>" placeholder="Nhập số trên GPLX" readonly>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Hạng GPLX</label>
                                <select name="licenseClass" class="form-select editable-profile-field bg-light" disabled>
                                    <option value="">-- Chọn hạng --</option>
                                    <option value="B1" ${u.licenseClass == 'B1' ? 'selected' : ''}>Hạng B1</option>
                                    <option value="B2" ${u.licenseClass == 'B2' ? 'selected' : ''}>Hạng B2</option>
                                    <option value="C1" ${u.licenseClass == 'C1' ? 'selected' : ''}>Hạng C1</option>
                                    <option value="C" ${u.licenseClass == 'C' ? 'selected' : ''}>Hạng C</option>
                                    <option value="D1" ${u.licenseClass == 'D1' ? 'selected' : ''}>Hạng D1</option>
                                    <option value="D2" ${u.licenseClass == 'D2' ? 'selected' : ''}>Hạng D2</option>
                                </select>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Ngày hết hạn GPLX</label>
                                <input type="text" name="licenseExpiry" class="form-control editable-profile-field bg-light"
                                       value="<c:out value='${u.licenseExpiry}'/>" placeholder="VD: 12/2030" readonly>
                            </div>
                        </div>
                    </div>

                    <div id="profileSaveActions" class="d-flex justify-content-end gap-2 pt-2 d-none">
                        <button type="submit" class="btn btn-eco px-4" style="height: 44px;">
                            <i class="ri-save-3-line me-1"></i>Cập nhật GPLX &amp; hồ sơ
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</main>

<script>
    (function initProfileEditMode() {
        const btnEdit = document.getElementById('btnEnableEditProfile');
        const btnCancel = document.getElementById('btnCancelEditProfile');
        const saveWrap = document.getElementById('profileSaveActions');
        const badge = document.getElementById('profileModeBadge');
        const fields = document.querySelectorAll('.editable-profile-field');

        if (!btnEdit || !btnCancel || !saveWrap || !fields.length) return;

        // Lưu giá trị ban đầu để khi bấm "Hủy sửa" khôi phục đúng trạng thái cũ
        const initialValues = Array.from(fields).map(el => ({
            el: el,
            val: el.value
        }));

        function setEditing(editing) {
            btnEdit.classList.toggle('d-none', editing);
            btnCancel.classList.toggle('d-none', !editing);
            saveWrap.classList.toggle('d-none', !editing);

            if (badge) {
                badge.className = editing
                    ? 'badge bg-success-subtle text-success border border-success-subtle px-3 py-2'
                    : 'badge bg-light text-secondary border px-3 py-2';
                badge.innerHTML = editing
                    ? '<i class="ri-pencil-line me-1"></i>Đang chỉnh sửa GPLX'
                    : '<i class="ri-lock-line me-1"></i>Chế độ chỉ xem';
            }

            fields.forEach(el => {
                if (el.tagName === 'SELECT') {
                    el.disabled = !editing;
                } else {
                    el.readOnly = !editing;
                }
                el.classList.toggle('bg-light', !editing);
            });
        }

        btnEdit.addEventListener('click', function () {
            setEditing(true);
        });

        btnCancel.addEventListener('click', function () {
            initialValues.forEach(item => {
                item.el.value = item.val;
            });
            setEditing(false);
        });

        // Nếu vừa có lỗi validate khi lưu thì tự mở lại chế độ sửa để người dùng chỉnh ngay
        <c:if test="${not empty profileError}">
            setEditing(true);
        </c:if>
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />