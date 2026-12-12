<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="${driver.vehicleName} - Đặt xe có tài xế | XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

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
                        <div class="fw-semibold text-dark mb-1"><i class="ri-shield-check-line text-success me-1"></i>Cam kết tính cước minh bạch</div>
                        <div class="text-secondary">
                            Quãng đường được hệ thống tự động đo theo tuyến đường ô tô thực tế. Chỉ phục vụ điểm đón trong phạm vi khu vực hoạt động của tài xế.
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: FORM ĐẶT CHUYẾN TỰ ĐỘNG TÍNH QUÃNG ĐƯỜNG -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h2 class="h5 fw-bold mb-1" style="color: var(--eco-dark);">Đặt chuyến xe với tài xế</h2>
                <p class="small text-secondary mb-4">
                    Chọn điểm đón &amp; điểm đến từ danh sách gợi ý để hệ thống tự động kiểm duyệt tuyến đường và tính cước.
                </p>

                <c:if test="${not empty rideError}">
                    <div class="alert alert-danger rounded-3 small d-flex align-items-center gap-2 mb-3">
                        <i class="ri-error-warning-fill fs-5"></i>
                        <span><c:out value="${rideError}" /></span>
                    </div>
                </c:if>

                <c:if test="${isSelfDriver}">
                    <div class="alert alert-warning rounded-3 small mb-3">
                        Bạn đang đăng nhập bằng chính tài khoản tài xế này nên không thể tự đặt chuyến.
                    </div>
                </c:if>

                <form action="${ctx}/ride/detail" method="post" id="directBookingForm" autocomplete="off">
                    <input type="hidden" name="driverId" value="${driver.id}">
                    <input type="hidden" name="pickupLat" id="pickupLat">
                    <input type="hidden" name="pickupLng" id="pickupLng">
                    <input type="hidden" name="dropoffLat" id="dropoffLat">
                    <input type="hidden" name="dropoffLng" id="dropoffLng">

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

                    <!-- ĐIỂM ĐÓN (BẮT BUỘC CHỌN TỪ GỢI Ý / GPS) -->
                    <div class="mb-3 eco-input-group addr-suggest-wrap">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="mb-0">Điểm đón <span class="text-danger">*</span></label>
                            <button type="button" id="btnUseMyGps" class="btn btn-link btn-sm p-0 text-success text-decoration-none fw-semibold" style="font-size: 0.78rem;">
                                <i class="ri-crosshair-2-line me-1"></i>Dùng vị trí hiện tại
                            </button>
                        </div>
                        <input type="text" name="pickupAddress" id="pickupAddressInput" class="form-control"
                               placeholder="Nhập địa chỉ đón (VD: Sân bay Tân Sơn Nhất, Chợ Bến Thành...)" required>
                        <div id="pickupSuggestList" class="addr-suggest-list d-none"></div>
                    </div>

                    <!-- ĐIỂM ĐẾN (BẮT BUỘC CHỌN TỪ GỢI Ý) -->
                    <div class="mb-3 eco-input-group addr-suggest-wrap">
                        <label>Điểm đến <span class="text-danger">*</span></label>
                        <input type="text" name="dropoffAddress" id="dropoffAddressInput" class="form-control"
                               placeholder="Nhập địa chỉ trả khách cụ thể..." required>
                        <div id="dropoffSuggestList" class="addr-suggest-list d-none"></div>
                    </div>

                    <!-- KHUNG TỰ ĐỘNG ĐO QUÃNG ĐƯỜNG & KIỂM DUYỆT (KHÔNG CHO SỬA TAY) -->
                    <div id="routeStatusBox" class="route-status-box mb-4">
                        <div class="d-flex align-items-center gap-2">
                            <i class="ri-route-line fs-5 text-secondary" id="routeStatusIcon"></i>
                            <div class="flex-grow-1">
                                <div class="fw-semibold" id="routeStatusTitle">Chưa xác định lộ trình</div>
                                <div class="small" id="routeStatusDesc">
                                    Hãy chọn cả Điểm đón và Điểm đến từ danh sách gợi ý để hệ thống tự động tính quãng đường.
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
                                    <span class="fw-semibold small">Ngân hàng / QR</span>
                                    <div class="text-secondary mt-1" style="font-size: 0.72rem;">Hỗ trợ dùng Voucher</div>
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
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6 eco-input-group">
                            <label>Mã ưu đãi (chỉ Ví / VietQR)</label>
                            <input type="text" name="voucherCode" class="form-control text-uppercase" placeholder="Nhập mã nếu có">
                        </div>
                        <div class="col-md-6 eco-input-group">
                            <label>Ghi chú cho tài xế</label>
                            <input type="text" name="note" class="form-control" placeholder="Số hành lý, sảnh đón...">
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

