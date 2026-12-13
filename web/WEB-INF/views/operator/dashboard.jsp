<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Trung tâm Điều phối & Vận hành - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<c:set var="pendingCount" value="0" />
<c:forEach var="item" items="${pendingProfiles}">
    <c:set var="pendingCount" value="${pendingCount + 1}" />
</c:forEach>

<c:set var="activeVoucherCount" value="0" />
<c:forEach var="vItem" items="${vouchers}">
    <c:if test="${vItem.active}">
        <c:set var="activeVoucherCount" value="${activeVoucherCount + 1}" />
    </c:if>
</c:forEach>

<style>
    html { scroll-behavior: smooth; }
    .op-hero {
        background: linear-gradient(135deg, #ecfdf5 0%, #ffffff 100%);
        border: 1px solid #a7f3d0;
    }
    .op-tab-btn {
        border-radius: 50rem;
        font-weight: 600;
        font-size: 0.85rem;
        padding: 0.45rem 1.05rem;
        color: #4b5563;
        border: 1px solid #e5e7eb;
        background: #fff;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        gap: 0.35rem;
        transition: all 0.15s ease;
    }
    .op-tab-btn:hover { background: #f3f4f6; color: #111827; }
    .op-tab-btn.active {
        background: var(--eco-primary, #16a34a);
        color: #fff;
        border-color: var(--eco-primary, #16a34a);
    }
    .kpi-card { transition: transform 0.2s ease; }
    .kpi-card:hover { transform: translateY(-3px); }
    .doc-chip {
        display: inline-block;
        font-size: 0.74rem;
        background: #f8fafc;
        border: 1px solid #e2e8f0;
        border-radius: 6px;
        padding: 2px 7px;
        color: #334155;
    }
</style>

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- HEADER BAN VẬN HÀNH -->
    <div class="op-hero rounded-4 p-4 p-md-5 mb-4 shadow-sm d-flex flex-wrap justify-content-between align-items-center gap-3">
        <div>
            <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                <span class="badge bg-success text-white">
                    <i class="ri-radar-line me-1"></i>Ban Điều phối &amp; Vận hành (OPERATOR)
                </span>
                <c:if test="${not empty sessionScope.currentUser.staffCode}">
                    <span class="badge bg-white text-dark border">
                        Mã NV: <c:out value="${sessionScope.currentUser.staffCode}" />
                    </span>
                </c:if>
            </div>
            <h1 class="h3 fw-bold mb-1" style="color: var(--eco-dark, #0A5C44);">Trung tâm Điều hành Vận hành</h1>
            <p class="text-secondary small mb-0">
                Kiểm duyệt hồ sơ eKYC/GPLX đối tác, điều phối chiến dịch ưu đãi và phát thông báo vận hành toàn sàn.
            </p>
        </div>

        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/cars" class="btn btn-outline-success btn-sm fw-semibold bg-white">
                <i class="ri-car-line me-1"></i>Giám sát đội xe
            </a>
            <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                <a href="${ctx}/admin/dashboard" class="btn btn-dark btn-sm fw-semibold">
                    <i class="ri-shield-star-line me-1"></i>Sang trang Admin cấp cao
                </a>
            </c:if>
        </div>
    </div>

    <!-- THÔNG BÁO PHẢN HỒI -->
    <c:if test="${param.msg == 'verified'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã phê duyệt hồ sơ đối tác và cấp quyền hoạt động thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'rejected'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4 shadow-sm">
            <i class="ri-close-circle-fill me-1"></i>Đã từ chối hồ sơ. Hệ thống đã gửi yêu cầu bổ sung giấy tờ tới đối tác.
        </div>
    </c:if>
    <c:if test="${param.msg == 'voucher_saved'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-coupon-3-fill me-1"></i>Đã lưu và kích hoạt Voucher mới thành công!
        </div>
    </c:if>
    <c:if test="${param.msg == 'voucher_disabled'}">
        <div class="alert alert-secondary py-2 px-3 small rounded-3 mb-4 shadow-sm">
            <i class="ri-prohibited-line me-1"></i>Đã tạm dừng mã giảm giá theo yêu cầu vận hành.
        </div>
    </c:if>
    <c:if test="${param.msg == 'notified'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4 shadow-sm border-success">
            <i class="ri-megaphone-fill me-1"></i>Đã phát thông báo vận hành tới nhóm người dùng được chọn!
        </div>
    </c:if>

    <!-- KPI VẬN HÀNH -->
    <div class="row g-3 mb-4">
        <div class="col-sm-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm kpi-card h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="small text-secondary fw-semibold">Hồ sơ chờ kiểm duyệt</div>
                    <div class="bg-warning-subtle text-warning-emphasis rounded-circle p-2">
                        <i class="ri-file-user-line"></i>
                    </div>
                </div>
                <div class="fs-3 fw-bold text-dark">${pendingCount}</div>
                <div class="small text-secondary mt-1">CCCD &amp; GPLX Chủ xe / Tài xế</div>
            </div>
        </div>

        <div class="col-sm-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm kpi-card h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="small text-secondary fw-semibold">Đối tác đã kích hoạt</div>
                    <div class="bg-success-subtle text-success rounded-circle p-2">
                        <i class="ri-user-star-line"></i>
                    </div>
                </div>
                <div class="fs-3 fw-bold text-dark">
                    <c:out value="${empty activePartnersCount ? 0 : activePartnersCount}" />
                </div>
                <div class="small text-secondary mt-1">
                    Hồ sơ tài xế: <strong><c:out value="${empty driversCount ? 0 : driversCount}" /></strong>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm kpi-card h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="small text-secondary fw-semibold">Lưu lượng chuyến &amp; đơn</div>
                    <div class="bg-primary-subtle text-primary rounded-circle p-2">
                        <i class="ri-route-line"></i>
                    </div>
                </div>
                <div class="fs-3 fw-bold text-dark">
                    <c:out value="${(empty ordersCount ? 0 : ordersCount) + (empty ridesCount ? 0 : ridesCount)}" />
                </div>
                <div class="small text-secondary mt-1">
                    Thuê xe: <strong><c:out value="${empty ordersCount ? 0 : ordersCount}" /></strong> •
                    Tài xế: <strong><c:out value="${empty ridesCount ? 0 : ridesCount}" /></strong>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm kpi-card h-100">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="small text-secondary fw-semibold">Voucher đang chạy</div>
                    <div class="bg-info-subtle text-info rounded-circle p-2">
                        <i class="ri-ticket-2-line"></i>
                    </div>
                </div>
                <div class="fs-3 fw-bold text-success">${activeVoucherCount}</div>
                <div class="small text-secondary mt-1">Chiến dịch ưu đãi kích hoạt</div>
            </div>
        </div>
    </div>

    <!-- THANH ĐIỀU HƯỚNG NHANH -->
    <div class="d-flex flex-wrap gap-2 mb-4 p-2 bg-white border rounded-pill shadow-sm">
        <a href="#section-kyc" class="op-tab-btn active">
            <i class="ri-shield-check-line"></i>Kiểm duyệt eKYC &amp; GPLX
            <c:if test="${pendingCount > 0}">
                <span class="badge bg-warning text-dark rounded-pill ms-1">${pendingCount}</span>
            </c:if>
        </a>
        <a href="#section-vouchers" class="op-tab-btn">
            <i class="ri-coupon-3-line"></i>Điều phối Voucher
        </a>
        <a href="#section-broadcast" class="op-tab-btn">
            <i class="ri-megaphone-line"></i>Thông báo Vận hành
        </a>
        <a href="#section-scope" class="op-tab-btn">
            <i class="ri-lock-2-line"></i>Phân quyền &amp; Bàn giao Admin
        </a>
    </div>

    <!-- KHU VỰC 1: KIỂM DUYỆT HỒ SƠ ĐỐI TÁC -->
    <section id="section-kyc" class="bg-white border rounded-4 p-4 shadow-sm mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark, #0A5C44);">
                    <i class="ri-user-follow-line text-success me-1"></i>Hàng đợi Kiểm duyệt Hồ sơ Đối tác
                </h5>
                <div class="small text-secondary">
                    Đối chiếu CCCD, hạng bằng lái, thời hạn GPLX và khu vực hoạt động trước khi kích hoạt tài khoản.
                </div>
            </div>
            <span class="badge bg-light text-dark border px-3 py-2">
                Đang chờ: <strong>${pendingCount}</strong> hồ sơ
            </span>
        </div>

        <div class="table-responsive">
            <table class="table table-hover align-middle small mb-0">
                <thead class="table-light">
                    <tr>
                        <th>ID</th>
                        <th>Thông tin Đối tác</th>
                        <th>Vai trò &amp; Khu vực</th>
                        <th>Hồ sơ Pháp lý (CCCD / GPLX)</th>
                        <th>Trạng thái</th>
                        <th class="text-end">Quyết định</th>
                    </tr>
                </thead>
                <tbody>
                    <c:if test="${empty pendingProfiles}">
                        <tr>
                            <td colspan="6" class="text-center py-4 text-secondary">
                                <i class="ri-checkbox-circle-line text-success fs-5 d-block mb-1"></i>
                                Hiện không có hồ sơ đối tác nào đang chờ kiểm duyệt.
                            </td>
                        </tr>
                    </c:if>
                    <c:forEach var="u" items="${pendingProfiles}">
                        <tr>
                            <td class="fw-semibold text-secondary">#<c:out value="${u.id}" /></td>
                            <td>
                                <div class="fw-bold text-dark"><c:out value="${u.fullName}" /></div>
                                <div class="text-secondary"><i class="ri-phone-line me-1"></i><c:out value="${u.phone}" /></div>
                                <c:if test="${not empty u.email}">
                                    <div class="text-secondary" style="font-size: 0.75rem;"><c:out value="${u.email}" /></div>
                                </c:if>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${u.role == 'DRIVER'}">
                                        <span class="badge bg-primary-subtle text-primary border border-primary-subtle">Tài xế (DRIVER)</span>
                                    </c:when>
                                    <c:when test="${u.role == 'OWNER'}">
                                        <span class="badge bg-success-subtle text-success border border-success-subtle">Chủ xe (OWNER)</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-secondary"><c:out value="${u.role}" /></span>
                                    </c:otherwise>
                                </c:choose>
                                <div class="text-secondary mt-1" style="font-size: 0.76rem;">
                                    <i class="ri-map-pin-line text-success"></i>
                                    <c:out value="${empty u.operatingArea ? 'Chưa cập nhật khu vực' : u.operatingArea}" />
                                </div>
                            </td>
                            <td>
                                <div class="d-flex flex-wrap gap-1 mb-1">
                                    <span class="doc-chip">
                                        CCCD: <strong><c:out value="${empty u.idNumber ? 'Chưa nhập' : u.idNumber}" /></strong>
                                    </span>
                                    <span class="doc-chip">
                                        GPLX: <strong><c:out value="${empty u.licenseNumber ? 'Chưa nhập' : u.licenseNumber}" /></strong>
                                        <c:if test="${not empty u.licenseClass}"> (Hạng <c:out value="${u.licenseClass}" />)</c:if>
                                    </span>
                                </div>
                                <div class="text-secondary" style="font-size: 0.75rem;">
                                    Hạn GPLX: <strong><c:out value="${empty u.licenseExpiry ? 'N/A' : u.licenseExpiry}" /></strong>
                                    <c:if test="${not empty u.vehicleInfo}">
                                        • Xe ĐK: <strong><c:out value="${u.vehicleInfo}" /></strong>
                                    </c:if>
                                </div>
                            </td>
                            <td>
                                <div style="font-size: 0.75rem;">
                                    TK: <strong class="${u.approvalStatus == 'PENDING_APPROVAL' ? 'text-warning-emphasis' : 'text-success'}">
                                        <c:out value="${u.approvalStatus}" />
                                    </strong>
                                </div>
                                <div style="font-size: 0.75rem;">
                                    GPLX: <strong class="${u.licenseStatus == 'PENDING_VERIFY' ? 'text-warning-emphasis' : 'text-success'}">
                                        <c:out value="${u.licenseStatus}" />
                                    </strong>
                                </div>
                            </td>
                            <td class="text-end text-nowrap">
                                <form action="${ctx}/operator/dashboard" method="post" class="d-inline"
                                      data-confirm-title="Phê duyệt hồ sơ đối tác?"
                                      data-confirm-msg="Xác nhận thông tin CCCD và GPLX hợp lệ để kích hoạt tài khoản hoạt động?"
                                      data-confirm-btn="Phê duyệt">
                                    <input type="hidden" name="action" value="verifyUser">
                                    <input type="hidden" name="userId" value="${u.id}">
                                    <input type="hidden" name="decision" value="APPROVE">
                                    <button type="submit" class="btn btn-eco btn-sm py-1 px-2">
                                        <i class="ri-check-line me-1"></i>Duyệt
                                    </button>
                                </form>
                                <form action="${ctx}/operator/dashboard" method="post" class="d-inline"
                                      data-confirm-title="Từ chối hồ sơ?"
                                      data-confirm-msg="Từ chối hồ sơ này? Đối tác sẽ nhận thông báo yêu cầu bổ sung giấy tờ."
                                      data-confirm-btn="Từ chối" data-confirm-tone="danger">
                                    <input type="hidden" name="action" value="verifyUser">
                                    <input type="hidden" name="userId" value="${u.id}">
                                    <input type="hidden" name="decision" value="REJECT">
                                    <button type="submit" class="btn btn-outline-danger btn-sm py-1 px-2">Từ chối</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </section>

    <!-- KHU VỰC 2: ĐIỀU PHỐI VOUCHER & PHÁT THÔNG BÁO VẬN HÀNH -->
    <div class="row g-4 mb-4">
        <div class="col-lg-7">
            <section id="section-vouchers" class="bg-white border rounded-4 p-4 shadow-sm h-100">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div>
                        <h5 class="fw-bold mb-0" style="color: var(--eco-dark, #0A5C44);">
                            <i class="ri-coupon-3-line text-success me-1"></i>Mã giảm giá &amp; Ưu đãi Vận hành
                        </h5>
                        <div class="small text-secondary">Kiểm soát mã khuyến mãi đang phát hành cho khách đặt xe</div>
                    </div>
                </div>
                <div class="table-responsive" style="max-height: 440px; overflow-y: auto;">
                    <table class="table table-sm table-hover align-middle small mb-0">
                        <thead class="table-light sticky-top">
                            <tr>
                                <th>Mã &amp; Chiến dịch</th>
                                <th>Mức ưu đãi</th>
                                <th>Điều kiện</th>
                                <th>Trạng thái</th>
                                <th class="text-end">Điều khiển</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:if test="${empty vouchers}">
                                <tr><td colspan="5" class="text-center py-4 text-secondary">Chưa có mã giảm giá nào trên hệ thống.</td></tr>
                            </c:if>
                            <c:forEach var="v" items="${vouchers}">
                                <tr>
                                    <td>
                                        <div class="fw-bold text-success"><c:out value="${v.code}" /></div>
                                        <div class="text-secondary" style="font-size: 0.74rem;"><c:out value="${v.title}" /></div>
                                    </td>
                                    <td>
                                        <span class="fw-semibold">
                                            <fmt:formatNumber value="${empty v.discountValue ? 0 : v.discountValue}" type="number" groupingUsed="true" maxFractionDigits="0" />
                                            <c:choose>
                                                <c:when test="${v.discountType == 'PERCENT'}">%</c:when>
                                                <c:otherwise>đ</c:otherwise>
                                            </c:choose>
                                        </span>
                                        <c:if test="${v.discountType == 'PERCENT' and v.maxDiscount > 0}">
                                            <div class="text-secondary" style="font-size: 0.72rem;">
                                                Tối đa <fmt:formatNumber value="${v.maxDiscount}" type="number" groupingUsed="true" maxFractionDigits="0" />đ
                                            </div>
                                        </c:if>
                                    </td>
                                    <td style="font-size: 0.74rem;">
                                        <div>Đơn từ: <fmt:formatNumber value="${empty v.minOrderAmount ? 0 : v.minOrderAmount}" type="number" groupingUsed="true" maxFractionDigits="0" />đ</div>
                                        <div class="text-secondary">Kênh: <c:out value="${empty v.paymentChannel ? 'ALL' : v.paymentChannel}" /></div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${v.active}">
                                                <span class="badge bg-success-subtle text-success">Đang chạy</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary-subtle text-secondary">Đã tắt</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end">
                                        <c:if test="${v.active}">
                                            <form action="${ctx}/operator/dashboard" method="post" class="m-0"
                                                  data-confirm-title="Tạm dừng Voucher?"
                                                  data-confirm-msg="Ngừng áp dụng mã này cho các đơn đặt xe mới?"
                                                  data-confirm-btn="Tắt mã" data-confirm-tone="danger">
                                                <input type="hidden" name="action" value="disableVoucher">
                                                <input type="hidden" name="code" value="<c:out value='${v.code}' />">
                                                <button type="submit" class="btn btn-outline-danger btn-sm py-0 px-2" style="font-size: 0.75rem;">
                                                    Tắt mã
                                                </button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </section>
        </div>

        <!-- TẠO VOUCHER MỚI & PHÁT THÔNG BÁO -->
        <div class="col-lg-5" id="section-broadcast">
            <div class="bg-white border rounded-4 p-4 shadow-sm h-100">
                <h5 class="fw-bold mb-2" style="color: var(--eco-dark, #0A5C44);">
                    <i class="ri-add-circle-line text-success me-1"></i>Phát hành Voucher mới
                </h5>
                <form action="${ctx}/operator/dashboard" method="post" class="d-grid gap-2 mb-4">
                    <input type="hidden" name="action" value="addVoucher">
                    <div class="row g-2">
                        <div class="col-6">
                            <input type="text" name="code" class="form-control form-control-sm text-uppercase" placeholder="Mã (VD: XANHDI20)" required>
                        </div>
                        <div class="col-6">
                            <input type="text" name="title" class="form-control form-control-sm" placeholder="Tên chiến dịch" required>
                        </div>
                    </div>
                    <div class="row g-2">
                        <div class="col-6">
                            <select name="discountType" class="form-select form-select-sm">
                                <option value="FIXED">Giảm tiền mặt (đ)</option>
                                <option value="PERCENT">Giảm theo phần trăm (%)</option>
                            </select>
                        </div>
                        <div class="col-6">
                            <input type="number" name="discountValue" min="1" step="any" class="form-control form-control-sm" placeholder="Giá trị giảm" required>
                        </div>
                    </div>
                    <div class="row g-2">
                        <div class="col-6">
                            <input type="number" name="maxDiscount" min="0" step="1000" class="form-control form-control-sm" placeholder="Giảm tối đa (đ, nếu %)">
                        </div>
                        <div class="col-6">
                            <input type="number" name="minOrderAmount" value="0" min="0" step="1000" class="form-control form-control-sm" placeholder="Đơn tối thiểu (đ)">
                        </div>
                    </div>
                    <select name="paymentChannel" class="form-select form-select-sm">
                        <option value="ALL">Áp dụng mọi kênh thanh toán</option>
                        <option value="BANK">Chỉ ZaloPay / Chuyển khoản</option>
                        <option value="WALLET">Chỉ Ví XanhDi</option>
                    </select>
                    <button type="submit" class="btn btn-eco btn-sm mt-1 fw-semibold">
                        <i class="ri-save-line me-1"></i>Kích hoạt Voucher
                    </button>
                </form>

                <hr class="my-3">

                <h5 class="fw-bold mb-2" style="color: var(--eco-dark, #0A5C44);">
                    <i class="ri-megaphone-line text-warning me-1"></i>Phát thông báo Vận hành
                </h5>
                <div class="d-flex flex-wrap gap-1 mb-2">
                    <button type="button" class="btn btn-light border btn-sm py-0 px-2 op-tpl-btn" style="font-size: 0.72rem;"
                            data-target="DRIVERS"
                            data-title="Cảnh báo điều phối giờ cao điểm"
                            data-msg="Khu vực trung tâm đang tăng cao nhu cầu đặt xe. Quý tài xế vui lòng bật trực tuyến để nhận chuyến ưu tiên.">
                        + Nhắc tài xế trực tuyến
                    </button>
                    <button type="button" class="btn btn-light border btn-sm py-0 px-2 op-tpl-btn" style="font-size: 0.72rem;"
                            data-target="OWNERS"
                            data-title="Nhắc kiểm tra tình trạng xe trước giao"
                            data-msg="Quý chủ xe vui lòng kiểm tra mức pin/nhiên liệu và giấy tờ xe đầy đủ trước giờ bàn giao cho khách.">
                        + Nhắc chủ xe giao xe
                    </button>
                </div>
                <form action="${ctx}/operator/dashboard" method="post" class="d-grid gap-2">
                    <input type="hidden" name="action" value="sendBroadcast">
                    <select name="targetGroup" id="opBroadcastTarget" class="form-select form-select-sm">
                        <option value="ALL">Tất cả người dùng toàn sàn</option>
                        <option value="CUSTOMERS">Chỉ Khách hàng thuê/đặt xe</option>
                        <option value="DRIVERS">Chỉ Tài xế đối tác</option>
                        <option value="OWNERS">Chỉ Chủ xe tự lái</option>
                    </select>
                    <input type="text" name="title" id="opBroadcastTitle" class="form-control form-control-sm" placeholder="Tiêu đề thông báo" required>
                    <textarea name="message" id="opBroadcastMsg" class="form-control form-control-sm" rows="2" placeholder="Nội dung thông báo vận hành..." required></textarea>
                    <button type="submit" class="btn btn-outline-warning btn-sm mt-1 fw-semibold text-dark">
                        <i class="ri-send-plane-line me-1"></i>Phát thông báo ngay
                    </button>
                </form>
            </div>
        </div>
    </div>

    <!-- KHU VỰC 3: RANH GIỚI THẨM QUYỀN VẬN HÀNH & ADMIN CẤP CAO -->
    <section id="section-scope" class="bg-light border rounded-4 p-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div class="small text-secondary">
                <div class="fw-bold text-dark mb-1">
                    <i class="ri-information-line text-success me-1"></i>Phạm vi quyền hạn Cấp Điều phối &amp; Vận hành (OPERATOR)
                </div>
                <div>
                    Ban Vận hành chịu trách nhiệm kiểm duyệt hồ sơ pháp lý đối tác, điều phối mã khuyến mãi và phát cảnh báo vận hành.
                    Các nghiệp vụ <strong>quyết toán sổ quỹ phí sàn, quét giải ngân ví 24h, hoàn tiền cưỡng bức và phân quyền nhân sự</strong> thuộc thẩm quyền của <strong>Admin cấp cao (ADMIN)</strong>.
                </div>
            </div>
            <div class="text-nowrap small">
                <span class="badge bg-white text-secondary border px-3 py-2">
                    Quỹ tạm giữ toàn sàn: <strong class="text-dark"><fmt:formatNumber value="${empty totalSystemEscrow ? 0 : totalSystemEscrow}" type="number" groupingUsed="true" maxFractionDigits="0" />đ</strong> (Chỉ xem)
                </span>
            </div>
        </div>
    </section>
</main>

<script>
    document.addEventListener("DOMContentLoaded", function () {
        const tabs = document.querySelectorAll('.op-tab-btn');
        tabs.forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                const targetId = this.getAttribute('href');
                if (!targetId || !targetId.startsWith('#')) return;
                e.preventDefault();
                tabs.forEach(function (b) { b.classList.remove('active'); });
                this.classList.add('active');

                const target = document.querySelector(targetId);
                if (target) {
                    const topPos = target.getBoundingClientRect().top + window.scrollY - 90;
                    window.scrollTo({ top: Math.max(0, topPos), behavior: 'smooth' });
                }
            });
        });

        document.querySelectorAll('.op-tpl-btn').forEach(function (tplBtn) {
            tplBtn.addEventListener('click', function () {
                const targetSel = document.getElementById('opBroadcastTarget');
                const titleInp = document.getElementById('opBroadcastTitle');
                const msgInp = document.getElementById('opBroadcastMsg');
                if (targetSel && this.dataset.target) targetSel.value = this.dataset.target;
                if (titleInp && this.dataset.title) titleInp.value = this.dataset.title;
                if (msgInp && this.dataset.msg) msgInp.value = this.dataset.msg;
            });
        });
    });
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />