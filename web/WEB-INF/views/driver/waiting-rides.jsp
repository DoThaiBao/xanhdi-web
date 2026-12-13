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
        cursor: pointer;
        transition: border-color 0.15s ease;
    }
    .drv-photo-slot:hover {
        border-color: var(--eco-primary, #00B86B);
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
                <i class="ri-checkbox-circle-fill me-1"></i>Đã nhận chuyến thành công! Thông tin liên hệ của bạn đã mở cho khách và quyền hủy phía khách đã được khóa.
            </div>
        </c:if>
        <c:if test="${param.rejected == '1'}">
            <div class="alert alert-warning border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-close-circle-line me-1"></i>Đã từ chối đơn chờ. Nếu khách đã thanh toán online, hệ thống đã hoàn 100% về Ví XanhDi của khách.
            </div>
        </c:if>
        <c:if test="${param.started == '1'}">
            <div class="alert alert-info border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-steering-2-fill me-1"></i>Đã xác nhận đón khách &amp; khởi hành chuyến đi!
            </div>
        </c:if>
        <c:if test="${param.completed == '1'}">
            <div class="alert alert-success border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-checkbox-circle-fill me-1"></i>Đã hoàn thành chuyến và cập nhật doanh thu!
            </div>
        </c:if>
        <c:if test="${param.cancelled == '1'}">
            <div class="alert alert-danger border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-close-circle-fill me-1"></i>Đã hủy chuyến thành công. Nếu đơn đã thanh toán online, tiền đã hoàn 100% về Ví XanhDi của khách; đơn tiền mặt không phát sinh hoàn ví.
            </div>
        </c:if>
        <c:if test="${param.actionError == '1'}">
            <div class="alert alert-danger border-0 rounded-3 py-2 px-3 small mb-3">
                <i class="ri-error-warning-fill me-1"></i>Không thể thực hiện thao tác vì trạng thái chuyến đã thay đổi. Vui lòng kiểm tra lại.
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
            <c:if test="${!driverOnline and not empty waitingRides}">
                <div class="alert alert-warning border-0 rounded-3 py-2 px-3 small mb-3">
                    <i class="ri-eye-off-line me-1"></i>Xe đang tạm ẩn khỏi sàn, nhưng bạn vẫn còn đơn chờ xử lý bên dưới.
                </div>
            </c:if>

            <c:choose>
                <c:when test="${!driverOnline and empty waitingRides}">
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
                        <span class="small fw-semibold text-secondary">Đơn thuê xe có tài đang chờ xác nhận</span>
                        <a href="${ctx}/driver/waiting-rides" class="small text-success text-decoration-none fw-semibold">
                            <i class="ri-refresh-line me-1"></i>Làm mới
                        </a>
                    </div>
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="r" items="${waitingRides}">
                            <c:set var="wPaidOnline" value="${r.paidOnline and r.paymentMethod != 'CASH'}" />
                            <div class="drv-card p-3">
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <div>
                                        <div class="drv-fare">
                                            <fmt:formatNumber value="${r.driverNetAmount}" type="number" groupingUsed="true" />đ
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            Thực nhận (tổng cước <fmt:formatNumber value="${r.totalFare}" type="number" groupingUsed="true" />đ)
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.75rem;">
                                            #<c:out value="${r.rideCode}" /> • <c:out value="${r.tripTypeLabel}" /> • ${r.distanceKm} km
                                        </div>
                                    </div>
                                    <div class="text-end">
                                        <span class="badge ${wPaidOnline ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'} rounded-pill px-2 py-1">
                                            <c:choose>
                                                <c:when test="${r.paymentMethod == 'BANK'}">ZaloPay QR</c:when>
                                                <c:otherwise><c:out value="${r.paymentMethodLabel}" /></c:otherwise>
                                            </c:choose>
                                        </span>
                                        <div class="text-secondary mt-1" style="font-size: 0.72rem;">
                                            <i class="ri-time-line me-1"></i><c:out value="${r.pickupTimeFormatted}" />
                                        </div>
                                    </div>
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

                                <c:if test="${not empty r.note}">
                                    <div class="small text-secondary bg-light rounded-3 px-3 py-2 mb-2">
                                        <i class="ri-sticky-note-line me-1"></i>Ghi chú khách: <strong class="text-dark"><c:out value="${r.note}" /></strong>
                                    </div>
                                </c:if>

                                <div class="d-flex justify-content-between align-items-center py-2 px-3 rounded-3 mb-3 small" style="background: var(--eco-bg);">
                                    <span class="fw-semibold text-dark"><i class="ri-user-3-line text-secondary me-1"></i><c:out value="${r.customerName}" /></span>
                                    <span class="text-secondary"><c:out value="${r.customerPhone}" /></span>
                                </div>

                                <div class="row g-2">
                                    <div class="col-4">
                                        <button type="button" class="btn btn-outline-danger w-100 drv-cta js-drv-confirm"
                                                data-action="rejectRide"
                                                data-code="<c:out value='${r.rideCode}' />"
                                                data-title="Từ chối đơn #<c:out value='${r.rideCode}' />?"
                                                data-btn-class="btn-danger"
                                                data-btn-text="Xác nhận từ chối"
                                                data-desc="Từ chối đơn sẽ trừ 3% điểm chuyên cần. ${wPaidOnline ? 'Khách đã thanh toán online sẽ được hoàn 100% về Ví XanhDi.' : 'Đơn tiền mặt sẽ không phát sinh hoàn ví.'}">
                                            Từ chối
                                        </button>
                                    </div>
                                    <div class="col-8">
                                        <button type="button" class="btn btn-eco w-100 drv-cta js-drv-confirm"
                                                data-action="acceptRide"
                                                data-code="<c:out value='${r.rideCode}' />"
                                                data-title="Xác nhận nhận chuyến #<c:out value='${r.rideCode}' />?"
                                                data-btn-class="btn-eco"
                                                data-btn-text="Xác nhận nhận chuyến"
                                                data-desc="Đón lúc ${r.pickupTimeFormatted} (${r.distanceKm} km). Sau khi bạn nhận, thông tin SĐT của bạn sẽ mở cho khách và chỉ bạn mới có quyền hủy chuyến.">
                                            <i class="ri-check-double-line me-1"></i>Nhận đơn ngay
                                        </button>
                                    </div>
                                </div>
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
                            <c:set var="mPaidOnline" value="${m.paidOnline and m.paymentMethod != 'CASH'}" />
                            <div class="drv-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <div>
                                        <span class="fw-bold text-dark">#<c:out value="${m.rideCode}" /></span>
                                        <span class="text-secondary small ms-1">• <c:out value="${m.pickupTimeFormatted}" /></span>
                                    </div>
                                    <span class="badge rounded-pill ${m.status == 'CANCELLED' || m.status == 'REJECTED' ? 'bg-danger-subtle text-danger' : (m.status == 'IN_PROGRESS' ? 'bg-primary-subtle text-primary' : 'bg-success-subtle text-success')} px-2 py-1">
                                        <c:out value="${m.statusLabel}" />
                                    </span>
                                </div>

                                <div class="drv-route mb-2">
                                    <div class="drv-point mb-2">
                                        <span class="drv-pin-start"></span>
                                        <div class="small fw-semibold text-dark"><c:out value="${m.pickupAddress}" /></div>
                                    </div>
                                    <div class="drv-point">
                                        <span class="drv-pin-end"></span>
                                        <div class="small fw-semibold text-dark"><c:out value="${m.dropoffAddress}" /></div>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-between align-items-center small text-secondary mb-2">
                                    <span>
                                        <i class="ri-user-3-line me-1"></i><strong class="text-dark"><c:out value="${m.customerName}" /></strong> - <c:out value="${m.customerPhone}" />
                                    </span>
                                    <span class="badge ${mPaidOnline ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'}">
                                        <c:choose>
                                            <c:when test="${m.paymentMethod == 'BANK'}">ZaloPay QR</c:when>
                                            <c:otherwise><c:out value="${m.paymentMethodLabel}" /></c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>

                                <c:if test="${(m.status == 'CANCELLED' || m.status == 'REJECTED') and not empty m.cancelReason}">
                                    <div class="small text-danger bg-danger-subtle rounded-3 px-3 py-2 mb-2">
                                        <strong>Lý do hủy:</strong> <c:out value="${m.cancelReason}" />
                                    </div>
                                </c:if>

                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pt-2 border-top">
                                    <div>
                                        <div class="fw-bold text-success">
                                            Thực nhận: <fmt:formatNumber value="${m.driverNetAmount}" type="number" groupingUsed="true" />đ
                                        </div>
                                        <div class="text-secondary" style="font-size: 0.72rem;">
                                            Tổng cước: <fmt:formatNumber value="${m.totalFare}" type="number" groupingUsed="true" />đ
                                            <c:if test="${not mPaidOnline}"> • Thu tiền mặt từ khách</c:if>
                                        </div>
                                    </div>

                                    <div class="d-flex flex-wrap gap-2">
                                        <c:if test="${m.status == 'ACCEPTED' or m.status == 'IN_PROGRESS'}">
                                            <a href="tel:${m.customerPhone}" class="btn btn-eco-outline btn-sm py-1 px-3">
                                                <i class="ri-phone-line me-1"></i>Gọi
                                            </a>
                                        </c:if>

                                        <c:if test="${m.status == 'ACCEPTED'}">
                                            <button type="button" class="btn btn-outline-danger btn-sm py-1 px-3 js-drv-open-cancel"
                                                    data-code="<c:out value='${m.rideCode}' />"
                                                    data-online="${mPaidOnline ? '1' : '0'}"
                                                    data-total-fare="${m.totalFare}"
                                                    data-customer="<c:out value='${m.customerName}' />">
                                                <i class="ri-close-circle-line me-1"></i>Hủy chuyến
                                            </button>

                                            <button type="button" class="btn btn-eco btn-sm py-1 px-3 js-drv-confirm"
                                                    data-action="startTrip"
                                                    data-code="<c:out value='${m.rideCode}' />"
                                                    data-title="Bắt đầu chuyến #<c:out value='${m.rideCode}' />?"
                                                    data-btn-class="btn-eco"
                                                    data-btn-text="Xác nhận đã đón khách"
                                                    data-desc="Xác nhận bạn đã đón khách ${m.customerName} và bắt đầu hành trình.">
                                                <i class="ri-play-circle-line me-1"></i>Bắt đầu đón
                                            </button>
                                        </c:if>

                                        <c:if test="${m.status == 'IN_PROGRESS'}">
                                            <button type="button" class="btn btn-eco btn-sm py-1 px-3 js-drv-confirm"
                                                    data-action="completeRide"
                                                    data-code="<c:out value='${m.rideCode}' />"
                                                    data-title="Hoàn thành chuyến #<c:out value='${m.rideCode}' />?"
                                                    data-btn-class="btn-eco"
                                                    data-btn-text="Xác nhận hoàn thành"
                                                    data-desc="${mPaidOnline ? 'Khách đã thanh toán online. Doanh thu thực nhận sẽ được tạm giữ an toàn 24h và cộng về Ví của bạn.' : 'Đây là chuyến TIỀN MẶT. Hãy chắc chắn bạn đã thu đủ tiền mặt từ khách trước khi xác nhận hoàn thành (hệ thống sẽ khấu trừ 10% phí sàn).'}">
                                                <i class="ri-check-double-line me-1"></i>Hoàn thành
                                            </button>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <!-- TAB 3: XE CỦA TÔI (KHÓA THÔNG TIN CỐ ĐỊNH, UPLOAD TRỰC TIẾP TỐI ĐA 3 ẢNH) -->
        <section id="paneVehicle" class="d-none">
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

            <!-- QUẢN LÝ TỐI ĐA 3 ẢNH XE (UPLOAD TRỰC TIẾP TỪ MÁY) -->
            <div class="drv-card p-3">
                <div class="d-flex justify-content-between align-items-center mb-1">
                    <span class="fw-bold text-dark small">
                        <i class="ri-gallery-line text-success me-1"></i>Ảnh thực tế của xe
                    </span>
                    <span class="badge bg-success-subtle text-success rounded-pill" style="font-size: 0.7rem;">Tối đa 3 ảnh</span>
                </div>
                <div class="text-secondary mb-3" style="font-size: 0.75rem;">
                    Nhấn <strong>Upload ảnh</strong> để chọn ảnh từ máy, sau đó bấm <strong>Lưu bộ ảnh xe</strong> để lưu vào hệ thống.
                </div>

                <form id="driverVehiclePhotosForm" action="${ctx}/driver/waiting-rides" method="post" class="d-flex flex-column gap-3" data-no-loader>
                    <input type="hidden" name="action" value="saveVehiclePhotos">

                    <!-- ẢNH 1 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 1 (Ảnh chính - Ngoại thất)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="1" data-no-loader>Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2 drv-pick-photo" id="photoPreviewBox1" data-slot="1" title="Nhấn để chọn ảnh 1">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto1}">
                                    <c:set var="p1Src" value="${vehiclePhoto1}" />
                                    <c:if test="${!p1Src.startsWith('http') and !p1Src.startsWith('/')}">
                                        <c:set var="p1Src" value="${ctx}/${p1Src}" />
                                    </c:if>
                                    <img src="<c:out value='${p1Src}'/>" alt="Ảnh xe 1">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Nhấn để chọn ảnh 1</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="file" class="d-none drv-file-input" id="photoFile1" data-slot="1" accept="image/jpeg,image/png,image/webp">
                        <input type="hidden" name="photo1" id="photoInput1" value="<c:out value='${vehiclePhoto1}'/>">
                        <button type="button" class="btn btn-outline-success btn-sm w-100 fw-semibold drv-pick-photo" data-slot="1" data-no-loader>
                            <i class="ri-upload-cloud-2-line me-1"></i>Upload ảnh 1
                        </button>
                        <div class="small mt-1 text-secondary" id="photoStatus1"></div>
                    </div>

                    <!-- ẢNH 2 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 2 (Nội thất / Khoang khách)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="2" data-no-loader>Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2 drv-pick-photo" id="photoPreviewBox2" data-slot="2" title="Nhấn để chọn ảnh 2">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto2}">
                                    <c:set var="p2Src" value="${vehiclePhoto2}" />
                                    <c:if test="${!p2Src.startsWith('http') and !p2Src.startsWith('/')}">
                                        <c:set var="p2Src" value="${ctx}/${p2Src}" />
                                    </c:if>
                                    <img src="<c:out value='${p2Src}'/>" alt="Ảnh xe 2">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Nhấn để chọn ảnh 2</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="file" class="d-none drv-file-input" id="photoFile2" data-slot="2" accept="image/jpeg,image/png,image/webp">
                        <input type="hidden" name="photo2" id="photoInput2" value="<c:out value='${vehiclePhoto2}'/>">
                        <button type="button" class="btn btn-outline-success btn-sm w-100 fw-semibold drv-pick-photo" data-slot="2" data-no-loader>
                            <i class="ri-upload-cloud-2-line me-1"></i>Upload ảnh 2
                        </button>
                        <div class="small mt-1 text-secondary" id="photoStatus2"></div>
                    </div>

                    <!-- ẢNH 3 -->
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="small fw-semibold text-dark">Ảnh 3 (Cốp xe / Góc khác)</label>
                            <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none drv-clear-photo" data-target="3" data-no-loader>Xóa ảnh</button>
                        </div>
                        <div class="drv-photo-slot mb-2 drv-pick-photo" id="photoPreviewBox3" data-slot="3" title="Nhấn để chọn ảnh 3">
                            <c:choose>
                                <c:when test="${not empty vehiclePhoto3}">
                                    <c:set var="p3Src" value="${vehiclePhoto3}" />
                                    <c:if test="${!p3Src.startsWith('http') and !p3Src.startsWith('/')}">
                                        <c:set var="p3Src" value="${ctx}/${p3Src}" />
                                    </c:if>
                                    <img src="<c:out value='${p3Src}'/>" alt="Ảnh xe 3">
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Nhấn để chọn ảnh 3</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <input type="file" class="d-none drv-file-input" id="photoFile3" data-slot="3" accept="image/jpeg,image/png,image/webp">
                        <input type="hidden" name="photo3" id="photoInput3" value="<c:out value='${vehiclePhoto3}'/>">
                        <button type="button" class="btn btn-outline-success btn-sm w-100 fw-semibold drv-pick-photo" data-slot="3" data-no-loader>
                            <i class="ri-upload-cloud-2-line me-1"></i>Upload ảnh 3
                        </button>
                        <div class="small mt-1 text-secondary" id="photoStatus3"></div>
                    </div>

                    <div id="drvPhotoFormError" class="alert alert-danger py-2 px-3 small rounded-3 d-none mb-0"></div>

                    <button type="submit" id="drvSavePhotosBtn" class="btn btn-eco drv-cta w-100">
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

<!-- MODAL XÁC NHẬN DÙNG CHUNG (NHẬN ĐƠN / TỪ CHỐI / BẮT ĐẦU / HOÀN THÀNH) -->
<div class="modal fade" id="drvActionConfirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/driver/waiting-rides" method="post" id="drvActionConfirmForm">
                <input type="hidden" name="action" id="drvConfirmActionInput">
                <input type="hidden" name="rideCode" id="drvConfirmCodeInput">
                <div class="modal-body text-center p-4">
                    <h6 class="fw-bold text-dark mb-2" id="drvConfirmTitle">Xác nhận thao tác</h6>
                    <p class="small text-secondary mb-3" id="drvConfirmDesc"></p>
                    <div class="d-flex justify-content-center gap-2">
                        <button type="button" class="btn btn-light border btn-sm px-3" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" id="drvConfirmSubmitBtn" class="btn btn-eco btn-sm px-3 fw-semibold">Xác nhận</button>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL TÀI XẾ HỦY CHUYẾN ĐÃ NHẬN (CHỌN LÝ DO + XÁC NHẬN) -->
<div class="modal fade" id="drvCancelRideModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/driver/waiting-rides" method="post" id="drvCancelRideForm">
                <input type="hidden" name="action" value="cancelRide">
                <input type="hidden" name="rideCode" id="drvCancelCodeInput">

                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger">
                        <i class="ri-close-circle-line me-1"></i>Hủy chuyến <span id="drvCancelCodeLabel"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body small d-grid gap-3">
                    <div id="drvCancelRefundInfo" class="alert rounded-3 mb-0"></div>

                    <div>
                        <label class="form-label fw-semibold">Chọn lý do hủy chuyến <span class="text-danger">*</span></label>
                        <select name="reasonCode" id="drvCancelReasonSelect" class="form-select form-select-sm" required>
                            <option value="NO_SHOW">Không thấy khách ra điểm đón quá giờ hẹn</option>
                            <option value="CUSTOMER_CANCELLED">Khách gọi báo không cần đi nữa</option>
                            <option value="WRONG_PICKUP">Sai điểm đón / không liên lạc được với khách</option>
                            <option value="VEHICLE_ISSUE">Xe gặp sự cố đột xuất (-5% chuyên cần)</option>
                            <option value="PERSONAL">Lý do cá nhân từ tài xế (-5% chuyên cần)</option>
                        </select>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Ghi chú chi tiết (tùy chọn)</label>
                        <textarea name="customNote" rows="2" class="form-control form-control-sm"
                                  placeholder="VD: Đã gọi 3 cuộc nhưng khách không nghe máy..."></textarea>
                    </div>
                </div>

                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-light border btn-sm" data-bs-dismiss="modal">Giữ chuyến</button>
                    <button type="submit" id="drvCancelSubmitBtn" class="btn btn-danger btn-sm fw-semibold">Xác nhận hủy chuyến</button>
                </div>
            </form>
        </div>
    </div>
</div>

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

<jsp:include page="/WEB-INF/views/common/footer.jsp" />

<script>
document.addEventListener('DOMContentLoaded', function () {
    const ctxPath = '${ctx}';
    const triggers = document.querySelectorAll('[data-drv-tab]');
    const paneIds = ['paneWaiting', 'paneMyRides', 'paneVehicle', 'paneStats'];

    function activateTab(targetId) {
        paneIds.forEach(function (id) {
            const el = document.getElementById(id);
            if (el) el.classList.toggle('d-none', id !== targetId);
        });
        triggers.forEach(function (btn) {
            btn.classList.toggle('active', btn.dataset.drvTab === targetId);
        });
    }

    triggers.forEach(function (btn) {
        btn.addEventListener('click', function () {
            activateTab(btn.dataset.drvTab);
        });
    });

    // Tự động mở lại đúng tab theo query param
    const urlParams = new URLSearchParams(window.location.search);
    const tabParam = urlParams.get('tab');
    if (tabParam === 'vehicle' || urlParams.get('photoSaved') === '1') {
        activateTab('paneVehicle');
    } else if (tabParam === 'myRides'
            || urlParams.get('accepted') === '1'
            || urlParams.get('rejected') === '1'
            || urlParams.get('started') === '1'
            || urlParams.get('completed') === '1'
            || urlParams.get('cancelled') === '1') {
        activateTab('paneMyRides');
    } else if (tabParam === 'stats') {
        activateTab('paneStats');
    }

    // ===== MODAL XÁC NHẬN DÙNG CHUNG CHO CÁC THAO TÁC CHUYẾN =====
    const confirmModalEl = document.getElementById('drvActionConfirmModal');
    const confirmModal = bootstrap.Modal.getOrCreateInstance(confirmModalEl);
    const confirmActionInput = document.getElementById('drvConfirmActionInput');
    const confirmCodeInput = document.getElementById('drvConfirmCodeInput');
    const confirmTitle = document.getElementById('drvConfirmTitle');
    const confirmDesc = document.getElementById('drvConfirmDesc');
    const confirmSubmitBtn = document.getElementById('drvConfirmSubmitBtn');

    document.querySelectorAll('.js-drv-confirm').forEach(function (btn) {
        btn.addEventListener('click', function () {
            confirmActionInput.value = btn.dataset.action || '';
            confirmCodeInput.value = btn.dataset.code || '';
            confirmTitle.textContent = btn.dataset.title || 'Xác nhận thao tác';
            confirmDesc.textContent = btn.dataset.desc || '';
            confirmSubmitBtn.className = 'btn btn-sm px-3 fw-semibold ' + (btn.dataset.btnClass || 'btn-eco');
            confirmSubmitBtn.textContent = btn.dataset.btnText || 'Xác nhận';
            confirmSubmitBtn.disabled = false;
            confirmModal.show();
        });
    });

    document.getElementById('drvActionConfirmForm').addEventListener('submit', function () {
        confirmSubmitBtn.disabled = true;
        confirmSubmitBtn.textContent = 'Đang xử lý...';
    });

    // ===== MODAL TÀI XẾ HỦY CHUYẾN ĐÃ NHẬN =====
    const drvCancelModalEl = document.getElementById('drvCancelRideModal');
    const drvCancelModal = bootstrap.Modal.getOrCreateInstance(drvCancelModalEl);
    const drvCancelCodeInput = document.getElementById('drvCancelCodeInput');
    const drvCancelCodeLabel = document.getElementById('drvCancelCodeLabel');
    const drvCancelRefundInfo = document.getElementById('drvCancelRefundInfo');
    const drvCancelSubmitBtn = document.getElementById('drvCancelSubmitBtn');

    document.querySelectorAll('.js-drv-open-cancel').forEach(function (btn) {
        btn.addEventListener('click', function () {
            const code = btn.dataset.code || '';
            const online = btn.dataset.online === '1';
            const totalFare = Number(btn.dataset.totalFare || 0);
            const customer = btn.dataset.customer || 'khách hàng';

            drvCancelCodeInput.value = code;
            drvCancelCodeLabel.textContent = '#' + code;

            if (online && totalFare > 0) {
                drvCancelRefundInfo.className = 'alert alert-warning rounded-3 mb-0';
                drvCancelRefundInfo.innerHTML = 'Khách <strong>' + customer + '</strong> đã thanh toán trước <strong>'
                    + totalFare.toLocaleString('vi-VN') + 'đ</strong>. Khi bạn hủy, hệ thống sẽ <strong>hoàn 100% về Ví XanhDi</strong> của khách.';
            } else {
                drvCancelRefundInfo.className = 'alert alert-secondary rounded-3 mb-0';
                drvCancelRefundInfo.innerHTML = 'Chuyến của khách <strong>' + customer + '</strong> thanh toán <strong>Tiền mặt</strong> — khi hủy sẽ không phát sinh hoàn ví.';
            }

            drvCancelSubmitBtn.disabled = false;
            drvCancelSubmitBtn.textContent = 'Xác nhận hủy chuyến';
            drvCancelModal.show();
        });
    });

    document.getElementById('drvCancelRideForm').addEventListener('submit', function () {
        drvCancelSubmitBtn.disabled = true;
        drvCancelSubmitBtn.textContent = 'Đang hủy...';
    });

    // ===== UPLOAD & NÉN ẢNH XE TÀI XẾ =====
    const pendingFiles = { '1': null, '2': null, '3': null };

    function compressImage(file, maxWidth, quality) {
        return new Promise(function (resolve, reject) {
            const reader = new FileReader();
            reader.onload = function (ev) {
                const img = new Image();
                img.onload = function () {
                    let w = img.width;
                    let h = img.height;
                    if (w > maxWidth) {
                        h = Math.round(h * (maxWidth / w));
                        w = maxWidth;
                    }
                    const canvas = document.createElement('canvas');
                    canvas.width = w;
                    canvas.height = h;
                    canvas.getContext('2d').drawImage(img, 0, 0, w, h);
                    canvas.toBlob(function (blob) {
                        if (!blob) return reject(new Error('Không thể nén ảnh.'));
                        const baseName = (file.name || 'vehicle').replace(/\.\w+$/, '');
                        resolve(new File([blob], baseName + '.jpg', { type: 'image/jpeg' }));
                    }, 'image/jpeg', quality);
                };
                img.onerror = function () { reject(new Error('Tệp ảnh không hợp lệ.')); };
                img.src = ev.target.result;
            };
            reader.onerror = function () { reject(new Error('Không thể đọc tệp ảnh.')); };
            reader.readAsDataURL(file);
        });
    }

    document.querySelectorAll('.drv-pick-photo').forEach(function (el) {
        el.addEventListener('click', function () {
            const slot = el.dataset.slot;
            const fileInput = document.getElementById('photoFile' + slot);
            if (fileInput) fileInput.click();
        });
    });

    document.querySelectorAll('.drv-file-input').forEach(function (input) {
        input.addEventListener('change', function () {
            const slot = input.dataset.slot;
            const file = input.files && input.files[0];
            if (!file) return;

            const statusEl = document.getElementById('photoStatus' + slot);
            if (!file.type.startsWith('image/')) {
                if (statusEl) {
                    statusEl.className = 'small mt-1 text-danger';
                    statusEl.textContent = 'Vui lòng chọn đúng tệp ảnh (JPG, PNG, WEBP).';
                }
                input.value = '';
                return;
            }

            pendingFiles[slot] = file;
            const box = document.getElementById('photoPreviewBox' + slot);
            if (box) {
                box.innerHTML = '<img src="' + URL.createObjectURL(file) + '" alt="Ảnh xe ' + slot + '">';
            }
            if (statusEl) {
                statusEl.className = 'small mt-1 text-primary fw-semibold';
                statusEl.innerHTML = '<i class="ri-checkbox-blank-circle-fill me-1" style="font-size:0.5rem;"></i>Đã chọn ảnh mới. Bấm "Lưu bộ ảnh xe" để hoàn tất.';
            }
        });
    });

    document.querySelectorAll('.drv-clear-photo').forEach(function (btn) {
        btn.addEventListener('click', function () {
            const slot = btn.dataset.target;
            pendingFiles[slot] = null;
            const fileInput = document.getElementById('photoFile' + slot);
            const urlInput = document.getElementById('photoInput' + slot);
            const box = document.getElementById('photoPreviewBox' + slot);
            const statusEl = document.getElementById('photoStatus' + slot);

            if (fileInput) fileInput.value = '';
            if (urlInput) urlInput.value = '';
            if (box) box.innerHTML = '<span class="small text-secondary"><i class="ri-image-add-line me-1"></i>Nhấn để chọn ảnh ' + slot + '</span>';
            if (statusEl) {
                statusEl.className = 'small mt-1 text-secondary';
                statusEl.textContent = 'Đã gỡ ảnh. Bấm "Lưu bộ ảnh xe" để cập nhật.';
            }
        });
    });

    const photoForm = document.getElementById('driverVehiclePhotosForm');
    const saveBtn = document.getElementById('drvSavePhotosBtn');
    const errBox = document.getElementById('drvPhotoFormError');

    if (photoForm) {
        photoForm.addEventListener('submit', async function (e) {
            e.preventDefault();
            if (errBox) {
                errBox.classList.add('d-none');
                errBox.textContent = '';
            }
            if (saveBtn) {
                saveBtn.disabled = true;
                saveBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang tải ảnh lên &amp; lưu...';
            }
            if (window.showXanhDiLoader) {
                window.showXanhDiLoader('Đang nén và lưu bộ ảnh xe...');
            }

            try {
                for (const slot of ['1', '2', '3']) {
                    const file = pendingFiles[slot];
                    if (!file) continue;

                    const compressed = await compressImage(file, 1200, 0.82);
                    const fd = new FormData();
                    fd.append('file', compressed);
                    fd.append('targetType', 'DRIVER_VEHICLE');
                    fd.append('targetId', slot);
                    fd.append('replaceOld', 'true');

                    const res = await fetch(ctxPath + '/api/media/upload', {
                        method: 'POST',
                        body: fd
                    });
                    const data = await res.json();
                    if (!data.ok || !data.imageUrl) {
                        throw new Error(data.message || ('Không thể tải lên ảnh ' + slot));
                    }

                    const urlInput = document.getElementById('photoInput' + slot);
                    if (urlInput) urlInput.value = data.imageUrl;
                    pendingFiles[slot] = null;
                }

                HTMLFormElement.prototype.submit.call(photoForm);
            } catch (err) {
                if (window.hideXanhDiLoader) window.hideXanhDiLoader();
                if (saveBtn) {
                    saveBtn.disabled = false;
                    saveBtn.innerHTML = '<i class="ri-save-3-line me-1"></i>Lưu bộ ảnh xe';
                }
                if (errBox) {
                    errBox.textContent = err.message || 'Lỗi khi lưu ảnh xe. Vui lòng thử lại.';
                    errBox.classList.remove('d-none');
                }
            }
        });
    }
});
</script>