<script>
(function () {
    const CTX = '${ctx}';
    const DRIVER_ID = '${driver.id}';
    const IS_SELF_DRIVER = ${isSelfDriver ? 'true' : 'false'};

    const pickupInput = document.getElementById('pickupAddressInput');
    const dropoffInput = document.getElementById('dropoffAddressInput');
    const pickupLatEl = document.getElementById('pickupLat');
    const pickupLngEl = document.getElementById('pickupLng');
    const dropoffLatEl = document.getElementById('dropoffLat');
    const dropoffLngEl = document.getElementById('dropoffLng');
    const pickupList = document.getElementById('pickupSuggestList');
    const dropoffList = document.getElementById('dropoffSuggestList');

    const tripTypeEl = document.getElementById('tripTypeSelect');
    const pickupTimeEl = document.getElementById('pickupTimeInput');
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
    let checkController = null;

    function formatVnd(num) {
        return Number(num || 0).toLocaleString('vi-VN') + 'đ';
    }

    function resetSummary() {
        summaryKmText.textContent = '--';
        summaryBaseFare.textContent = '--';
        summaryEvDiscount.textContent = '0đ';
        summaryTotalFare.textContent = '--';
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
        btnSubmit.innerHTML = '<i class="ri-check-double-line me-1"></i>Đặt chuyến ngay';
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
                'Vui lòng chọn cả Điểm đón và Điểm đến từ danh sách gợi ý để hệ thống tự tính quãng đường.');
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

            summaryKmText.textContent = data.distanceKm;
            summaryBaseFare.textContent = formatVnd(data.baseFare);
            summaryEvDiscount.textContent = data.evDiscount > 0 ? ('-' + formatVnd(data.evDiscount)) : '0đ';
            summaryTotalFare.textContent = formatVnd(data.subtotal);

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

    function bindAutocomplete(inputEl, listEl, latEl, lngEl) {
        let timer = null;

        inputEl.addEventListener('input', function () {
            // Hễ người dùng tự sửa chữ thì xóa tọa độ cũ -> bắt buộc chọn lại từ gợi ý
            latEl.value = '';
            lngEl.value = '';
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
                        listEl.innerHTML = '<div class="addr-suggest-item text-danger"><i class="ri-error-warning-line"></i><span>Không tìm thấy địa chỉ hợp lệ tại Việt Nam</span></div>';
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
                            inputEl.value = it.display_name;
                            latEl.value = it.lat;
                            lngEl.value = it.lon;
                            listEl.classList.add('d-none');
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

    bindAutocomplete(pickupInput, pickupList, pickupLatEl, pickupLngEl);
    bindAutocomplete(dropoffInput, dropoffList, dropoffLatEl, dropoffLngEl);

    tripTypeEl.addEventListener('change', verifyRouteWithServer);
    pickupTimeEl.addEventListener('change', verifyRouteWithServer);

    if (btnGps) {
        btnGps.addEventListener('click', function () {
            if (!navigator.geolocation) {
                alert('Trình duyệt không hỗ trợ định vị GPS.');
                return;
            }
            btnGps.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang định vị...';
            navigator.geolocation.getCurrentPosition(async function (pos) {
                const lat = pos.coords.latitude;
                const lng = pos.coords.longitude;
                try {
                    const res = await fetch('https://nominatim.openstreetmap.org/reverse?format=json&lat=' + lat + '&lon=' + lng, {
                        headers: { 'Accept-Language': 'vi' }
                    });
                    const data = await res.json();
                    pickupInput.value = (data && data.display_name) ? data.display_name : (lat.toFixed(5) + ', ' + lng.toFixed(5));
                } catch (e) {
                    pickupInput.value = lat.toFixed(5) + ', ' + lng.toFixed(5);
                }
                pickupLatEl.value = lat;
                pickupLngEl.value = lng;
                btnGps.innerHTML = '<i class="ri-crosshair-2-line me-1"></i>Dùng vị trí hiện tại';
                verifyRouteWithServer();
            }, function () {
                btnGps.innerHTML = '<i class="ri-crosshair-2-line me-1"></i>Dùng vị trí hiện tại';
                alert('Không thể lấy vị trí hiện tại. Vui lòng gõ địa chỉ đón và chọn từ danh sách gợi ý.');
            });
        });
    }

    document.getElementById('directBookingForm').addEventListener('submit', function (e) {
        if (!routeVerified) {
            e.preventDefault();
            alert('Lộ trình chưa hợp lệ hoặc chưa được hệ thống xác nhận. Vui lòng chọn lại điểm đón và điểm đến.');
        }
    });
})();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />