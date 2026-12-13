<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="${driver.vehicleName} - Đặt xe có tài xế | XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<!-- LEAFLET CSS CHO BẢN ĐỒ TƯƠNG TÁC -->
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />

<style>
    .addr-suggest-wrap { position: relative; }
    .addr-suggest-list {
        position: absolute; top: 100%; left: 0; right: 0; z-index: 1050;
        background: #fff; border: 1px solid var(--border-soft);
        border-radius: 12px; box-shadow: 0 10px 28px rgba(0,0,0,0.12);
        max-height: 240px; overflow-y: auto; margin-top: 4px;
    }
    .addr-suggest-item {
        padding: 10px 14px; font-size: 0.85rem; cursor: pointer;
        border-bottom: 1px solid #f1f5f9; display: flex; gap: 8px; align-items: flex-start;
    }
    .addr-suggest-item:last-child { border-bottom: none; }
    .addr-suggest-item:hover { background: #f0fdf4; color: var(--eco-dark); }
    .route-status-box {
        border-radius: 14px; padding: 12px 14px; font-size: 0.85rem;
        border: 1px solid var(--border-soft); background: #f8fafc;
    }
    .route-status-box.is-valid { background: #f0fdf4; border-color: #86efac; color: #166534; }
    .route-status-box.is-error { background: #fef2f2; border-color: #fca5a5; color: #991b1b; }
    .pay-card {
        border: 1.5px solid var(--border-soft); border-radius: 14px;
        padding: 12px 14px; cursor: pointer; transition: all 0.15s ease;
    }
    .pay-card:has(input:checked) { border-color: var(--eco-primary); background: #f0fdf4; }
    .zlp-qr-frame {
        display: inline-block; padding: 14px; background: #fff;
        border: 2px solid #0068ff; border-radius: 18px;
        box-shadow: 0 10px 24px rgba(0, 104, 255, 0.12);
    }

    /* KHUNG BẢN ĐỒ GOOGLE MAPS TƯƠNG TÁC */
    .ride-map-card {
        border: 1.5px solid var(--border-soft);
        border-radius: 16px;
        overflow: hidden;
        background: #fff;
    }
    .ride-map-toolbar {
        background: #f8fafc;
        border-bottom: 1px solid var(--border-soft);
        padding: 10px 12px;
        display: flex;
        flex-wrap: wrap;
        gap: 6px;
        align-items: center;
        justify-content: space-between;
    }
    .map-mode-btn {
        font-size: 0.78rem;
        font-weight: 600;
        border-radius: 999px;
        padding: 5px 11px;
        border: 1px solid var(--border-soft);
        background: #fff;
        color: #334155;
        transition: all 0.15s ease;
    }
    .map-mode-btn:hover { background: #f1f5f9; }
    .map-mode-btn.active-pickup {
        background: #00b86b;
        border-color: #00b86b;
        color: #fff;
        box-shadow: 0 2px 8px rgba(0, 184, 107, 0.3);
    }
    .map-mode-btn.active-dropoff {
        background: #dc2626;
        border-color: #dc2626;
        color: #fff;
        box-shadow: 0 2px 8px rgba(220, 38, 38, 0.28);
    }
    .map-mode-btn.active-layer {
        background: #063b2c;
        border-color: #063b2c;
        color: #fff;
    }
    .ride-map-canvas {
        width: 100%;
        height: 310px;
        z-index: 1;
    }
    .ride-map-canvas.pin-cursor {
        cursor: crosshair !important;
    }
    .ride-map-canvas.pin-cursor .leaflet-grab {
        cursor: crosshair !important;
    }
    .ride-map-banner {
        font-size: 0.78rem;
        padding: 7px 12px;
        background: #f0fdf4;
        color: #166534;
        border-bottom: 1px solid #dcfce7;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 8px;
    }
    .ride-map-banner.mode-dropoff {
        background: #fef2f2;
        color: #991b1b;
        border-bottom-color: #fee2e2;
    }
    .xanhdi-pin {
        width: 30px;
        height: 30px;
        border-radius: 50% 50% 50% 0;
        transform: rotate(-45deg);
        display: flex;
        align-items: center;
        justify-content: center;
        border: 2.5px solid #fff;
        box-shadow: 0 4px 10px rgba(0,0,0,0.28);
    }
    .xanhdi-pin span {
        transform: rotate(45deg);
        color: #fff;
        font-weight: 800;
        font-size: 0.72rem;
        line-height: 1;
    }
    .xanhdi-pin.pin-pickup { background: #00b86b; }
    .xanhdi-pin.pin-dropoff { background: #dc2626; }
</style>

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="mb-3">
        <a href="${ctx}/ride/book" class="text-decoration-none small text-secondary fw-medium">
            <i class="ri-arrow-left-line me-1"></i>Quay lại danh sách tài xế
        </a>
    </div>

    <div class="row g-4 align-items-start">
        <!-- CỘT TRÁI: HÌNH ẢNH & THÔNG TIN TÀI XẾ -->
        <div class="col-lg-5">
            <div class="bg-white border rounded-4 overflow-hidden shadow-sm" style="border-color: var(--border-soft) !important;">
                <c:choose>
                    <c:when test="${not empty driver.galleryPhotos and driver.galleryPhotos.size() > 1}">
                        <div id="driverPhotoCarousel" class="carousel slide" data-bs-ride="carousel">
                            <div class="carousel-inner">
                                <c:forEach var="photo" items="${driver.galleryPhotos}" varStatus="st">
                                    <div class="carousel-item ${st.first ? 'active' : ''}">
                                        <img src="${photo}" class="d-block w-100" style="height: 260px; object-fit: cover;" alt="${driver.vehicleName}">
                                    </div>
                                </c:forEach>
                            </div>
                            <button class="carousel-control-prev" type="button" data-bs-target="#driverPhotoCarousel" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon"></span>
                            </button>
                            <button class="carousel-control-next" type="button" data-bs-target="#driverPhotoCarousel" data-bs-slide="next">
                                <span class="carousel-control-next-icon"></span>
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <img src="${driver.thumbnail}" class="w-100" style="height: 260px; object-fit: cover;" alt="${driver.vehicleName}">
                    </c:otherwise>
                </c:choose>

                <div class="p-4">
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                        <c:if test="${driver.electric}">
                            <span class="badge bg-success-subtle text-success rounded-pill px-3 py-1">
                                <i class="ri-flashlight-fill me-1"></i>Xe điện -15%
                            </span>
                        </c:if>
                        <span class="badge bg-light text-dark border rounded-pill px-3 py-1">
                            <i class="ri-map-pin-2-line text-success me-1"></i><c:out value="${driver.provinceName}" />
                        </span>
                    </div>

                    <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);"><c:out value="${driver.vehicleName}" /></h1>
                    <p class="small text-secondary mb-3">
                        <strong class="text-dark"><c:out value="${driver.shortName}" /></strong>
                        • ${driver.seats} chỗ • ${driver.experienceYears} năm kinh nghiệm • Biển <c:out value="${driver.maskedPlate}" />
                    </p>

                    <div class="row g-2 text-center mb-3">
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="fw-bold text-dark"><i class="ri-star-fill text-warning me-1"></i>${driver.avgRating}</div>
                                <div class="text-secondary" style="font-size: 0.72rem;">Đánh giá (${driver.ratingCount})</div>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="fw-bold text-success">${driver.diligenceScore}%</div>
                                <div class="text-secondary" style="font-size: 0.72rem;">Chuyên cần</div>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-2 rounded-3 bg-light">
                                <div class="fw-bold text-dark">${driver.completedTrips}</div>
                                <div class="text-secondary" style="font-size: 0.72rem;">Chuyến hoàn tất</div>
                            </div>
                        </div>
                    </div>

                    <c:if test="${not empty driver.bio}">
                        <p class="small text-secondary mb-3"><c:out value="${driver.bio}" /></p>
                    </c:if>

                    <div class="p-3 rounded-3 small" style="background: #f8fafc; border: 1px dashed var(--border-soft);">
                        <div class="fw-semibold text-dark mb-1"><i class="ri-shield-check-line text-success me-1"></i>Quy định đặt &amp; hủy chuyến</div>
                        <ul class="text-secondary mb-0 ps-3" style="font-size: 0.8rem;">
                            <li>Quãng đường được hệ thống tự động đo theo tuyến đường ô tô thực tế.</li>
                            <li>Khách hàng chỉ được hủy chuyến <strong>khi tài xế chưa nhận</strong>. Sau khi tài xế xác nhận nhận chuyến, chỉ tài xế mới có quyền hủy.</li>
                            <li>Thanh toán <strong>Ví XanhDi / ZaloPay QR</strong> khi hủy hợp lệ được hoàn 100% về Ví. Thanh toán <strong>Tiền mặt</strong> hủy không hoàn ví.</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: FORM ĐẶT CHUYẾN + BẢN ĐỒ GOOGLE MAPS CHỌN GHIM -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h2 class="h5 fw-bold mb-1" style="color: var(--eco-dark);">Đặt chuyến xe với tài xế</h2>
                <p class="small text-secondary mb-4">
                    Gõ tìm địa chỉ hoặc bật <strong>chế độ ghim trực tiếp trên bản đồ</strong> để chọn chính xác điểm đón &amp; điểm đến.
                </p>

                <c:if test="${not empty rideError}">
                    <div class="alert alert-danger rounded-3 small d-flex align-items-center gap-2 mb-3">
                        <i class="ri-error-warning-fill fs-5"></i>
                        <span><c:out value="${rideError}" /></span>
                    </div>
                </c:if>

                <div id="clientAlertBox" class="alert alert-danger rounded-3 small d-none mb-3"></div>

                <c:if test="${isSelfDriver}">
                    <div class="alert alert-warning rounded-3 small mb-3">
                        Bạn đang đăng nhập bằng chính tài khoản tài xế này nên không thể tự đặt chuyến.
                    </div>
                </c:if>

                <form action="${ctx}/ride/detail" method="post" id="directBookingForm" autocomplete="off" data-no-loader>
                    <input type="hidden" name="driverId" value="${driver.id}">
                    <input type="hidden" name="pickupLat" id="pickupLat">
                    <input type="hidden" name="pickupLng" id="pickupLng">
                    <input type="hidden" name="dropoffLat" id="dropoffLat">
                    <input type="hidden" name="dropoffLng" id="dropoffLng">
                    <input type="hidden" name="distanceKm" id="verifiedDistanceKmInput" value="">

                    <div class="row g-3 mb-3">
                        <div class="col-md-6 eco-input-group">
                            <label>Loại chuyến</label>
                            <select name="tripType" id="tripTypeSelect" class="form-select">
                                <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                                <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15%)</option>
                                <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                            </select>
                        </div>
                        <div class="col-md-6 eco-input-group">
                            <label>Giờ đón (tối thiểu sau 30 phút)</label>
                            <input type="datetime-local" name="pickupTime" id="pickupTimeInput" class="form-control" value="${selectedTimeISO}" required>
                        </div>
                    </div>

                    <!-- ĐIỂM ĐÓN -->
                    <div class="mb-3 eco-input-group addr-suggest-wrap">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-1">
                            <label class="mb-0">
                                <span class="badge rounded-pill text-bg-success me-1">A</span>Điểm đón <span class="text-danger">*</span>
                            </label>
                            <div class="d-flex gap-3">
                                <button type="button" id="btnPinPickupShortcut" class="btn btn-link btn-sm p-0 text-primary text-decoration-none fw-semibold" style="font-size: 0.78rem;">
                                    <i class="ri-map-pin-add-line me-1"></i>Ghim trên bản đồ
                                </button>
                                <button type="button" id="btnUseMyGps" class="btn btn-link btn-sm p-0 text-success text-decoration-none fw-semibold" style="font-size: 0.78rem;">
                                    <i class="ri-crosshair-2-line me-1"></i>Vị trí hiện tại
                                </button>
                            </div>
                        </div>
                        <input type="text" name="pickupAddress" id="pickupAddressInput" class="form-control"
                               placeholder="Nhập địa chỉ đón hoặc chấm ghim trên bản đồ bên dưới..." required>
                        <div id="pickupSuggestList" class="addr-suggest-list d-none"></div>
                    </div>

                    <!-- ĐIỂM ĐẾN -->
                    <div class="mb-3 eco-input-group addr-suggest-wrap">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-1">
                            <label class="mb-0">
                                <span class="badge rounded-pill text-bg-danger me-1">B</span>Điểm đến <span class="text-danger">*</span>
                            </label>
                            <button type="button" id="btnPinDropoffShortcut" class="btn btn-link btn-sm p-0 text-danger text-decoration-none fw-semibold" style="font-size: 0.78rem;">
                                <i class="ri-map-pin-add-line me-1"></i>Ghim trên bản đồ
                            </button>
                        </div>
                        <input type="text" name="dropoffAddress" id="dropoffAddressInput" class="form-control"
                               placeholder="Nhập địa chỉ trả khách hoặc chấm ghim trên bản đồ bên dưới..." required>
                        <div id="dropoffSuggestList" class="addr-suggest-list d-none"></div>
                    </div>

                    <!-- BẢN ĐỒ GOOGLE MAPS TƯƠNG TÁC + CHẾ ĐỘ CHỌN GHIM -->
                    <div class="ride-map-card mb-3">
                        <div class="ride-map-toolbar">
                            <div class="d-flex flex-wrap gap-1 align-items-center">
                                <button type="button" id="btnModePickup" class="map-mode-btn">
                                    <i class="ri-map-pin-2-fill me-1"></i>Ghim đón (A)
                                </button>
                                <button type="button" id="btnModeDropoff" class="map-mode-btn">
                                    <i class="ri-flag-2-fill me-1"></i>Ghim đến (B)
                                </button>
                                <button type="button" id="btnModeOff" class="map-mode-btn d-none">
                                    <i class="ri-hand me-1"></i>Xong
                                </button>
                            </div>
                            <div class="d-flex gap-1 align-items-center">
                                <button type="button" id="btnToggleMapStyle" class="map-mode-btn" title="Chuyển bản đồ đường phố / vệ tinh">
                                    <i class="ri-earth-line me-1"></i>Vệ tinh
                                </button>
                                <a id="btnOpenGoogleMapsDir" href="#" target="_blank" rel="noopener noreferrer"
                                   class="map-mode-btn text-decoration-none d-none" title="Mở đối chiếu trên Google Maps">
                                    <i class="ri-external-link-line me-1"></i>Google Maps
                                </a>
                            </div>
                        </div>

                        <div id="mapPinBanner" class="ride-map-banner d-none">
                            <span id="mapPinBannerText"></span>
                            <button type="button" id="btnClosePinBanner" class="btn btn-sm btn-link p-0 text-reset text-decoration-none fw-semibold" style="font-size: 0.76rem;">Tắt ghim</button>
                        </div>

                        <div id="rideBookingMap" class="ride-map-canvas"></div>

                        <div class="px-3 py-2 bg-light border-top d-flex flex-wrap justify-content-between align-items-center gap-1" style="font-size: 0.74rem; color: #64748b;">
                            <span><i class="ri-drag-move-2-line me-1"></i>Mẹo: Bạn có thể <strong>kéo thả ghim A / B</strong> trực tiếp trên bản đồ để chỉnh đúng cổng nhà.</span>
                            <span id="mapCoordBadge" class="fw-medium text-dark"></span>
                        </div>
                    </div>

                    <!-- KHUNG TỰ ĐỘNG ĐO QUÃNG ĐƯỜNG & KIỂM DUYỆT -->
                    <div id="routeStatusBox" class="route-status-box mb-4">
                        <div class="d-flex align-items-center gap-2">
                            <i class="ri-route-line fs-5 text-secondary" id="routeStatusIcon"></i>
                            <div class="flex-grow-1">
                                <div class="fw-semibold" id="routeStatusTitle">Chưa xác định lộ trình</div>
                                <div class="small" id="routeStatusDesc">
                                    Hãy chọn từ gợi ý hoặc ghim Điểm đón (A) và Điểm đến (B) trên bản đồ để tự động tính quãng đường.
                                </div>
                            </div>
                            <div class="text-end d-none" id="routeMetricsWrap">
                                <div class="fw-bold fs-5 text-success" id="autoDistanceLabel">-- km</div>
                                <div class="text-secondary" style="font-size: 0.75rem;" id="autoDurationLabel">-- phút</div>
                            </div>
                        </div>
                    </div>

                    <!-- PHƯƠNG THỨC THANH TOÁN -->
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-secondary mb-2">Phương thức thanh toán</label>
                        <div class="row g-2">
                            <div class="col-md-4">
                                <label class="pay-card w-100 d-block">
                                    <input type="radio" name="paymentMethod" value="CASH" class="form-check-input me-2" checked>
                                    <span class="fw-semibold small">Tiền mặt</span>
                                    <div class="text-secondary mt-1" style="font-size: 0.72rem;">Trả trực tiếp tài xế</div>
                                </label>
                            </div>
                            <div class="col-md-4">
                                <label class="pay-card w-100 d-block">
                                    <input type="radio" name="paymentMethod" value="BANK" class="form-check-input me-2">
                                    <span class="fw-semibold small text-primary">ZaloPay QR</span>
                                    <div class="text-secondary mt-1" style="font-size: 0.72rem;">Quét QR Sandbox • Hỗ trợ Voucher</div>
                                </label>
                            </div>
                            <div class="col-md-4">
                                <label class="pay-card w-100 d-block">
                                    <input type="radio" name="paymentMethod" value="WALLET" class="form-check-input me-2">
                                    <span class="fw-semibold small">Ví XanhDi</span>
                                    <div class="text-secondary mt-1" style="font-size: 0.72rem;">
                                        <c:choose>
                                            <c:when test="${walletBalance != null}">
                                                Số dư: <fmt:formatNumber value="${walletBalance}" type="number" groupingUsed="true" />đ
                                            </c:when>
                                            <c:otherwise>Thanh toán nhanh</c:otherwise>
                                        </c:choose>
                                    </div>
                                </label>
                            </div>
                        </div>
                        <div id="paymentHintBox" class="small text-secondary mt-2"></div>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6 eco-input-group">
                            <label>Mã ưu đãi (chỉ Ví / ZaloPay QR)</label>
                            <input type="text" name="voucherCode" id="voucherCodeInput" class="form-control text-uppercase"
                                   placeholder="Chọn Ví hoặc ZaloPay QR để nhập mã" disabled>
                        </div>
                        <div class="col-md-6 eco-input-group">
                            <label>Ghi chú cho tài xế</label>
                            <input type="text" name="note" id="rideNoteInput" class="form-control" placeholder="Số hành lý, sảnh đón...">
                        </div>
                    </div>

                    <!-- TÓM TẮT CHI PHÍ TỰ ĐỘNG TỪ MÁY CHỦ -->
                    <div class="p-3 rounded-4 mb-4" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                        <div class="fw-bold small text-dark mb-2">Tóm tắt chi phí (tự động tính)</div>
                        <div class="d-flex justify-content-between small text-secondary mb-1">
                            <span>Giá cước cơ bản (<span id="summaryKmText">--</span> km)</span>
                            <span id="summaryBaseFare">--</span>
                        </div>
                        <div class="d-flex justify-content-between small text-success mb-2">
                            <span>Ưu đãi xe điện (-15%)</span>
                            <span id="summaryEvDiscount">0đ</span>
                        </div>
                        <div class="d-flex justify-content-between fw-bold pt-2 border-top" style="border-color: var(--border-soft) !important;">
                            <span class="text-dark">Tổng tiền tạm tính</span>
                            <span class="fs-5 text-success" id="summaryTotalFare">--</span>
                        </div>
                    </div>

                    <button type="submit" id="btnSubmitBooking" class="btn btn-eco w-100 py-3 fw-bold" disabled>
                        <i class="ri-lock-line me-1"></i>Chọn điểm đón &amp; điểm đến hợp lệ để đặt chuyến
                    </button>
                </form>
            </div>
        </div>
    </div>
</main>

<!-- MODAL 1: XÁC NHẬN THÔNG TIN TRƯỚC KHI ĐẶT CHUYẾN -->
<div class="modal fade" id="bookingConfirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <div class="modal-header border-bottom-0 pb-0">
                <h5 class="modal-title fw-bold" style="color: var(--eco-dark);">
                    <i class="ri-shield-check-line text-success me-1"></i>Xác nhận thông tin đặt chuyến
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="modal-body pt-2">
                <p class="small text-secondary mb-3">
                    Vui lòng kiểm tra kỹ lộ trình, thời gian và phương thức thanh toán trước khi xác nhận.
                </p>

                <div class="rounded-4 p-3 mb-3 small" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Tài xế &amp; xe:</span>
                        <strong class="text-dark text-end"><c:out value="${driver.shortName}" /> • <c:out value="${driver.vehicleName}" /></strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Loại chuyến:</span>
                        <strong class="text-dark" id="cfTripType">--</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Giờ đón dự kiến:</span>
                        <strong class="text-dark" id="cfPickupTime">--</strong>
                    </div>
                    <div class="mb-2">
                        <div class="text-secondary">Điểm đón (A):</div>
                        <div class="fw-semibold text-dark" id="cfPickupAddr">--</div>
                    </div>
                    <div class="mb-2">
                        <div class="text-secondary">Điểm đến (B):</div>
                        <div class="fw-semibold text-dark" id="cfDropoffAddr">--</div>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Quãng đường:</span>
                        <strong class="text-success" id="cfDistance">--</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-secondary">Phương thức thanh toán:</span>
                        <strong class="text-dark" id="cfPaymentMethod">--</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2 d-none" id="cfVoucherRow">
                        <span class="text-secondary">Mã ưu đãi áp dụng:</span>
                        <strong class="text-primary" id="cfVoucherCode">--</strong>
                    </div>
                    <div class="d-flex justify-content-between align-items-center pt-2 mt-2 border-top">
                        <span class="fw-bold text-dark">Tổng cước tạm tính:</span>
                        <span class="fw-bold fs-5 text-success" id="cfTotalFare">--</span>
                    </div>
                </div>

                <div id="cfPolicyBox" class="alert alert-info rounded-3 small mb-0"></div>
            </div>
            <div class="modal-footer border-top-0 pt-0">
                <button type="button" class="btn btn-light border rounded-3 px-3" data-bs-dismiss="modal">Kiểm tra lại</button>
                <button type="button" id="btnFinalConfirmBooking" class="btn btn-eco rounded-3 px-4 fw-semibold">
                    Xác nhận đặt chuyến
                </button>
            </div>
        </div>
    </div>
</div>

<!-- MODAL 2: THANH TOÁN ZALOPAY SANDBOX QR -->
<div class="modal fade" id="zaloPayRideModal" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <div class="modal-header border-bottom-0 pb-0">
                <div>
                    <h5 class="modal-title fw-bold text-primary">
                        <i class="ri-qr-code-line me-1"></i>Thanh toán ZaloPay Sandbox
                    </h5>
                    <div class="small text-secondary">Chuyến xe chỉ được tạo sau khi ZaloPay xác nhận đã thanh toán</div>
                </div>
            </div>
            <div class="modal-body text-center pt-3">
                <div class="d-flex justify-content-between align-items-center bg-light rounded-3 px-3 py-2 mb-3 small">
                    <span class="text-secondary">Mã GD: <strong id="zlpOrderId" class="text-dark">--</strong></span>
                    <span class="badge bg-warning-subtle text-dark border rounded-pill px-2 py-1">
                        <i class="ri-time-line me-1"></i>Còn lại: <strong id="zlpCountdown">05:00</strong>
                    </span>
                </div>

                <div class="mb-2">
                    <div class="small text-secondary">Số tiền thanh toán</div>
                    <div class="fs-4 fw-bold text-success" id="zlpAmountText">--</div>
                    <div class="small text-secondary" id="zlpOrderInfoText">--</div>
                </div>

                <div class="my-3">
                    <div class="zlp-qr-frame">
                        <img id="zlpQrImage" src="" alt="ZaloPay QR" style="width: 215px; height: 215px; object-fit: contain;">
                    </div>
                </div>

                <div id="zlpStatusAlert" class="alert alert-primary small rounded-3 text-start mb-3">
                    <i class="ri-loader-4-line me-1"></i>Đang chờ bạn thanh toán trên ứng dụng ZaloPayQC hoặc cổng ZaloPay Sandbox...
                </div>

                <div class="d-grid gap-2">
                    <a id="zlpPayUrlBtn" href="#" target="_blank" rel="noopener noreferrer" class="btn btn-primary fw-semibold rounded-3 py-2">
                        <i class="ri-external-link-line me-1"></i>Mở cổng ZaloPay Sandbox để thanh toán
                    </a>
                    <button type="button" id="zlpCheckNowBtn" class="btn btn-outline-success fw-semibold rounded-3 py-2">
                        <i class="ri-refresh-line me-1"></i>Kiểm tra trạng thái thanh toán ngay
                    </button>
                    <button type="button" id="zlpFinalizeBtn" class="btn btn-success fw-bold rounded-3 py-2 d-none">
                        <i class="ri-checkbox-circle-line me-1"></i>Hoàn tất &amp; Tạo chuyến ngay
                    </button>
                    <button type="button" id="zlpCancelBtn" class="btn btn-outline-danger btn-sm rounded-3 py-2 mt-1">
                        <i class="ri-close-circle-line me-1"></i>Hủy phiên thanh toán QR này
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- MODAL 3: XÁC NHẬN HỦY PHIÊN ZALOPAY PENDING -->
<div class="modal fade" id="zlpCancelConfirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 rounded-4 shadow">
            <div class="modal-body text-center p-4">
                <div class="text-danger fs-2 mb-2"><i class="ri-error-warning-line"></i></div>
                <h6 class="fw-bold mb-2">Hủy phiên thanh toán QR?</h6>
                <p class="small text-secondary mb-3">
                    Chuyến xe sẽ chưa được tạo nếu bạn hủy phiên thanh toán này. Nếu bạn đã chuyển tiền thành công, hệ thống sẽ tự giữ lại để hoàn tất.
                </p>
                <div class="d-flex gap-2 justify-content-center">
                    <button type="button" class="btn btn-light border btn-sm px-3" data-bs-dismiss="modal">Quay lại</button>
                    <button type="button" id="btnConfirmCancelZlp" class="btn btn-danger btn-sm px-3 fw-semibold">Xác nhận hủy</button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- LEAFLET JS -->
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

<script>
document.addEventListener('DOMContentLoaded', function () {
    const CTX = '${ctx}';
    const DRIVER_ID = '${driver.id}';
    const DRIVER_PROVINCE = '<c:out value="${driver.provinceName}" />';
    const IS_SELF_DRIVER = ${isSelfDriver ? 'true' : 'false'};
    const IS_LOGGED_IN = ${sessionScope.currentUser != null ? 'true' : 'false'};
    const WALLET_BALANCE = ${walletBalance != null ? walletBalance : -1};

    const formEl = document.getElementById('directBookingForm');
    const pickupInput = document.getElementById('pickupAddressInput');
    const dropoffInput = document.getElementById('dropoffAddressInput');
    const pickupLatEl = document.getElementById('pickupLat');
    const pickupLngEl = document.getElementById('pickupLng');
    const dropoffLatEl = document.getElementById('dropoffLat');
    const dropoffLngEl = document.getElementById('dropoffLng');
    const verifiedDistInput = document.getElementById('verifiedDistanceKmInput');
    const pickupList = document.getElementById('pickupSuggestList');
    const dropoffList = document.getElementById('dropoffSuggestList');

    const tripTypeEl = document.getElementById('tripTypeSelect');
    const pickupTimeEl = document.getElementById('pickupTimeInput');
    const voucherInput = document.getElementById('voucherCodeInput');
    const noteInput = document.getElementById('rideNoteInput');
    const paymentHintBox = document.getElementById('paymentHintBox');
    const clientAlertBox = document.getElementById('clientAlertBox');

    const btnGps = document.getElementById('btnUseMyGps');
    const btnSubmit = document.getElementById('btnSubmitBooking');

    const statusBox = document.getElementById('routeStatusBox');
    const statusIcon = document.getElementById('routeStatusIcon');
    const statusTitle = document.getElementById('routeStatusTitle');
    const statusDesc = document.getElementById('routeStatusDesc');
    const metricsWrap = document.getElementById('routeMetricsWrap');
    const autoDistLabel = document.getElementById('autoDistanceLabel');
    const autoDurLabel = document.getElementById('autoDurationLabel');

    const summaryKmText = document.getElementById('summaryKmText');
    const summaryBaseFare = document.getElementById('summaryBaseFare');
    const summaryEvDiscount = document.getElementById('summaryEvDiscount');
    const summaryTotalFare = document.getElementById('summaryTotalFare');

    let routeVerified = false;
    let verifiedDistanceKm = 0;
    let verifiedSubtotal = 0;
    let checkController = null;
    let allowNativeSubmit = false;

    let activeZlpOrderId = '';
    let zlpPollTimer = null;
    let zlpCountdownTimer = null;
    let zlpRemainSeconds = 0;
    let zlpFinalizing = false;

    // =========================================================================
    // PHẦN 1: BẢN ĐỒ GOOGLE MAPS TƯƠNG TÁC + CHẾ ĐỘ GHIM ĐIỂM ĐÓN / ĐIỂM ĐẾN
    // =========================================================================
    const mapContainer = document.getElementById('rideBookingMap');
    const btnModePickup = document.getElementById('btnModePickup');
    const btnModeDropoff = document.getElementById('btnModeDropoff');
    const btnModeOff = document.getElementById('btnModeOff');
    const btnPinPickupShortcut = document.getElementById('btnPinPickupShortcut');
    const btnPinDropoffShortcut = document.getElementById('btnPinDropoffShortcut');
    const btnToggleMapStyle = document.getElementById('btnToggleMapStyle');
    const btnOpenGoogleMapsDir = document.getElementById('btnOpenGoogleMapsDir');
    const mapPinBanner = document.getElementById('mapPinBanner');
    const mapPinBannerText = document.getElementById('mapPinBannerText');
    const btnClosePinBanner = document.getElementById('btnClosePinBanner');
    const mapCoordBadge = document.getElementById('mapCoordBadge');

    let map = null;
    let pickupMarker = null;
    let dropoffMarker = null;
    let routePolyline = null;
    let pinMode = null; // null | 'pickup' | 'dropoff'
    let isSatellite = false;
    let googleStreetLayer = null;
    let googleHybridLayer = null;
    let routeDrawController = null;

    function getDefaultCenterByProvince(name) {
        const s = (name || '').toLowerCase();
        if (s.indexOf('hồ chí minh') >= 0 || s.indexOf('sài gòn') >= 0 || s.indexOf('hcm') >= 0) return [10.7769, 106.7009];
        if (s.indexOf('hà nội') >= 0) return [21.0285, 105.8542];
        if (s.indexOf('đà nẵng') >= 0) return [16.0544, 108.2022];
        if (s.indexOf('huế') >= 0) return [16.4637, 107.5909];
        if (s.indexOf('cần thơ') >= 0) return [10.0452, 105.7469];
        if (s.indexOf('hải phòng') >= 0) return [20.8449, 106.6881];
        if (s.indexOf('khánh hòa') >= 0 || s.indexOf('nha trang') >= 0) return [12.2388, 109.1967];
        if (s.indexOf('quảng nam') >= 0 || s.indexOf('hội an') >= 0) return [15.8801, 108.3380];
        if (s.indexOf('lâm đồng') >= 0 || s.indexOf('đà lạt') >= 0) return [11.9404, 108.4583];
        if (s.indexOf('vũng tàu') >= 0) return [10.3460, 107.0843];
        if (s.indexOf('nghệ an') >= 0 || s.indexOf('vinh') >= 0) return [18.6796, 105.6813];
        if (s.indexOf('bình dương') >= 0) return [10.9804, 106.6519];
        if (s.indexOf('đồng nai') >= 0 || s.indexOf('biên hòa') >= 0) return [10.9574, 106.8427];
        if (s.indexOf('quảng ninh') >= 0 || s.indexOf('hạ long') >= 0) return [20.9599, 107.0425];
        return [16.4637, 107.5909];
    }

    function createPinIcon(type) {
        const cls = type === 'pickup' ? 'pin-pickup' : 'pin-dropoff';
        const label = type === 'pickup' ? 'A' : 'B';
        return L.divIcon({
            className: '',
            html: '<div class="xanhdi-pin ' + cls + '"><span>' + label + '</span></div>',
            iconSize: [30, 30],
            iconAnchor: [15, 30],
            popupAnchor: [0, -28]
        });
    }

    function setPinMode(mode) {
        pinMode = mode;
        btnModePickup.classList.toggle('active-pickup', mode === 'pickup');
        btnModeDropoff.classList.toggle('active-dropoff', mode === 'dropoff');
        btnModeOff.classList.toggle('d-none', !mode);

        if (mapContainer) {
            mapContainer.classList.toggle('pin-cursor', !!mode);
        }

        if (mode === 'pickup') {
            mapPinBanner.classList.remove('d-none', 'mode-dropoff');
            mapPinBannerText.innerHTML = '<i class="ri-map-pin-2-fill me-1"></i><strong>Chế độ GHIM ĐIỂM ĐÓN (A):</strong> Bấm trực tiếp vào vị trí đón trên bản đồ.';
        } else if (mode === 'dropoff') {
            mapPinBanner.classList.remove('d-none');
            mapPinBanner.classList.add('mode-dropoff');
            mapPinBannerText.innerHTML = '<i class="ri-flag-2-fill me-1"></i><strong>Chế độ GHIM ĐIỂM ĐẾN (B):</strong> Bấm trực tiếp vào nơi cần đến trên bản đồ.';
        } else {
            mapPinBanner.classList.add('d-none');
        }
    }

    async function reverseGeocode(lat, lng) {
        try {
            const url = 'https://nominatim.openstreetmap.org/reverse?format=json&zoom=18&addressdetails=1&lat=' + lat + '&lon=' + lng;
            const res = await fetch(url, { headers: { 'Accept-Language': 'vi' } });
            const data = await res.json();
            if (data && data.display_name) {
                return data.display_name;
            }
        } catch (err) {
            // fallback tọa độ
        }
        return 'Vị trí ghim (' + Number(lat).toFixed(5) + ', ' + Number(lng).toFixed(5) + ')';
    }

    function updateGoogleMapsExternalLink() {
        const pLat = pickupLatEl.value.trim();
        const pLng = pickupLngEl.value.trim();
        const dLat = dropoffLatEl.value.trim();
        const dLng = dropoffLngEl.value.trim();

        if (pLat && pLng && dLat && dLng) {
            btnOpenGoogleMapsDir.href = 'https://www.google.com/maps/dir/?api=1&origin='
                + encodeURIComponent(pLat + ',' + pLng)
                + '&destination=' + encodeURIComponent(dLat + ',' + dLng)
                + '&travelmode=driving';
            btnOpenGoogleMapsDir.classList.remove('d-none');
            mapCoordBadge.textContent = 'Đã ghim A & B';
        } else if (pLat && pLng) {
            btnOpenGoogleMapsDir.classList.add('d-none');
            mapCoordBadge.textContent = 'Đã ghim điểm đón A';
        } else if (dLat && dLng) {
            btnOpenGoogleMapsDir.classList.add('d-none');
            mapCoordBadge.textContent = 'Đã ghim điểm đến B';
        } else {
            btnOpenGoogleMapsDir.classList.add('d-none');
            mapCoordBadge.textContent = '';
        }
    }

    async function drawRouteOnMap() {
        if (!map) return;

        if (routePolyline) {
            map.removeLayer(routePolyline);
            routePolyline = null;
        }

        const pLat = parseFloat(pickupLatEl.value);
        const pLng = parseFloat(pickupLngEl.value);
        const dLat = parseFloat(dropoffLatEl.value);
        const dLng = parseFloat(dropoffLngEl.value);

        updateGoogleMapsExternalLink();

        if (isNaN(pLat) || isNaN(pLng) || isNaN(dLat) || isNaN(dLng)) {
            return;
        }

        if (routeDrawController) routeDrawController.abort();
        routeDrawController = new AbortController();

        try {
            const osrmUrl = 'https://router.project-osrm.org/route/v1/driving/'
                + pLng + ',' + pLat + ';' + dLng + ',' + dLat
                + '?overview=full&geometries=geojson';
            const res = await fetch(osrmUrl, { signal: routeDrawController.signal });
            const json = await res.json();

            if (json && json.routes && json.routes.length > 0 && json.routes[0].geometry && json.routes[0].geometry.coordinates) {
                const latLngs = json.routes[0].geometry.coordinates.map(function (c) {
                    return [c[1], c[0]];
                });
                routePolyline = L.polyline(latLngs, {
                    color: '#00b86b',
                    weight: 5,
                    opacity: 0.9
                }).addTo(map);
                map.fitBounds(routePolyline.getBounds(), { padding: [36, 36] });
                return;
            }
        } catch (err) {
            if (err.name === 'AbortError') return;
        }

        // Fallback vẽ đường nối nét đứt nếu OSRM tạm chậm
        routePolyline = L.polyline([[pLat, pLng], [dLat, dLng]], {
            color: '#00b86b',
            weight: 4,
            dashArray: '8, 8',
            opacity: 0.85
        }).addTo(map);
        map.fitBounds(L.latLngBounds([[pLat, pLng], [dLat, dLng]]), { padding: [40, 40] });
    }

    function setMarkerOnMap(type, lat, lng, labelText, shouldPan) {
        if (!map || isNaN(lat) || isNaN(lng)) return;

        const popupHtml = '<strong>' + (type === 'pickup' ? 'Điểm đón (A)' : 'Điểm đến (B)') + '</strong><br>'
            + '<span style="font-size:12px;">' + (labelText || '') + '</span>';

        if (type === 'pickup') {
            if (!pickupMarker) {
                pickupMarker = L.marker([lat, lng], {
                    icon: createPinIcon('pickup'),
                    draggable: true
                }).addTo(map);
                pickupMarker.on('dragend', async function (ev) {
                    const pos = ev.target.getLatLng();
                    await applyPointFromMap('pickup', pos.lat, pos.lng, false);
                });
            } else {
                pickupMarker.setLatLng([lat, lng]);
            }
            pickupMarker.bindPopup(popupHtml);
        } else {
            if (!dropoffMarker) {
                dropoffMarker = L.marker([lat, lng], {
                    icon: createPinIcon('dropoff'),
                    draggable: true
                }).addTo(map);
                dropoffMarker.on('dragend', async function (ev) {
                    const pos = ev.target.getLatLng();
                    await applyPointFromMap('dropoff', pos.lat, pos.lng, false);
                });
            } else {
                dropoffMarker.setLatLng([lat, lng]);
            }
            dropoffMarker.bindPopup(popupHtml);
        }

        if (shouldPan && !(pickupMarker && dropoffMarker)) {
            map.setView([lat, lng], Math.max(map.getZoom(), 15));
        }

        drawRouteOnMap();
    }

    async function applyPointFromMap(type, lat, lng, autoAdvanceMode) {
        const inputEl = type === 'pickup' ? pickupInput : dropoffInput;
        const latEl = type === 'pickup' ? pickupLatEl : dropoffLatEl;
        const lngEl = type === 'pickup' ? pickupLngEl : dropoffLngEl;

        latEl.value = Number(lat).toFixed(6);
        lngEl.value = Number(lng).toFixed(6);
        inputEl.value = 'Đang xác định địa chỉ từ ghim bản đồ...';

        setMarkerOnMap(type, lat, lng, 'Đang lấy địa chỉ...', false);
        verifyRouteWithServer();

        const addr = await reverseGeocode(lat, lng);
        inputEl.value = addr;
        setMarkerOnMap(type, lat, lng, addr, false);

        if (autoAdvanceMode) {
            if (type === 'pickup' && (!dropoffLatEl.value || !dropoffLngEl.value)) {
                setPinMode('dropoff');
            } else {
                setPinMode(null);
            }
        }
    }

    function initInteractiveMap() {
        if (!window.L || !mapContainer) return;

        const center = getDefaultCenterByProvince(DRIVER_PROVINCE);
        map = L.map('rideBookingMap', {
            center: center,
            zoom: 13,
            zoomControl: true
        });

        // Lớp nền Google Maps Đường phố (tên đường tiếng Việt rõ ràng)
        googleStreetLayer = L.tileLayer('https://mt{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}', {
            subdomains: ['0', '1', '2', '3'],
            maxZoom: 20,
            attribution: '&copy; Google Maps'
        });

        // Lớp nền Google Maps Vệ tinh + tên đường
        googleHybridLayer = L.tileLayer('https://mt{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}', {
            subdomains: ['0', '1', '2', '3'],
            maxZoom: 20,
            attribution: '&copy; Google Maps'
        });

        googleStreetLayer.addTo(map);

        map.on('click', function (e) {
            if (!pinMode) return;
            applyPointFromMap(pinMode, e.latlng.lat, e.latlng.lng, true);
        });
    }

    btnModePickup.addEventListener('click', function () {
        setPinMode(pinMode === 'pickup' ? null : 'pickup');
    });
    btnModeDropoff.addEventListener('click', function () {
        setPinMode(pinMode === 'dropoff' ? null : 'dropoff');
    });
    btnModeOff.addEventListener('click', function () {
        setPinMode(null);
    });
    btnClosePinBanner.addEventListener('click', function () {
        setPinMode(null);
    });
    btnPinPickupShortcut.addEventListener('click', function () {
        setPinMode('pickup');
        mapContainer.scrollIntoView({ behavior: 'smooth', block: 'center' });
    });
    btnPinDropoffShortcut.addEventListener('click', function () {
        setPinMode('dropoff');
        mapContainer.scrollIntoView({ behavior: 'smooth', block: 'center' });
    });
    btnToggleMapStyle.addEventListener('click', function () {
        if (!map) return;
        isSatellite = !isSatellite;
        if (isSatellite) {
            map.removeLayer(googleStreetLayer);
            googleHybridLayer.addTo(map);
            btnToggleMapStyle.classList.add('active-layer');
            btnToggleMapStyle.innerHTML = '<i class="ri-map-2-line me-1"></i>Đường phố';
        } else {
            map.removeLayer(googleHybridLayer);
            googleStreetLayer.addTo(map);
            btnToggleMapStyle.classList.remove('active-layer');
            btnToggleMapStyle.innerHTML = '<i class="ri-earth-line me-1"></i>Vệ tinh';
        }
    });

    initInteractiveMap();

    // =========================================================================
    // PHẦN 2: MODAL HELPER, KIỂM DUYỆT LỘ TRÌNH & THANH TOÁN ZALOPAY QR
    // =========================================================================
    function getModal(id) {
        const el = document.getElementById(id);
        if (!el) return null;
        if (window.bootstrap && window.bootstrap.Modal) {
            return window.bootstrap.Modal.getOrCreateInstance(el);
        }
        return {
            show: function () {
                el.classList.add('show');
                el.style.display = 'block';
                el.style.background = 'rgba(0,0,0,0.5)';
                el.removeAttribute('aria-hidden');
            },
            hide: function () {
                el.classList.remove('show');
                el.style.display = 'none';
                el.setAttribute('aria-hidden', 'true');
            }
        };
    }

    function formatVnd(num) {
        return Number(num || 0).toLocaleString('vi-VN') + 'đ';
    }

    function showClientError(msg, activePendingId) {
        clientAlertBox.innerHTML = '';
        const wrap = document.createElement('div');
        wrap.className = 'd-flex flex-column gap-2';
        const textSpan = document.createElement('span');
        textSpan.textContent = msg;
        wrap.appendChild(textSpan);

        if (activePendingId) {
            const btnRow = document.createElement('div');
            const cancelOldBtn = document.createElement('button');
            cancelOldBtn.type = 'button';
            cancelOldBtn.className = 'btn btn-sm btn-outline-danger fw-semibold';
            cancelOldBtn.textContent = 'Hủy phiên QR cũ (' + activePendingId + ') để tạo mã mới';
            cancelOldBtn.addEventListener('click', async function () {
                cancelOldBtn.disabled = true;
                cancelOldBtn.textContent = 'Đang hủy phiên cũ...';
                try {
                    const body = new URLSearchParams({ orderId: activePendingId });
                    const r = await fetch(CTX + '/api/zalopay/cancel', { method: 'POST', body: body });
                    const d = await r.json();
                    if (d.ok) {
                        hideClientError();
                        startZaloPayFlow();
                    } else {
                        showClientError(d.message || 'Không thể hủy phiên QR cũ.');
                    }
                } catch (err) {
                    showClientError('Lỗi kết nối khi hủy phiên QR cũ.');
                }
            });
            btnRow.appendChild(cancelOldBtn);
            wrap.appendChild(btnRow);
        }

        clientAlertBox.appendChild(wrap);
        clientAlertBox.classList.remove('d-none');
        clientAlertBox.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }

    function hideClientError() {
        clientAlertBox.classList.add('d-none');
        clientAlertBox.innerHTML = '';
    }

    function getSelectedPaymentMethod() {
        const checked = document.querySelector('input[name="paymentMethod"]:checked');
        return checked ? checked.value : 'CASH';
    }

    function updatePaymentUI() {
        const pm = getSelectedPaymentMethod();
        if (pm === 'CASH') {
            voucherInput.value = '';
            voucherInput.disabled = true;
            voucherInput.placeholder = 'Voucher chỉ áp dụng cho Ví / ZaloPay QR';
            paymentHintBox.innerHTML = '<i class="ri-information-line text-secondary me-1"></i>Thanh toán tiền mặt trực tiếp cho tài xế khi hoàn tất chuyến. Hủy chuyến tiền mặt sẽ <strong>không phát sinh hoàn ví</strong>.';
        } else if (pm === 'BANK') {
            voucherInput.disabled = false;
            voucherInput.placeholder = 'Nhập mã ưu đãi nếu có';
            paymentHintBox.innerHTML = '<i class="ri-qr-code-line text-primary me-1"></i>Hệ thống sẽ mở mã <strong>QR ZaloPay Sandbox</strong>. Chuyến đi chỉ được khởi tạo sau khi ZaloPay xác nhận thanh toán thành công.';
        } else {
            voucherInput.disabled = false;
            voucherInput.placeholder = 'Nhập mã ưu đãi nếu có';
            if (WALLET_BALANCE >= 0 && verifiedSubtotal > 0 && WALLET_BALANCE < verifiedSubtotal) {
                paymentHintBox.innerHTML = '<span class="text-danger fw-semibold"><i class="ri-error-warning-line me-1"></i>Số dư Ví XanhDi (' + formatVnd(WALLET_BALANCE) + ') hiện chưa đủ cho cước tạm tính (' + formatVnd(verifiedSubtotal) + ').</span>';
            } else {
                paymentHintBox.innerHTML = '<i class="ri-wallet-3-line text-success me-1"></i>Hệ thống sẽ trừ tiền từ Ví XanhDi sau khi bạn xác nhận. Nếu hủy hợp lệ trước khi tài xế nhận hoặc tài xế hủy, tiền sẽ hoàn 100% về Ví.';
            }
        }
    }

    document.querySelectorAll('input[name="paymentMethod"]').forEach(function (radio) {
        radio.addEventListener('change', function () {
            hideClientError();
            updatePaymentUI();
        });
    });

    function resetSummary() {
        verifiedDistanceKm = 0;
        verifiedSubtotal = 0;
        verifiedDistInput.value = '';
        summaryKmText.textContent = '--';
        summaryBaseFare.textContent = '--';
        summaryEvDiscount.textContent = '0đ';
        summaryTotalFare.textContent = '--';
        updatePaymentUI();
    }

    function lockSubmit(msg) {
        routeVerified = false;
        btnSubmit.disabled = true;
        btnSubmit.innerHTML = '<i class="ri-lock-line me-1"></i>' + msg;
    }

    function unlockSubmit() {
        if (IS_SELF_DRIVER) {
            lockSubmit('Không thể tự đặt chuyến của chính mình');
            return;
        }
        routeVerified = true;
        btnSubmit.disabled = false;
        btnSubmit.innerHTML = '<i class="ri-check-double-line me-1"></i>Tiếp tục &amp; Xác nhận đặt chuyến';
    }

    function setRouteState(mode, title, desc, distText, durText) {
        statusBox.classList.remove('is-valid', 'is-error');
        if (mode === 'valid') {
            statusBox.classList.add('is-valid');
            statusIcon.className = 'ri-checkbox-circle-fill fs-5 text-success';
            metricsWrap.classList.remove('d-none');
            autoDistLabel.textContent = distText;
            autoDurLabel.textContent = durText;
        } else if (mode === 'error') {
            statusBox.classList.add('is-error');
            statusIcon.className = 'ri-error-warning-fill fs-5 text-danger';
            metricsWrap.classList.add('d-none');
        } else {
            statusIcon.className = 'ri-loader-4-line fs-5 text-secondary';
            metricsWrap.classList.add('d-none');
        }
        statusTitle.textContent = title;
        statusDesc.textContent = desc;
    }

    async function verifyRouteWithServer() {
        const pLat = pickupLatEl.value.trim();
        const pLng = pickupLngEl.value.trim();
        const dLat = dropoffLatEl.value.trim();
        const dLng = dropoffLngEl.value.trim();

        if (!pLat || !pLng || !dLat || !dLng) {
            resetSummary();
            setRouteState('idle', 'Chưa xác định lộ trình',
                'Vui lòng chọn từ gợi ý hoặc ghim cả Điểm đón (A) và Điểm đến (B) trên bản đồ.');
            lockSubmit('Chọn điểm đón & điểm đến hợp lệ để đặt chuyến');
            return;
        }

        if (checkController) checkController.abort();
        checkController = new AbortController();

        setRouteState('idle', 'Đang tự động đo quãng đường & kiểm duyệt...',
            'Hệ thống đang kiểm tra tuyến đường ô tô thực tế và lịch trống của tài xế.');
        lockSubmit('Đang kiểm duyệt lộ trình...');

        try {
            const params = new URLSearchParams({
                driverId: DRIVER_ID,
                tripType: tripTypeEl.value,
                pickupTime: pickupTimeEl.value,
                pickupLat: pLat,
                pickupLng: pLng,
                dropoffLat: dLat,
                dropoffLng: dLng
            });

            const res = await fetch(CTX + '/ride/route-check?' + params.toString(), {
                signal: checkController.signal
            });
            const data = await res.json();

            if (!data.valid) {
                resetSummary();
                setRouteState('error', 'Lộ trình không hợp lệ — Không thể đặt chuyến', data.error || 'Vị trí không hợp lệ.');
                lockSubmit('Lộ trình không hợp lệ');
                return;
            }

            verifiedDistanceKm = Number(data.distanceKm || 0);
            verifiedSubtotal = Number(data.subtotal || 0);
            verifiedDistInput.value = verifiedDistanceKm;

            summaryKmText.textContent = data.distanceKm;
            summaryBaseFare.textContent = formatVnd(data.baseFare);
            summaryEvDiscount.textContent = data.evDiscount > 0 ? ('-' + formatVnd(data.evDiscount)) : '0đ';
            summaryTotalFare.textContent = formatVnd(data.subtotal);
            updatePaymentUI();

            if (!data.canBook) {
                setRouteState('error', 'Không thể đặt vào khung giờ này', data.blockReason,
                    data.exactKm + ' km', '~' + data.durationMinutes + ' phút');
                lockSubmit('Khung giờ không khả dụng');
                return;
            }

            setRouteState('valid', 'Lộ trình hợp lệ (tự động tính)',
                'Tuyến đường ô tô khả dụng. Quãng đường tính cước: ' + data.distanceKm + ' km.',
                data.exactKm + ' km', '~' + data.durationMinutes + ' phút');
            unlockSubmit();

        } catch (err) {
            if (err.name === 'AbortError') return;
            resetSummary();
            setRouteState('error', 'Lỗi kết nối kiểm duyệt tuyến đường', 'Vui lòng thử lại sau giây lát.');
            lockSubmit('Không thể xác thực lộ trình');
        }
    }

    function bindAutocomplete(inputEl, listEl, latEl, lngEl, pointType) {
        let timer = null;

        inputEl.addEventListener('input', function () {
            latEl.value = '';
            lngEl.value = '';
            if (pointType === 'pickup' && pickupMarker && map) {
                map.removeLayer(pickupMarker);
                pickupMarker = null;
            } else if (pointType === 'dropoff' && dropoffMarker && map) {
                map.removeLayer(dropoffMarker);
                dropoffMarker = null;
            }
            drawRouteOnMap();
            verifyRouteWithServer();

            const q = inputEl.value.trim();
            clearTimeout(timer);
            if (q.length < 3) {
                listEl.classList.add('d-none');
                listEl.innerHTML = '';
                return;
            }

            timer = setTimeout(async function () {
                try {
                    const url = 'https://nominatim.openstreetmap.org/search?format=json&countrycodes=vn&limit=5&addressdetails=1&q='
                        + encodeURIComponent(q);
                    const res = await fetch(url, { headers: { 'Accept-Language': 'vi' } });
                    const items = await res.json();

                    if (!items || !items.length) {
                        listEl.innerHTML = '<div class="addr-suggest-item text-danger"><i class="ri-error-warning-line"></i><span>Không tìm thấy địa chỉ hợp lệ — bạn có thể bấm "Ghim trên bản đồ"</span></div>';
                        listEl.classList.remove('d-none');
                        return;
                    }

                    listEl.innerHTML = '';
                    items.forEach(function (it) {
                        const row = document.createElement('div');
                        row.className = 'addr-suggest-item';
                        row.innerHTML = '<i class="ri-map-pin-line text-success mt-1"></i><span>' + it.display_name + '</span>';
                        row.addEventListener('mousedown', function (e) {
                            e.preventDefault();
                            const latNum = parseFloat(it.lat);
                            const lngNum = parseFloat(it.lon);
                            inputEl.value = it.display_name;
                            latEl.value = latNum.toFixed(6);
                            lngEl.value = lngNum.toFixed(6);
                            listEl.classList.add('d-none');
                            setMarkerOnMap(pointType, latNum, lngNum, it.display_name, true);
                            verifyRouteWithServer();
                        });
                        listEl.appendChild(row);
                    });
                    listEl.classList.remove('d-none');
                } catch (e) {
                    listEl.classList.add('d-none');
                }
            }, 400);
        });

        inputEl.addEventListener('blur', function () {
            setTimeout(function () { listEl.classList.add('d-none'); }, 180);
        });
    }

    bindAutocomplete(pickupInput, pickupList, pickupLatEl, pickupLngEl, 'pickup');
    bindAutocomplete(dropoffInput, dropoffList, dropoffLatEl, dropoffLngEl, 'dropoff');

    tripTypeEl.addEventListener('change', verifyRouteWithServer);
    pickupTimeEl.addEventListener('change', verifyRouteWithServer);

    if (btnGps) {
        btnGps.addEventListener('click', function () {
            if (!navigator.geolocation) {
                showClientError('Trình duyệt không hỗ trợ định vị GPS.');
                return;
            }
            btnGps.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang định vị...';
            navigator.geolocation.getCurrentPosition(async function (pos) {
                const lat = pos.coords.latitude;
                const lng = pos.coords.longitude;
                const addr = await reverseGeocode(lat, lng);
                pickupInput.value = addr;
                pickupLatEl.value = lat.toFixed(6);
                pickupLngEl.value = lng.toFixed(6);
                btnGps.innerHTML = '<i class="ri-crosshair-2-line me-1"></i>Vị trí hiện tại';
                setMarkerOnMap('pickup', lat, lng, addr, true);
                verifyRouteWithServer();
            }, function () {
                btnGps.innerHTML = '<i class="ri-crosshair-2-line me-1"></i>Vị trí hiện tại';
                showClientError('Không thể lấy vị trí hiện tại. Bạn có thể gõ địa chỉ hoặc chấm ghim trực tiếp trên bản đồ.');
            });
        });
    }

    // ============ BƯỚC 1: CHẶN SUBMIT -> MỞ POPUP XÁC NHẬN ĐẶT CHUYẾN ============
    const btnFinalConfirm = document.getElementById('btnFinalConfirmBooking');

    function formatPickupTimeDisplay(iso) {
        if (!iso || iso.indexOf('T') < 0) return iso || '--';
        const parts = iso.split('T');
        const d = parts[0].split('-');
        if (d.length === 3) {
            return parts[1].substring(0, 5) + ' ngày ' + d[2] + '/' + d[1] + '/' + d[0];
        }
        return iso;
    }

    formEl.addEventListener('submit', function (e) {
        if (allowNativeSubmit) {
            return;
        }
        e.preventDefault();
        hideClientError();

        if (!routeVerified || verifiedDistanceKm <= 0) {
            showClientError('Lộ trình chưa hợp lệ hoặc chưa được hệ thống xác nhận. Vui lòng chọn lại điểm đón và điểm đến.');
            return;
        }
        if (!IS_LOGGED_IN) {
            window.location.href = CTX + '/login';
            return;
        }

        const pm = getSelectedPaymentMethod();
        const voucher = voucherInput.disabled ? '' : voucherInput.value.trim().toUpperCase();

        if (pm === 'WALLET' && WALLET_BALANCE >= 0 && WALLET_BALANCE < verifiedSubtotal && !voucher) {
            showClientError('Số dư Ví XanhDi (' + formatVnd(WALLET_BALANCE) + ') không đủ để thanh toán ' + formatVnd(verifiedSubtotal) + '. Vui lòng nạp thêm hoặc chọn ZaloPay QR / Tiền mặt.');
            return;
        }

        const tripLabel = tripTypeEl.options[tripTypeEl.selectedIndex].text;
        const pmLabel = pm === 'BANK'
            ? 'ZaloPay QR Sandbox'
            : (pm === 'WALLET' ? 'Ví điện tử XanhDi' : 'Tiền mặt cho tài xế');

        document.getElementById('cfTripType').textContent = tripLabel;
        document.getElementById('cfPickupTime').textContent = formatPickupTimeDisplay(pickupTimeEl.value);
        document.getElementById('cfPickupAddr').textContent = pickupInput.value.trim();
        document.getElementById('cfDropoffAddr').textContent = dropoffInput.value.trim();
        document.getElementById('cfDistance').textContent = verifiedDistanceKm + ' km';
        document.getElementById('cfPaymentMethod').textContent = pmLabel;
        document.getElementById('cfTotalFare').textContent = formatVnd(verifiedSubtotal);

        const cfVoucherRow = document.getElementById('cfVoucherRow');
        if (voucher) {
            document.getElementById('cfVoucherCode').textContent = voucher + ' (áp dụng khi thanh toán)';
            cfVoucherRow.classList.remove('d-none');
        } else {
            cfVoucherRow.classList.add('d-none');
        }

        const policyBox = document.getElementById('cfPolicyBox');
        if (pm === 'BANK') {
            policyBox.className = 'alert alert-primary rounded-3 small mb-0';
            policyBox.innerHTML = '<strong><i class="ri-qr-code-line me-1"></i>Thanh toán ZaloPay QR:</strong> Sau khi bấm xác nhận, mã QR ZaloPay Sandbox sẽ hiện ra. <strong>Chuyến xe chỉ được tạo sau khi bạn quét/thanh toán thành công</strong>. Khi hủy trước lúc tài xế nhận, bạn được hoàn 100% về Ví XanhDi.';
            btnFinalConfirm.textContent = 'Tạo mã QR ZaloPay';
        } else if (pm === 'WALLET') {
            policyBox.className = 'alert alert-warning rounded-3 small mb-0';
            policyBox.innerHTML = '<strong><i class="ri-wallet-3-line me-1"></i>Xác nhận trừ Ví XanhDi:</strong> Hệ thống sẽ trừ ngay tiền cước từ Ví XanhDi khi tạo chuyến. Bạn chỉ được hủy chuyến <strong>trước khi tài xế nhận</strong> (hoàn 100% về Ví); sau khi tài xế nhận, chỉ tài xế mới có quyền hủy.';
            btnFinalConfirm.textContent = 'Xác nhận trừ Ví & Đặt chuyến';
        } else {
            policyBox.className = 'alert alert-info rounded-3 small mb-0';
            policyBox.innerHTML = '<strong><i class="ri-cash-line me-1"></i>Thanh toán tiền mặt:</strong> Bạn trả trực tiếp cho tài xế khi kết thúc chuyến. Lưu ý: chỉ được hủy <strong>trước khi tài xế nhận chuyến</strong> và hủy đơn tiền mặt <strong>không hoàn tiền vào Ví</strong>.';
            btnFinalConfirm.textContent = 'Xác nhận đặt chuyến';
        }

        getModal('bookingConfirmModal').show();
    });

    btnFinalConfirm.addEventListener('click', function () {
        const pm = getSelectedPaymentMethod();
        getModal('bookingConfirmModal').hide();

        if (pm === 'BANK') {
            startZaloPayFlow();
        } else {
            allowNativeSubmit = true;
            btnSubmit.disabled = true;
            btnSubmit.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang gửi yêu cầu đặt chuyến...';
            HTMLFormElement.prototype.submit.call(formEl);
        }
    });

    // ============ BƯỚC 2: LUỒNG THANH TOÁN ZALOPAY SANDBOX THẬT ============
    const zlpOrderIdEl = document.getElementById('zlpOrderId');
    const zlpCountdownEl = document.getElementById('zlpCountdown');
    const zlpAmountEl = document.getElementById('zlpAmountText');
    const zlpOrderInfoEl = document.getElementById('zlpOrderInfoText');
    const zlpQrImgEl = document.getElementById('zlpQrImage');
    const zlpStatusAlertEl = document.getElementById('zlpStatusAlert');
    const zlpPayUrlBtn = document.getElementById('zlpPayUrlBtn');
    const zlpCheckNowBtn = document.getElementById('zlpCheckNowBtn');
    const zlpFinalizeBtn = document.getElementById('zlpFinalizeBtn');
    const zlpCancelBtn = document.getElementById('zlpCancelBtn');
    const btnConfirmCancelZlp = document.getElementById('btnConfirmCancelZlp');

    function stopZlpTimers() {
        if (zlpPollTimer) { clearInterval(zlpPollTimer); zlpPollTimer = null; }
        if (zlpCountdownTimer) { clearInterval(zlpCountdownTimer); zlpCountdownTimer = null; }
    }

    function renderCountdown() {
        const sec = Math.max(0, zlpRemainSeconds);
        const mm = String(Math.floor(sec / 60)).padStart(2, '0');
        const ss = String(sec % 60).padStart(2, '0');
        zlpCountdownEl.textContent = mm + ':' + ss;
    }

    function setZlpStatus(typeClass, html) {
        zlpStatusAlertEl.className = 'alert ' + typeClass + ' small rounded-3 text-start mb-3';
        zlpStatusAlertEl.innerHTML = html;
    }

    async function startZaloPayFlow() {
        hideClientError();
        btnSubmit.disabled = true;
        btnSubmit.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang kết nối cổng ZaloPay Sandbox...';

        try {
            const payload = new URLSearchParams({
                type: 'RIDE',
                driverId: DRIVER_ID,
                tripType: tripTypeEl.value,
                pickupAddress: pickupInput.value.trim(),
                dropoffAddress: dropoffInput.value.trim(),
                distanceKm: String(verifiedDistanceKm),
                pickupTime: pickupTimeEl.value,
                voucherCode: voucherInput.disabled ? '' : voucherInput.value.trim().toUpperCase(),
                note: noteInput.value.trim()
            });

            const res = await fetch(CTX + '/api/zalopay/create', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: payload
            });

            const rawText = await res.text();
            let data = null;
            try {
                data = JSON.parse(rawText);
            } catch (parseErr) {
                unlockSubmit();
                showClientError('API /api/zalopay/create không trả JSON (HTTP ' + res.status + '). Vui lòng kiểm tra server log hoặc phiên đăng nhập.');
                return;
            }

            unlockSubmit();

            if (!data.ok) {
                showClientError(data.message || 'Không thể khởi tạo giao dịch ZaloPay Sandbox.', data.hasActivePending ? data.activeOrderId : '');
                return;
            }

            openZaloPayModal(data);
        } catch (err) {
            unlockSubmit();
            showClientError('Lỗi kết nối tới cổng ZaloPay Sandbox: ' + (err.message || 'Vui lòng thử lại.'));
        }
    }

    function openZaloPayModal(data) {
        stopZlpTimers();
        zlpFinalizing = false;
        activeZlpOrderId = data.orderId || '';
        zlpRemainSeconds = Number(data.expiresIn || 300);

        zlpOrderIdEl.textContent = activeZlpOrderId;
        zlpAmountEl.textContent = formatVnd(data.amount);
        zlpOrderInfoEl.textContent = data.orderInfo || '';
        zlpQrImgEl.src = data.qrImgUrl || '';
        zlpPayUrlBtn.href = data.payUrl || '#';
        zlpPayUrlBtn.classList.toggle('d-none', !data.payUrl);

        zlpCheckNowBtn.classList.remove('d-none');
        zlpCheckNowBtn.disabled = false;
        zlpFinalizeBtn.classList.add('d-none');
        zlpCancelBtn.classList.remove('d-none');
        zlpCancelBtn.disabled = false;
        zlpCancelBtn.innerHTML = '<i class="ri-close-circle-line me-1"></i>Hủy phiên thanh toán QR này';

        renderCountdown();
        getModal('zaloPayRideModal').show();

        if (data.status === 'VERIFIED_PAID') {
            handleVerifiedPaidState();
            return;
        }

        setZlpStatus('alert-primary',
            '<i class="ri-loader-4-line me-1"></i>' + (data.message ? (data.message + ' ') : '')
            + 'Vui lòng quét mã QR hoặc bấm <strong>Mở cổng ZaloPay Sandbox</strong> để thanh toán. Hệ thống đang tự đối soát mỗi 3 giây.');

        zlpCountdownTimer = setInterval(function () {
            zlpRemainSeconds--;
            renderCountdown();
            if (zlpRemainSeconds <= 0) {
                pollZaloPayStatus();
            }
        }, 1000);

        zlpPollTimer = setInterval(pollZaloPayStatus, 3000);
    }

    async function pollZaloPayStatus() {
        if (!activeZlpOrderId || zlpFinalizing) return;
        try {
            const res = await fetch(CTX + '/api/zalopay/status?orderId=' + encodeURIComponent(activeZlpOrderId));
            const data = await res.json();
            if (!data.ok) return;

            if (data.status === 'VERIFIED_PAID') {
                handleVerifiedPaidState();
            } else if (data.status === 'COMPLETED') {
                stopZlpTimers();
                window.location.href = data.redirectUrl || (CTX + '/customer/rides?created=1');
            } else if (data.status === 'FAILED' || data.status === 'EXPIRED' || data.status === 'CANCELLED') {
                stopZlpTimers();
                setZlpStatus('alert-danger', '<i class="ri-error-warning-fill me-1"></i>' + (data.message || 'Phiên thanh toán đã hết hạn hoặc bị hủy.'));
                zlpPayUrlBtn.classList.add('d-none');
                zlpCheckNowBtn.classList.add('d-none');
                zlpCancelBtn.textContent = 'Đóng cửa sổ';
            }
        } catch (err) {
            // Giữ polling tiếp khi mạng chập chờn
        }
    }

    function handleVerifiedPaidState() {
        stopZlpTimers();
        setZlpStatus('alert-success', '<i class="ri-checkbox-circle-fill me-1"></i><strong>ZaloPay đã xác nhận thanh toán thành công!</strong> Đang tự động chốt chuyến đi...');
        zlpPayUrlBtn.classList.add('d-none');
        zlpCheckNowBtn.classList.add('d-none');
        zlpCancelBtn.classList.add('d-none');
        zlpFinalizeBtn.classList.remove('d-none');
        finalizeZaloPayOrder();
    }

    async function finalizeZaloPayOrder() {
        if (!activeZlpOrderId || zlpFinalizing) return;
        zlpFinalizing = true;
        zlpFinalizeBtn.disabled = true;
        zlpFinalizeBtn.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang tạo chuyến xe...';

        try {
            const res = await fetch(CTX + '/api/zalopay/finalize', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: new URLSearchParams({ orderId: activeZlpOrderId })
            });
            const data = await res.json();
            if (data.ok) {
                window.location.href = data.redirectUrl || (CTX + '/customer/rides?created=1');
            } else {
                zlpFinalizing = false;
                zlpFinalizeBtn.disabled = false;
                zlpFinalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Thử hoàn tất lại';
                setZlpStatus('alert-warning', '<i class="ri-error-warning-line me-1"></i>' + (data.message || 'Chưa thể chốt đơn, vui lòng bấm Thử hoàn tất lại.'));
            }
        } catch (err) {
            zlpFinalizing = false;
            zlpFinalizeBtn.disabled = false;
            zlpFinalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Thử hoàn tất lại';
            setZlpStatus('alert-warning', '<i class="ri-error-warning-line me-1"></i>Lỗi kết nối khi chốt đơn. Vui lòng bấm Thử hoàn tất lại.');
        }
    }

    zlpCheckNowBtn.addEventListener('click', async function () {
        zlpCheckNowBtn.disabled = true;
        zlpCheckNowBtn.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang đối soát ZaloPay...';
        await pollZaloPayStatus();
        if (zlpPollTimer) {
            zlpCheckNowBtn.disabled = false;
            zlpCheckNowBtn.innerHTML = '<i class="ri-refresh-line me-1"></i>Kiểm tra trạng thái thanh toán ngay';
        }
    });

    zlpFinalizeBtn.addEventListener('click', finalizeZaloPayOrder);

    zlpCancelBtn.addEventListener('click', function () {
        if (!zlpPollTimer) {
            getModal('zaloPayRideModal').hide();
            return;
        }
        getModal('zlpCancelConfirmModal').show();
    });

    btnConfirmCancelZlp.addEventListener('click', async function () {
        btnConfirmCancelZlp.disabled = true;
        try {
            const res = await fetch(CTX + '/api/zalopay/cancel', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: new URLSearchParams({ orderId: activeZlpOrderId })
            });
            const data = await res.json();
            getModal('zlpCancelConfirmModal').hide();
            btnConfirmCancelZlp.disabled = false;

            if (data.alreadyPaid) {
                handleVerifiedPaidState();
                return;
            }
            stopZlpTimers();
            getModal('zaloPayRideModal').hide();
            showClientError('Đã hủy phiên thanh toán ZaloPay QR. Chuyến xe chưa được tạo.');
        } catch (err) {
            btnConfirmCancelZlp.disabled = false;
            getModal('zlpCancelConfirmModal').hide();
            setZlpStatus('alert-danger', 'Lỗi kết nối khi hủy phiên thanh toán.');
        }
    });

    updatePaymentUI();
});
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />