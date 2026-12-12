<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="u" value="${sessionScope.currentUser}" />
<c:set var="pageTitle" value="Kênh Tài xế - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<style>
    .drv-shell {
        max-width: 560px;
        margin: 0 auto;
        padding-bottom: 84px;
    }
    .drv-card {
        background: var(--surface, #FFFFFF);
        border: 1px solid var(--border-soft, #DCE8E2);
        border-radius: 16px;
    }
    .drv-dot {
        width: 10px;
        height: 10px;
        border-radius: 50%;
        background: var(--eco-primary, #00B86B);
        display: inline-block;
        flex-shrink: 0;
        box-shadow: 0 0 0 4px rgba(0, 184, 107, 0.16);
    }
    .drv-dot.is-off {
        background: #94a3b8;
        box-shadow: none;
    }
    .drv-mini-stat {
        background: var(--eco-bg, #F6F9F7);
        border: 1px solid var(--border-soft, #DCE8E2);
        border-radius: 12px;
        padding: 10px 12px;
    }
    .drv-seg-bar {
        background: #E9F1ED;
        border-radius: 12px;
        padding: 4px;
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 4px;
    }
    .drv-seg-btn {
        border: none;
        background: transparent;
        color: var(--text-muted, #556B63);
        font-weight: 600;
        font-size: 0.78rem;
        padding: 9px 4px;
        border-radius: 9px;
        transition: all 0.15s ease;
        white-space: nowrap;
    }
    .drv-seg-btn.active {
        background: #FFFFFF;
        color: var(--eco-dark, #063B2C);
        box-shadow: 0 2px 6px rgba(6, 59, 44, 0.08);
    }
    .drv-fare {
        font-size: 1.3rem;
        font-weight: 700;
        color: var(--eco-primary, #00B86B);
        letter-spacing: -0.02em;
    }
    .drv-route {
        position: relative;
        padding-left: 20px;
    }
    .drv-route::before {
        content: "";
        position: absolute;
        left: 5px;
        top: 8px;
        bottom: 8px;
        width: 2px;
        background: var(--border-soft, #DCE8E2);
    }
    .drv-point { position: relative; }
    .drv-pin-start, .drv-pin-end {
        position: absolute;
        left: -19px;
        top: 5px;
        width: 10px;
        height: 10px;
        border-radius: 50%;
    }
    .drv-pin-start { background: var(--eco-primary, #00B86B); }
    .drv-pin-end { background: var(--eco-dark, #063B2C); }
    .drv-cta {
        min-height: 46px;
        font-weight: 600;
        border-radius: 12px;
    }
    .drv-revenue-hero {
        background: var(--eco-dark, #063B2C);
        color: #FFFFFF;
        border-radius: 16px;
        padding: 18px;
    }
    .drv-kpi-box {
        background: var(--surface, #FFFFFF);
        border: 1px solid var(--border-soft, #DCE8E2);
        border-radius: 14px;
        padding: 14px;
        height: 100%;
    }
    .drv-photo-slot {
        width: 100%;
        aspect-ratio: 16 / 10;
        border-radius: 12px;
        border: 1.5px dashed var(--border-soft, #DCE8E2);
        background: var(--eco-bg, #F6F9F7);
        overflow: hidden;
        display: flex;
        align-items: center;
        justify-content: center;
        position: relative;
    }
    .drv-photo-slot img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }
    .drv-bottom-nav {
        position: fixed;
        left: 0;
        right: 0;
        bottom: 0;
        z-index: 1030;
        background: #FFFFFF;
        border-top: 1px solid var(--border-soft, #DCE8E2);
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        padding: 7px 0 calc(7px + env(safe-area-inset-bottom));
    }
    .drv-bottom-item {
        border: none;
        background: transparent;
        color: var(--text-muted, #556B63);
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 2px;
        font-size: 0.7rem;
        font-weight: 600;
        padding: 2px 0;
    }
    .drv-bottom-item i { font-size: 1.2rem; }
    .drv-bottom-item.active { color: var(--eco-primary, #00B86B); }
    @media (min-width: 992px) {
        .drv-shell { padding-bottom: 32px; }
    }
</style>

<main class="container px-3 py-3 flex-grow-1">
    <div class="drv-shell">

        <!-- 1. THẺ TRẠNG THÁI MỞ SÀN VĨNH VIỄN 24/7 -->
        <div class="drv-card p-3 mb-3">
            <div class="d-flex justify-content-between align-items-center gap-2">
                <div class="d-flex align-items-center gap-2 min-w-0">
                    <span class="drv-dot ${driverOnline ? '' : 'is-off'}"></span>
                    <div class="text-truncate">
                        <div class="fw-bold text-dark text-truncate" style="font-size: 0.95rem;">
                            <c:out value="${u.fullName}" />
                        </div>
                        <c:choose>
                            <c:when test="${driverOnline}">
                                <div class="small text-success fw-semibold">
                                    Đang mở trên sàn • Khách đặt được 24/7
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="small text-secondary fw-semibold">
                                    Đang tạm ẩn khỏi sàn
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <form action="${ctx}/driver/waiting-rides" method="post" class="m-0 flex-shrink-0">
                    <input type="hidden" name="action" value="toggleMarket">
                    <input type="hidden" name="online" value="${driverOnline ? '0' : '1'}">
                    <c:choose>
                        <c:when test="${driverOnline}">
                            <button type="submit" class="btn btn-eco-outline btn-sm rounded-pill px-3 py-2">
                                <i class="ri-eye-off-line me-1"></i>Tạm ẩn xe
                            </button>
                        </c:when>
                        <c:otherwise>
                            <button type="submit" class="btn btn-eco btn-sm rounded-pill px-3 py-2">
                                <i class="ri-store-2-line me-1"></i>Mở nhận khách
                            </button>
                        </c:otherwise>
                    </c:choose>
                </form>
            </div>

            <div class="row g-2 mt-2 pt-2 border-top">
                <div class="col-6">
                    <div class="drv-mini-stat">
                        <div class="text-secondary" style="font-size: 0.72rem;">Doanh thu hôm nay</div>
                        <div class="fw-bold text-success fs-6">
                            <fmt:formatNumber value="${driverStats != null ? driverStats.todayRevenue : 0}" type="number" groupingUsed="true" />đ
                        </div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="drv-mini-stat">
                        <div class="text-secondary" style="font-size: 0.72rem;">Chuyến hoàn thành</div>
                        <div class="fw-bold text-dark fs-6">
                            ${driverStats != null ? driverStats.totalCompletedTrips : 0} chuyến
                        </div>
                    </div>
                </div>
            </div>

            <div class="mt-2 d-flex justify-content-between align-items-center text-secondary" style="font-size: 0.72rem;">
                <span>
                    <i class="ri-information-line me-1"></i>
                    ${driverOnline ? 'Xe luôn hiển thị trên sàn cho đến khi bạn tự tắt' : 'Bật lên để khách tìm thấy và đặt thuê xe'}
                </span>
                <c:if test="${not empty driverUpdatedAt}">
                    <span>${driverUpdatedAt}</span>
                </c:if>
            </div>
        </div>

        <!-- THÔNG BÁO PHẢN HỒI -->
        <c:if test="${param.market == 'on'}">
            <div class="alert alert-success border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-checkbox-circle-fill me-1"></i>Xe đã mở trên sàn! Khách hàng có thể đặt thuê bất cứ lúc nào cho đến khi bạn tự tắt.
            </div>
        </c:if>
        <c:if test="${param.market == 'off'}">
            <div class="alert alert-secondary border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-eye-off-line me-1"></i>Đã tạm ẩn xe khỏi sàn thị trường.
            </div>
        </c:if>
        <c:if test="${param.photoSaved == '1'}">
            <div class="alert alert-success border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-checkbox-circle-fill me-1"></i>Đã lưu bộ ảnh xe! Khách hàng có thể lướt xem ngay trên trang đặt xe.
            </div>
        </c:if>
        <c:if test="${param.accepted == '1'}">
            <div class="alert alert-success border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-checkbox-circle-fill me-1"></i>Đã nhận đơn thuê xe thành công!
            </div>
        </c:if>
        <c:if test="${param.completed == '1'}">
            <div class="alert alert-success border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-checkbox-circle-fill me-1"></i>Đã hoàn thành chuyến và cập nhật doanh thu!
            </div>
        </c:if>

        <!-- 2. THANH CHUYỂN TAB 4 MỤC -->
        <div class="drv-seg-bar mb-3">
            <button type="button" class="drv-seg-btn active" data-drv-tab="paneWaiting">
                Đơn chờ (${not empty waitingRides ? waitingRides.size() : 0})
            </button>
            <button type="button" class="drv-seg-btn" data-drv-tab="paneMyRides">
                Của tôi (${not empty myRides ? myRides.size() : 0})
            </button>
            <button type="button" class="drv-seg-btn" data-drv-tab="paneVehicle">
                Xe của tôi
            </button>
            <button type="button" class="drv-seg-btn" data-drv-tab="paneStats">
                Doanh thu
            </button>
        </div>

        <!-- TAB 1: ĐƠN CHỜ XÁC NHẬN -->
        <section id="paneWaiting">
            <c:choose>
                <c:when test="${!driverOnline}">
                    <div class="drv-card p-4 text-center">
                        <i class="ri-eye-off-line text-secondary fs-1 d-block mb-2"></i>
                        <div class="fw-bold text-dark mb-1">Xe đang tạm ẩn khỏi sàn</div>
                        <div class="small text-secondary mb-3">
                            Bật <strong>Mở nhận khách</strong> để xe hiển thị liên tục trên thị trường cho khách đặt thuê.
                        </div>
                        <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                            <input type="hidden" name="action" value="toggleMarket">
                            <input type="hidden" name="online" value="1">
                            <button type="submit" class="btn btn-eco drv-cta px-4">
                                <i class="ri-store-2-line me-1"></i>Mở nhận khách ngay
                            </button>
                        </form>
                    </div>
                </c:when>
                <c:when test="${empty waitingRides}">
                    <div class="drv-card p-5 text-center">
                        <i class="ri-store-2-line text-success fs-1 d-block mb-2"></i>
                        <div class="fw-bold text-dark mb-1">Xe đang hiển thị trên sàn</div>
                        <div class="small text-secondary mb-3">Hiện chưa có đơn đặt mới. Đơn khách đặt sẽ xuất hiện ngay tại đây.</div>
                        <a href="${ctx}/driver/waiting-rides" class="btn btn-eco-outline btn-sm rounded-pill px-4">
                            <i class="ri-refresh-line me-1"></i>Làm mới
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="d-flex justify-content-between align-items-center mb-2 px-1">
                        <span class="small fw-semibold text-secondary">Đơn thuê xe có tài đang chờ</span>
                        <a href="${ctx}/driver/waiting-rides" class="small text-success text-decoration-none fw-semibold">
                            <i class="ri-refresh-line me-1"></i>Làm mới
                        </a>
                    </div>
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="r" items="${waitingRides}">
                            <div class="drv-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <div>
                                        <div class="drv-fare">
                                            <fmt:formatNumber value="${r.estimatedFare}" type="number" groupingUsed="true" />đ
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.76rem;">
                                            #<c:out value="${r.bookingCode}" /> • <c:out value="${r.distanceKm}" /> km
                                        </div>
                                    </div>
                                    <span class="spec-chip">
                                        <c:out value="${not empty r.vehicleTier ? r.vehicleTier : 'Xe có tài'}" />
                                    </span>
                                </div>

                                <div class="drv-route mb-3">
                                    <div class="drv-point mb-2">
                                        <span class="drv-pin-start"></span>
                                        <div class="text-secondary" style="font-size: 0.72rem;">Điểm đón</div>
                                        <div class="fw-semibold text-dark small"><c:out value="${r.pickupAddress}" /></div>
                                    </div>
                                    <div class="drv-point">
                                        <span class="drv-pin-end"></span>
                                        <div class="text-secondary" style="font-size: 0.72rem;">Điểm đến</div>
                                        <div class="fw-semibold text-dark small"><c:out value="${r.dropoffAddress}" /></div>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-between align-items-center py-2 px-3 rounded-3 mb-3 small" style="background: var(--eco-bg);">
                                    <span class="fw-semibold text-dark"><i class="ri-user-3-line text-secondary me-1"></i><c:out value="${r.customerName}" /></span>
                                    <span class="text-secondary"><c:out value="${r.customerPhone}" /></span>
                                </div>

                                <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                    <input type="hidden" name="action" value="acceptRide">
                                    <input type="hidden" name="bookingCode" value="${r.bookingCode}">
                                    <button type="submit" class="btn btn-eco w-100 drv-cta">
                                        <i class="ri-check-double-line me-1"></i>Nhận đơn ngay
                                    </button>
                                </form>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <!-- TAB 2: CHUYẾN CỦA TÔI -->
        <section id="paneMyRides" class="d-none">
            <c:choose>
                <c:when test="${empty myRides}">
                    <div class="drv-card p-5 text-center">
                        <i class="ri-route-line text-secondary fs-1 d-block mb-2"></i>
                        <div class="fw-bold text-dark mb-1">Chưa có chuyến nào</div>
                        <div class="small text-secondary">Các đơn bạn đã nhận sẽ hiển thị tại đây.</div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="m" items="${myRides}">
                            <div class="drv-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="fw-bold text-dark">#<c:out value="${m.bookingCode}" /></span>
                                    <span class="spec-chip"><c:out value="${m.status}" /></span>
                                </div>
                                <div class="drv-route mb-3">
                                    <div class="drv-point mb-2">
                                        <span class="drv-pin-start"></span>
                                        <div class="small fw-semibold text-dark"><c:out value="${m.pickupAddress}" /></div>
                                    </div>
                                    <div class="drv-point">
                                        <span class="drv-pin-end"></span>
                                        <div class="small fw-semibold text-dark"><c:out value="${m.dropoffAddress}" /></div>
                                    </div>
                                </div>
                                <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                                    <div class="fw-bold text-success">
                                        <fmt:formatNumber value="${m.estimatedFare}" type="number" groupingUsed="true" />đ
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="tel:${m.customerPhone}" class="btn btn-eco-outline btn-sm py-1 px-3">
                                            <i class="ri-phone-line me-1"></i>Gọi
                                        </a>
                                        <c:if test="${m.status != 'COMPLETED' and m.status != 'CANCELLED'}">
                                            <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                                <input type="hidden" name="action" value="completeRide">
                                                <input type="hidden" name="bookingCode" value="${m.bookingCode}">
                                                <button type="submit" class="btn btn-eco btn-sm py-1 px-3">Hoàn thành</button>
                                            </form>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <!-- TAB 3: XE CỦA TÔI (KHÓA THÔNG TIN CỐ ĐỊNH, CHỈ THÊM/SỬA TỐI ĐA 3 ẢNH) -->
        <section id="paneVehicle" class="d-none">
            <!-- THÔNG TIN XE ĐÃ KHÓA CỐ ĐỊNH -->
            <div class="drv-card p-3 mb-3">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="fw-bold text-dark small">
                        <i class="ri-car-line text-success me-1"></i>Thông tin xe đăng ký
                    </span>
                    <span class="badge bg-secondary-subtle text-secondary rounded-pill" style="font-size: 0.7rem;">
                        <i class="ri-lock-line me-1"></i>Khóa mặc định
                    </span>
                </div>

                <div class="small">
                    <div class="d-flex justify-content-between py-2 border-top">
                        <span class="text-secondary">Tên xe</span>
                        <strong class="text-dark"><c:out value="${driverProfile != null ? driverProfile.vehicleName : 'Xe đăng ký theo hồ sơ'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-top">
                        <span class="text-secondary">Phân khúc</span>
                        <strong class="text-dark"><c:out value="${driverProfile != null ? driverProfile.vehicleClassLabel : 'Xe có tài'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-top">
                        <span class="text-secondary">Số chỗ ngồi</span>
                        <strong class="text-dark">${driverProfile != null ? driverProfile.seats : 4} chỗ</strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-top">
                        <span class="text-secondary">Biển số xe</span>
                        <strong class="text-dark"><c:out value="${driverProfile != null ? driverProfile.licensePlate : 'Đã xác minh'}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between py-2 border-top">
                        <span class="text-secondary">Khu vực hoạt động</span>
                        <strong class="text-dark"><c:out value="${driverProfile != null ? driverProfile.provinceName : 'Toàn quốc'}" /></strong>
                    </div>
                </div>

                <div class="mt-2 pt-2 border-top text-secondary" style="font-size: 0.73rem;">
                    <i class="ri-shield-keyhole-line me-1"></i>Thông tin xe được khóa cố định theo hồ sơ duyệt. Liên hệ CSKH nếu bạn đổi xe mới.
                </div>
            </div>

            <!-- QUẢN LÝ TỐI ĐA 3 ẢNH XE -->
            <div class="drv-card p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="fw-bold text-dark small">
                        <i class="ri-gallery-line text-success me-1"></i>Ảnh thực tế của xe
                    </span>
                    <span class="badge bg-success-subtle text-success rounded-pill" style="font-size: 0.7rem;">Tối đa 3 ảnh</span>
                </div>
                <div class="text-secondary mb-3" style="font-size: 0.75rem;">
                    Khách hàng sẽ lướt xem tối đa 3 ảnh này khi chọn xe của bạn.
                </div>

                <form action="${ctx}/driver/waiting-rides" method="post" class="d-flex flex-column gap-3">
                    <input type="hidden" name="action" value="saveVehiclePhotos">

                    <!-- ẢNH 1 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 1 (Ảnh chính - Ngoại thất)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="1">Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2" id="photoPreviewBox1">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto1}">
                                    <img src="<c:out value='${vehiclePhoto1}'/>" alt="Ảnh xe 1">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Chưa có ảnh 1</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="url" name="photo1" id="photoInput1" class="form-control form-control-sm drv-photo-input" data-slot="1"
                               value="<c:out value='${vehiclePhoto1}'/>" placeholder="Dán đường dẫn ảnh 1 (https://...)">
                    </div>

                    <!-- ẢNH 2 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 2 (Nội thất / Khoang khách)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="2">Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2" id="photoPreviewBox2">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto2}">
                                    <img src="<c:out value='${vehiclePhoto2}'/>" alt="Ảnh xe 2">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Chưa có ảnh 2</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="url" name="photo2" id="photoInput2" class="form-control form-control-sm drv-photo-input" data-slot="2"
                               value="<c:out value='${vehiclePhoto2}'/>" placeholder="Dán đường dẫn ảnh 2 (https://...)">
                    </div>

                    <!-- ẢNH 3 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 3 (Cốp xe / Góc khác)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="3">Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2" id="photoPreviewBox3">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto3}">
                                    <img src="<c:out value='${vehiclePhoto3}'/>" alt="Ảnh xe 3">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Chưa có ảnh 3</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="url" name="photo3" id="photoInput3" class="form-control form-control-sm drv-photo-input" data-slot="3"
                               value="<c:out value='${vehiclePhoto3}'/>" placeholder="Dán đường dẫn ảnh 3 (https://...)">
                    </div>

                    <button type="submit" class="btn btn-eco drv-cta w-100">
                        <i class="ri-save-3-line me-1"></i>Lưu bộ ảnh xe
                    </button>
                </form>
            </div>
        </section>

        <!-- TAB 4: DOANH THU & NĂNG SUẤT -->
        <section id="paneStats" class="d-none">
            <div class="drv-revenue-hero mb-3">
                <div class="d-flex justify-content-between align-items-start mb-2">
                    <div>
                        <div class="small" style="opacity: 0.8;">Doanh thu tháng này</div>
                        <div class="fs-3 fw-bold" style="color: #5CF2A9;">
                            <fmt:formatNumber value="${driverStats != null ? driverStats.monthRevenue : 0}" type="number" groupingUsed="true" />đ
                        </div>
                    </div>
                    <a href="${ctx}/wallet" class="btn btn-sm rounded-pill px-3 fw-semibold" style="background: rgba(255,255,255,0.14); color: #fff;">
                        <i class="ri-wallet-3-line me-1"></i>Ví của tôi
                    </a>
                </div>

                <div class="row g-2 pt-2 mt-2" style="border-top: 1px solid rgba(255,255,255,0.14);">
                    <div class="col-4">
                        <div style="font-size: 0.7rem; opacity: 0.75;">Hôm nay</div>
                        <div class="fw-semibold small">
                            <fmt:formatNumber value="${driverStats != null ? driverStats.todayRevenue : 0}" type="number" groupingUsed="true" />đ
                        </div>
                    </div>
                    <div class="col-4">
                        <div style="font-size: 0.7rem; opacity: 0.75;">7 ngày qua</div>
                        <div class="fw-semibold small">
                            <fmt:formatNumber value="${driverStats != null ? driverStats.weekRevenue : 0}" type="number" groupingUsed="true" />đ
                        </div>
                    </div>
                    <div class="col-4">
                        <div style="font-size: 0.7rem; opacity: 0.75;">Số dư ví</div>
                        <div class="fw-semibold small">
                            <fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ
                        </div>
                    </div>
                </div>
            </div>

            <div class="row g-2">
                <div class="col-6">
                    <div class="drv-kpi-box">
                        <div class="text-secondary small mb-1"><i class="ri-taxi-line text-success me-1"></i>Chuyến hôm nay</div>
                        <div class="fs-4 fw-bold text-dark">${driverStats != null ? driverStats.todayTrips : 0}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="drv-kpi-box">
                        <div class="text-secondary small mb-1"><i class="ri-check-double-line text-success me-1"></i>Tổng hoàn thành</div>
                        <div class="fs-4 fw-bold text-dark">${driverStats != null ? driverStats.totalCompletedTrips : 0}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="drv-kpi-box">
                        <div class="text-secondary small mb-1"><i class="ri-line-chart-line text-success me-1"></i>Tỷ lệ hoàn thành</div>
                        <div class="fs-4 fw-bold text-success">${driverStats != null ? driverStats.completionRate : 100}%</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="drv-kpi-box">
                        <div class="text-secondary small mb-1"><i class="ri-star-fill text-warning me-1"></i>Đánh giá TB</div>
                        <div class="fs-4 fw-bold text-dark">${driverStats != null ? driverStats.avgRating : 5.0} ★</div>
                    </div>
                </div>
            </div>
        </section>

    </div>
</main>

<!-- THANH ĐIỀU HƯỚNG ĐÁY CHO MOBILE -->
<nav class="drv-bottom-nav d-lg-none">
    <button type="button" class="drv-bottom-item active" data-drv-tab="paneWaiting">
        <i class="ri-store-2-line"></i>
        <span>Đơn chờ</span>
    </button>
    <button type="button" class="drv-bottom-item" data-drv-tab="paneMyRides">
        <i class="ri-route-line"></i>
        <span>Của tôi</span>
    </button>
    <button type="button" class="drv-bottom-item" data-drv-tab="paneVehicle">
        <i class="ri-car-line"></i>
        <span>Xe của tôi</span>
    </button>
    <button type="button" class="drv-bottom-item" data-drv-tab="paneStats">
        <i class="ri-bar-chart-grouped-line"></i>
        <span>Doanh thu</span>
    </button>
</nav>

<script>
(function () {
    const triggers = document.querySelectorAll("[data-drv-tab]");
    const paneIds = ["paneWaiting", "paneMyRides", "paneVehicle", "paneStats"];

    function openTab(targetId) {
        paneIds.forEach(function (id) {
            const el = document.getElementById(id);
            if (el) el.classList.toggle("d-none", id !== targetId);
        });
        triggers.forEach(function (btn) {
            btn.classList.toggle("active", btn.getAttribute("data-drv-tab") === targetId);
        });
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    triggers.forEach(function (btn) {
        btn.addEventListener("click", function () {
            openTab(btn.getAttribute("data-drv-tab"));
        });
    });

    const params = new URLSearchParams(window.location.search);
    if (params.get("tab") === "vehicle") {
        openTab("paneVehicle");
    }

    function updatePreview(slot, url) {
        const box = document.getElementById("photoPreviewBox" + slot);
        if (!box) return;
        const clean = (url || "").trim();
        if (clean) {
            box.innerHTML = '<img src="' + clean.replace(/"/g, "&quot;") + '" alt="Ảnh xe ' + slot + '">';
        } else {
            box.innerHTML = '<span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Chưa có ảnh ' + slot + '</span>';
        }
    }

    document.querySelectorAll(".drv-photo-input").forEach(function (inp) {
        inp.addEventListener("input", function () {
            updatePreview(inp.dataset.slot, inp.value);
        });
    });

    document.querySelectorAll(".drv-clear-photo").forEach(function (btn) {
        btn.addEventListener("click", function () {
            const slot = btn.dataset.target;
            const inp = document.getElementById("photoInput" + slot);
            if (inp) inp.value = "";
            updatePreview(slot, "");
        });
    });
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />