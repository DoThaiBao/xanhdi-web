<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đăng ký Cho thuê xe - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-lg-10 col-xl-9">
            <div class="auth-shell">
                <div class="row g-0">
                    <div class="col-lg-5 auth-aside d-flex flex-column justify-content-between">
                        <div>
                            <span class="badge bg-success bg-opacity-25 text-white px-3 py-2 rounded-pill mb-3">
                                <i class="ri-car-line me-1"></i> Đối tác Chủ xe XanhDi
                            </span>
                            <h3 class="fw-bold mb-3">Tăng thu nhập từ chiếc xe nhàn rỗi</h3>
                            <p class="small text-light opacity-75 mb-4" style="line-height: 1.65;">
                                Xác thực SĐT bằng OTP để mở <strong>Kênh Chủ xe</strong> ngay. Đội ngũ hỗ trợ sẽ thẩm định giấy tờ xe trước khi hiển thị công khai trên hệ thống.
                            </p>
                            <ul class="list-unstyled d-grid gap-3 small mb-0">
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Khách thuê được xác thực eKYC &amp; GPLX rõ ràng</span></li>
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Biên bản giao nhận điện tử &amp; bảo hiểm vật chất</span></li>
                                <li class="d-flex gap-2"><i class="ri-time-line text-warning fs-6"></i><span>Đội ngũ CSKH liên hệ duyệt hồ sơ trong 2–12 giờ</span></li>
                            </ul>
                        </div>
                        <div class="pt-4 mt-4 border-top border-white border-opacity-10 small text-light opacity-75">
                            Đã là chủ xe trên XanhDi?
                            <a href="${ctx}/login/owner" class="text-white fw-semibold text-decoration-underline ms-1">Đăng nhập</a>
                        </div>
                    </div>

                    <div class="col-lg-7 p-4 p-md-5 bg-white">
                        <h4 class="fw-bold mb-1" style="color: var(--eco-dark);">Đăng ký Đối tác Cho thuê xe</h4>
                        <p class="text-secondary small mb-3">Bước 1/2: Nhập thông tin chủ xe &amp; xe dự kiến ký gửi</p>

                        <c:if test="${not empty error}">
                            <div class="alert alert-danger py-2 px-3 small d-flex align-items-center gap-2 rounded-3 mb-3">
                                <i class="ri-error-warning-fill fs-5"></i>
                                <span><c:out value="${error}" /></span>
                            </div>
                        </c:if>

                        <form action="${ctx}/register/owner" method="post" class="row g-3">
                            <div class="col-md-6 eco-input-group">
                                <label>Họ và tên chủ xe *</label>
                                <input type="text" name="fullName" class="form-control" placeholder="Lê Văn C"
                                       value="<c:out value='${fFullName}'/>" required>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Số điện thoại nhận OTP *</label>
                                <input type="tel" name="phone" class="form-control" placeholder="0912345678"
                                       maxlength="10" value="<c:out value='${fPhone}'/>" required>
                            </div>

                            <div class="col-md-6 eco-input-group">
                                <label>Số CCCD gắn chip (12 số) *</label>
                                <input type="text" name="idNumber" class="form-control" placeholder="079098001234"
                                       maxlength="12" inputmode="numeric" value="<c:out value='${fIdNumber}'/>" required>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Khu vực cho thuê *</label>
                                <select name="operatingArea" class="form-select" required>
                                    <option value="">Chọn Tỉnh / Thành phố</option>
                                    <option value="TP. Hồ Chí Minh" ${fOperatingArea == 'TP. Hồ Chí Minh' ? 'selected' : ''}>TP. Hồ Chí Minh</option>
                                    <option value="Hà Nội" ${fOperatingArea == 'Hà Nội' ? 'selected' : ''}>Hà Nội</option>
                                    <option value="Đà Nẵng" ${fOperatingArea == 'Đà Nẵng' ? 'selected' : ''}>Đà Nẵng</option>
                                    <option value="TP. Huế" ${fOperatingArea == 'TP. Huế' ? 'selected' : ''}>TP. Huế</option>
                                    <option value="Cần Thơ" ${fOperatingArea == 'Cần Thơ' ? 'selected' : ''}>Cần Thơ</option>
                                </select>
                            </div>

                            <div class="col-12 eco-input-group">
                                <label>Dòng xe &amp; Biển số dự kiến cho thuê *</label>
                                <input type="text" name="vehicleInfo" class="form-control"
                                       placeholder="VD: VinFast VF 8 Plus 2024 - 51K-123.45"
                                       value="<c:out value='${fVehicleInfo}'/>" required>
                            </div>

                            <div class="col-md-6 eco-input-group">
                                <label>Mật khẩu *</label>
                                <input type="password" name="password" class="form-control" placeholder="Từ 8 ký tự (chữ+số)" required>
                            </div>
                            <div class="col-md-6 eco-input-group">
                                <label>Nhập lại mật khẩu *</label>
                                <input type="password" name="confirmPassword" class="form-control" placeholder="Nhập lại mật khẩu" required>
                            </div>

                            <div class="col-12">
                                <div class="form-check small">
                                    <input class="form-check-input" type="checkbox" name="agreeTerms" id="agreeOwner" required>
                                    <label class="form-check-label text-secondary" for="agreeOwner">
                                        Tôi xác nhận quyền sở hữu/ủy quyền hợp pháp của xe và đồng ý chính sách ký gửi XanhDi.
                                    </label>
                                </div>
                            </div>

                            <div class="col-12 pt-1">
                                <button type="submit" class="btn btn-eco w-100 py-2" style="height: 46px;">
                                    Tiếp tục xác thực OTP <i class="ri-arrow-right-line ms-1"></i>
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />