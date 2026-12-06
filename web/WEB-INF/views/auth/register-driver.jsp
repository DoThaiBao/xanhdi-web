<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Đăng ký Đối tác Tài xế - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="row justify-content-center">
        <div class="col-lg-10 col-xl-9">
            <div class="auth-shell">
                <div class="row g-0">
                    <div class="col-lg-5 auth-aside d-flex flex-column justify-content-between">
                        <div>
                            <span class="badge bg-success bg-opacity-25 text-white px-3 py-2 rounded-pill mb-3">
                                <i class="ri-steering-2-line me-1"></i> Đối tác Tài xế XanhDi
                            </span>
                            <h3 class="fw-bold mb-3">Nhận cuốc sân bay &amp; liên tỉnh ổn định</h3>
                            <p class="small text-light opacity-75 mb-4" style="line-height: 1.65;">
                                Hoàn tất hồ sơ tài xế và xác thực SĐT bằng OTP. Bạn sẽ vào thẳng <strong>Kênh Tài xế</strong> để theo dõi tiến độ xét duyệt của đội ngũ hỗ trợ.
                            </p>
                            <ul class="list-unstyled d-grid gap-3 small mb-0">
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Hiển thị rõ lộ trình &amp; giá cước trước khi nhận</span></li>
                                <li class="d-flex gap-2"><i class="ri-checkbox-circle-fill text-success fs-6"></i><span>Chiết khấu thấp, hỗ trợ tài xế 24/7</span></li>
                                <li class="d-flex gap-2"><i class="ri-time-line text-warning fs-6"></i><span>Hồ sơ được đội ngũ CSKH duyệt trong 2–12 giờ</span></li>
                            </ul>
                        </div>
                        <div class="pt-4 mt-4 border-top border-white border-opacity-10 small text-light opacity-75">
                            Đã có tài khoản tài xế?
                            <a href="${ctx}/login/driver" class="text-white fw-semibold text-decoration-underline ms-1">Đăng nhập</a>
                        </div>
                    </div>

                    <div class="col-lg-7 p-4 p-md-5 bg-white">
                        <h4 class="fw-bold mb-1" style="color: var(--eco-dark);">Hồ sơ đăng ký Tài xế</h4>
                        <p class="text-secondary small mb-3">Bước 1/2: Nhập thông tin cá nhân &amp; giấy phép lái xe</p>

                        <c:if test="${not empty error}">
                            <div class="alert alert-danger py-2 px-3 small d-flex align-items-center gap-2 rounded-3 mb-3">
                                <i class="ri-error-warning-fill fs-5"></i>
                                <span><c:out value="${error}" /></span>
                            </div>
                        </c:if>

                        <form action="${ctx}/register/driver" method="post" class="row g-3">
                            <div class="col-md-6 eco-input-group">
                                <label>Họ và tên (theo CCCD) *</label>
                                <input type="text" name="fullName" class="form-control" placeholder="Trần Văn B"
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
                                <label>Khu vực chạy chính *</label>
                                <select name="operatingArea" class="form-select" required>
                                    <option value="">Chọn Tỉnh / Thành phố</option>
                                    <option value="TP. Hồ Chí Minh" ${fOperatingArea == 'TP. Hồ Chí Minh' ? 'selected' : ''}>TP. Hồ Chí Minh</option>
                                    <option value="Hà Nội" ${fOperatingArea == 'Hà Nội' ? 'selected' : ''}>Hà Nội</option>
                                    <option value="Đà Nẵng" ${fOperatingArea == 'Đà Nẵng' ? 'selected' : ''}>Đà Nẵng</option>
                                    <option value="TP. Huế" ${fOperatingArea == 'TP. Huế' ? 'selected' : ''}>TP. Huế</option>
                                    <option value="Cần Thơ" ${fOperatingArea == 'Cần Thơ' ? 'selected' : ''}>Cần Thơ</option>
                                </select>
                            </div>

                            <div class="col-md-7 eco-input-group">
                                <label>Số Giấy phép lái xe (12 số) *</label>
                                <input type="text" name="licenseNumber" class="form-control" placeholder="790123456789"
                                       maxlength="12" inputmode="numeric" value="<c:out value='${fLicenseNumber}'/>" required>
                            </div>
                            <div class="col-md-5 eco-input-group">
                                <label>Hạng bằng lái *</label>
                                <select name="licenseClass" class="form-select" required>
                                    <option value="">Chọn hạng</option>
                                    <option value="B2" ${fLicenseClass == 'B2' ? 'selected' : ''}>Hạng B2</option>
                                    <option value="C" ${fLicenseClass == 'C' ? 'selected' : ''}>Hạng C</option>
                                    <option value="D" ${fLicenseClass == 'D' ? 'selected' : ''}>Hạng D</option>
                                    <option value="E" ${fLicenseClass == 'E' ? 'selected' : ''}>Hạng E</option>
                                </select>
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
                                    <input class="form-check-input" type="checkbox" name="agreeTerms" id="agreeDriver" required>
                                    <label class="form-check-label text-secondary" for="agreeDriver">
                                        Tôi cam kết GPLX hợp lệ và đồng ý quy chuẩn xét duyệt tài xế của XanhDi.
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