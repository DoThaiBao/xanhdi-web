<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="isLoggedIn" value="${not empty sessionScope.currentUser}" />
<c:set var="pageTitle" value="${driver.vehicleName} (${driver.shortName}) - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="mb-3 small">
        <a href="${ctx}/ride/book" class="text-secondary text-decoration-none">
            <i class="ri-arrow-left-line me-1"></i>Quay lại danh sách xe có tài xế
        </a>
    </div>

    <c:if test="${not empty rideError}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-4 d-flex align-items-center gap-2">
            <i class="ri-error-warning-fill fs-5"></i>
            <span><c:out value="${rideError}" /></span>
        </div>
    </c:if>

    <div class="row g-4">
        <!-- CỘT TRÁI: THÔNG TIN XE, CHỈ SỐ TÀI XẾ & LỊCH BẬN ĐÃ ẨN DANH -->
        <div class="col-lg-7 d-flex flex-column gap-4">
            <div class="bg-white border rounded-4 overflow-hidden shadow-sm" style="border-color: var(--border-soft) !important;">
                <img src="${driver.thumbnail}" class="w-100" style="max-height: 340px; object-fit: cover;" alt="<c:out value='${driver.vehicleName}'/>">
                <div class="p-4">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                        <span class="eco-pill"><c:out value="${driver.vehicleClassLabel}" /></span>
                        <span class="badge bg-light text-secondary border">
                            <i class="ri-lock-line me-1"></i>SĐT &amp; họ tên đầy đủ mở sau khi đặt
                        </span>
                    </div>

                    <h1 class="h3 fw-bold mb-1" style="color: var(--eco-dark);">
                        <c:out value="${driver.vehicleName}" /> • <span class="text-success"><c:out value="${driver.shortName}" /></span>
                    </h1>
                    <p class="small text-secondary mb-3"><c:out value="${driver.bio}" /></p>

                    <div class="row g-2 text-center small mb-3">
                        <div class="col-6 col-sm-3">
                            <div class="p-2 rounded-3 bg-light">
                                <strong class="text-success fs-6">${driver.diligenceScore}%</strong>
                                <div class="text-secondary" style="font-size: 0.72rem;">Độ chuyên cần</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-2 rounded-3 bg-light">
                                <strong class="text-dark fs-6"><i class="ri-star-fill text-warning me-1"></i>${driver.avgRating}</strong>
                                <div class="text-secondary" style="font-size: 0.72rem;">Chất lượng (${driver.ratingCount})</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-2 rounded-3 bg-light">
                                <strong>${driver.seats} chỗ</strong>
                                <div class="text-secondary" style="font-size: 0.72rem;">Biển: <c:out value="${driver.maskedPlate}" /></div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-2 rounded-3 bg-light">
                                <strong>${driver.completedTrips} chuyến</strong>
                                <div class="text-secondary" style="font-size: 0.72rem;">${driver.experienceYears} năm KN</div>
                            </div>
                        </div>
                    </div>

                    <div class="p-3 rounded-3 small" style="background: var(--eco-bg); border: 1px solid var(--border-soft);">
                        <div class="fw-bold mb-2" style="color: var(--eco-dark);">
                            <i class="ri-calendar-event-line text-success me-1"></i>Lịch trình bận đã đặt của <c:out value="${driver.shortName}" />
                        </div>
                        <c:choose>
                            <c:when test="${empty busySlots}">
                                <div class="text-success">Hiện chưa có lịch trùng — tài xế đang rảnh hoàn toàn.</div>
                            </c:when>
                            <c:otherwise>
                                <div class="d-flex flex-wrap gap-2">
                                    <c:forEach var="slot" items="${busySlots}">
                                        <span class="badge rounded-pill bg-warning-subtle text-warning-emphasis border border-warning-subtle px-3 py-2">
                                            <i class="ri-time-fill me-1"></i>Đã kín: <c:out value="${slot.slotRangeText}" /> (<c:out value="${slot.tripTypeLabel}" />)
                                        </span>
                                    </c:forEach>
                                </div>
                                <div class="text-secondary mt-2" style="font-size: 0.74rem;">
                                    Khung giờ trên đã bao gồm thời gian di chuyển dự kiến + thời gian đệm quay đầu/sạc pin (30–60 phút).
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: TỰ ĐỘNG LẤY VỊ TRÍ, TÍNH KM BẰNG MAP API & ĐẶT ĐÍCH DANH -->
        <div class="col-lg-5">
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h5 class="fw-bold pb-3 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                    Đặt đích danh <c:out value="${driver.shortName}" />
                </h5>

                <div class="p-3 rounded-3 small mb-3"
                     style="background: ${feasibility.feasible ? '#F0FDF4' : '#FEF2F2'}; border: 1px solid ${feasibility.feasible ? '#BBF7D0' : '#FECACA'};">
                    <div class="fw-bold ${feasibility.feasible ? 'text-success' : 'text-danger'} mb-1">
                        <i class="ri-${feasibility.feasible ? 'checkbox-circle-fill' : 'error-warning-fill'} me-1"></i>
                        ${feasibility.feasible ? 'Lịch trình khả thi — Có thể đặt ngay' : 'Lịch trình không khả thi'}
                    </div>
                    <div class="text-secondary" style="font-size: 0.78rem;"><c:out value="${feasibility.reason}" /></div>
                </div>

                <form action="${ctx}/ride/detail" method="post" id="directRideForm" class="d-grid gap-3"
                      data-confirm-title="Xác nhận đặt đích danh ${driver.shortName}"
                      data-confirm-msg="Bạn chắc chắn muốn đặt chuyến với tài xế này?"
                      data-confirm-btn="Đồng ý đặt chuyến">
                    <input type="hidden" name="driverId" value="${driver.id}">
                    <!-- KM TÍNH TỰ ĐỘNG TỪ MAP API, KHÔNG CẦN NHẬP TAY -->
                    <input type="hidden" name="distanceKm" id="drKm" value="${selectedKm}">

                    <div class="row g-2">
                        <div class="col-6 eco-input-group">
                            <label>Loại chuyến *</label>
                            <select name="tripType" id="drTripType" class="form-select">
                                <option value="ONE_WAY" ${selectedTripType == 'ONE_WAY' ? 'selected' : ''}>Một chiều</option>
                                <option value="ROUND_TRIP" ${selectedTripType == 'ROUND_TRIP' ? 'selected' : ''}>Khứ hồi (-15%)</option>
                                <option value="AIRPORT" ${selectedTripType == 'AIRPORT' ? 'selected' : ''}>Đưa đón sân bay</option>
                            </select>
                        </div>
                        <div class="col-6 eco-input-group">
                            <label>Thời gian đón *</label>
                            <input type="datetime-local" name="pickupTime" id="drTime" class="form-control" value="${selectedTimeISO}" required>
                        </div>
                    </div>

                    <!-- ĐIỂM ĐÓN + NÚT LẤY VỊ TRÍ HIỆN TẠI NGAY KẾ BÊN -->
                    <div class="eco-input-group">
                        <label>Điểm đón tại <c:out value="${driver.provinceName}" /> (có thể bổ sung số nhà/hẻm) *</label>
                        <div class="input-group">
                            <input type="text" name="pickupAddress" id="drPickup" class="form-control"
                                   placeholder="Nhập hoặc bấm vị trí hiện tại..." required>
                            <button type="button" id="btnLocateMe" class="btn btn-eco-outline px-3 text-nowrap"
                                    title="Lấy vị trí GPS hiện tại của bạn">
                                <i class="ri-crosshair-2-line me-1"></i>Vị trí của tôi
                            </button>
                        </div>
                        <div id="locateStatus" class="small text-secondary mt-1" style="font-size: 0.74rem;"></div>
                    </div>

                    <!-- ĐIỂM ĐẾN -->
                    <div class="eco-input-group">
                        <label>Điểm đến *</label>
                        <input type="text" name="dropoffAddress" id="drDropoff" class="form-control"
                               placeholder="VD: Sân bay Phú Bài / 45 Trần Phú, Huế" required>
                        <div id="routeApiStatus" class="small text-secondary mt-1" style="font-size: 0.74rem;">
                            Quãng đường (km) sẽ tự động tính qua bản đồ khi nhập đủ điểm đón &amp; điểm đến.
                        </div>
                    </div>

                    <div class="eco-input-group">
                        <label>Ghi chú cho tài xế</label>
                        <input type="text" name="note" class="form-control" placeholder="VD: Có 2 vali, cần xuất hóa đơn...">
                    </div>

                    <div class="eco-input-group">
                        <label>Phương thức thanh toán *</label>
                        <select name="paymentMethod" id="drPayMethod" class="form-select">
                            <option value="WALLET">Ví XanhDi (Số dư: <fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ)</option>
                            <option value="BANK">Chuyển khoản Ngân hàng / VietQR</option>
                            <option value="CASH">Tiền mặt trực tiếp cho tài xế</option>
                        </select>
                    </div>

                    <div id="drVoucherWrap" class="eco-input-group">
                        <label>Mã giảm giá (Voucher theo phương thức)</label>
                        <div class="input-group input-group-sm">
                            <input type="text" name="voucherCode" id="drVoucherInput" class="form-control text-uppercase" placeholder="VD: VIXANH50 hoặc VIETQR30">
                            <button type="button" id="drApplyV" class="btn btn-eco">Áp dụng</button>
                        </div>
                        <div id="drVoucherMsg" class="small text-secondary mt-1"></div>
                        <div class="d-flex flex-wrap gap-1 mt-1">
                            <c:forEach var="v" items="${vouchers}">
                                <button type="button" class="btn btn-eco-outline btn-sm py-0 px-2 dr-v-chip" style="font-size: 0.72rem;"
                                        data-channel="${v.paymentChannel}" data-code="${v.code}"
                                        data-type="${v.discountType}" data-val="${v.value}"
                                        data-max="${v.maxDiscount}" data-min="${v.minOrderAmount}">${v.code}</button>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- TÓM TẮT GIÁ + KM TỰ ĐỘNG -->
                    <div class="p-3 rounded-3 small" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                        <div class="d-flex justify-content-between mb-1">
                            <span>Quãng đường Map API:</span>
                            <strong><span id="drSumKm">${selectedKm}</span> km <span id="drSumMins" class="text-secondary fw-normal"></span></strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1">
                            <span>Cước gốc:</span>
                            <strong id="drSumBase"><fmt:formatNumber value="${fare.baseFare}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1 text-success">
                            <span>Ưu đãi xe điện EV:</span>
                            <strong id="drSumEv">-<fmt:formatNumber value="${fare.evDiscount}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-1 text-success">
                            <span>Voucher XanhDi trợ giá:</span>
                            <strong id="drSumVoucher">-0đ</strong>
                        </div>
                        <div class="d-flex justify-content-between pt-2 border-top fw-bold" style="border-color: #b7e6d1 !important;">
                            <span>Tổng thanh toán:</span>
                            <strong class="fs-5 text-success" id="drSumTotal"><fmt:formatNumber value="${fare.subtotalBeforeVoucher}" type="number" groupingUsed="true" />đ</strong>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${not isLoggedIn}">
                            <a href="${ctx}/login" class="btn btn-eco w-100 py-2">Đăng nhập để đặt tài xế</a>
                        </c:when>
                        <c:when test="${isSelfDriver}">
                            <button type="button" class="btn btn-secondary w-100 py-2" disabled>Không thể tự đặt tài khoản của mình</button>
                        </c:when>
                        <c:otherwise>
                            <button type="submit" id="drSubmitBtn" class="btn btn-eco w-100 py-2" style="height: 46px;">
                                <i class="ri-check-double-line me-1"></i>Xác nhận đặt đích danh <c:out value="${driver.shortName}" />
                            </button>
                        </c:otherwise>
                    </c:choose>
                </form>
            </div>
        </div>
    </div>
</main>

<script>
    (function initDirectRideWithMapApi() {
        const vehicleClass = '${driver.vehicleClass}';
        const walletBalance = Number('${walletBalance != null ? walletBalance : 0}') || 0;

        const form = document.getElementById('directRideForm');
        const tripEl = document.getElementById('drTripType');
        const kmInput = document.getElementById('drKm');
        const pickupEl = document.getElementById('drPickup');
        const dropoffEl = document.getElementById('drDropoff');
        const btnLocate = document.getElementById('btnLocateMe');
        const locateStatus = document.getElementById('locateStatus');
        const routeStatus = document.getElementById('routeApiStatus');
        const payEl = document.getElementById('drPayMethod');
        const vWrap = document.getElementById('drVoucherWrap');
        const vInput = document.getElementById('drVoucherInput');
        const vMsg = document.getElementById('drVoucherMsg');
        const chips = document.querySelectorAll('.dr-v-chip');
        const submitBtn = document.getElementById('drSubmitBtn');

        let pickupCoords = null;
        let dropoffCoords = null;
        let routeTimer = null;
        let lastRouteMins = null;

        function recalc() {
            const km = Math.max(2, Number(kmInput.value) || 2);
            const trip = tripEl.value;
            const pay = payEl.value;

            vWrap.classList.toggle('d-none', pay === 'CASH');
            chips.forEach(c => c.classList.toggle('d-none', c.dataset.channel !== pay));

            let openFee = 25000, perKm = 17000, isEV = false, cap = 0;
            if (vehicleClass === 'EV_4') { openFee = 20000; perKm = 13000; isEV = true; cap = 300000; }
            else if (vehicleClass === 'EV_7') { openFee = 25000; perKm = 16000; isEV = true; cap = 400000; }

            let base = openFee + km * perKm;
            if (trip === 'ROUND_TRIP') base = Math.round(base * 1.85);
            else if (trip === 'AIRPORT') base += 30000;

            const evDiscount = isEV ? Math.min(Math.round(base * 0.15), cap) : 0;
            const subtotal = Math.max(0, base - evDiscount);

            let vDiscount = 0;
            const code = (vInput.value || '').trim().toUpperCase();
            if (pay === 'CASH') {
                vInput.value = '';
                vMsg.textContent = '';
            } else if (code) {
                const chip = Array.from(chips).find(c => c.dataset.code === code);
                if (!chip || chip.dataset.channel !== pay) {
                    vMsg.className = 'small text-danger mt-1';
                    vMsg.textContent = 'Mã không hợp lệ với phương thức thanh toán hiện tại.';
                } else if (subtotal < Number(chip.dataset.min)) {
                    vMsg.className = 'small text-danger mt-1';
                    vMsg.textContent = 'Đơn chưa đạt mức tối thiểu ' + Number(chip.dataset.min).toLocaleString('vi-VN') + 'đ.';
                } else {
                    const rawD = chip.dataset.type === 'PERCENT'
                        ? Math.min(Math.round(subtotal * (Number(chip.dataset.val) / 100)), Number(chip.dataset.max))
                        : Number(chip.dataset.val);
                    vDiscount = Math.min(rawD, Math.max(0, Math.round(base * 0.50) - evDiscount), subtotal);
                    vMsg.className = 'small text-success fw-semibold mt-1';
                    vMsg.textContent = 'Đã áp dụng ' + code + ' (-' + vDiscount.toLocaleString('vi-VN') + 'đ).';
                }
            } else {
                vMsg.textContent = '';
            }

            const total = Math.max(0, subtotal - vDiscount);
            document.getElementById('drSumKm').textContent = km;
            document.getElementById('drSumMins').textContent = lastRouteMins ? '(~' + lastRouteMins + ' phút chạy)' : '';
            document.getElementById('drSumBase').textContent = base.toLocaleString('vi-VN') + 'đ';
            document.getElementById('drSumEv').textContent = '-' + evDiscount.toLocaleString('vi-VN') + 'đ';
            document.getElementById('drSumVoucher').textContent = '-' + vDiscount.toLocaleString('vi-VN') + 'đ';
            document.getElementById('drSumTotal').textContent = total.toLocaleString('vi-VN') + 'đ';

            if (submitBtn) {
                const lack = (pay === 'WALLET' && walletBalance < total);
                submitBtn.disabled = lack;
                submitBtn.textContent = lack
                    ? 'Số dư Ví chính không đủ'
                    : 'Xác nhận đặt đích danh ${driver.shortName} (' + km + 'km • ' + total.toLocaleString('vi-VN') + 'đ)';
            }

            form.dataset.confirmMsg = 'Xác nhận đặt đích danh ${driver.shortName} (${driver.vehicleName}) quãng đường '
                + km + 'km, tổng cước ' + total.toLocaleString('vi-VN') + 'đ?';
        }

        async function geocodeAddress(query) {
            const url = 'https://nominatim.openstreetmap.org/search?format=json&countrycodes=vn&limit=1&q='
                      + encodeURIComponent(query);
            const res = await fetch(url, { headers: { 'Accept-Language': 'vi' } });
            if (!res.ok) return null;
            const data = await res.json();
            if (!Array.isArray(data) || !data.length) return null;
            return {
                lat: parseFloat(data[0].lat),
                lon: parseFloat(data[0].lon),
                displayName: data[0].display_name
            };
        }

        async function calculateRouteKm() {
            const pText = pickupEl.value.trim();
            const dText = dropoffEl.value.trim();
            if (pText.length < 3 || dText.length < 3) return;

            routeStatus.className = 'small text-secondary mt-1';
            routeStatus.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang tính quãng đường qua Map API...';

            try {
                const origin = pickupCoords || await geocodeAddress(pText);
                const dest = dropoffCoords || await geocodeAddress(dText);

                if (origin && dest) {
                    const osrmUrl = 'https://router.project-osrm.org/route/v1/driving/'
                                  + origin.lon + ',' + origin.lat + ';' + dest.lon + ',' + dest.lat
                                  + '?overview=false';
                    const rRes = await fetch(osrmUrl);
                    if (rRes.ok) {
                        const rData = await rRes.json();
                        if (rData.routes && rData.routes.length > 0) {
                            const km = Math.max(2, Math.round(rData.routes[0].distance / 1000));
                            lastRouteMins = Math.max(5, Math.round(rData.routes[0].duration / 60));
                            kmInput.value = km;
                            routeStatus.className = 'small text-success fw-semibold mt-1';
                            routeStatus.innerHTML = '<i class="ri-route-line me-1"></i>Map API: ' + km + ' km (~' + lastRouteMins + ' phút di chuyển)';
                            recalc();
                            return;
                        }
                    }
                }

                // Dự phòng thông minh nếu địa chỉ nhập tự do chưa tra cứu được tọa độ
                const combined = (pText + ' ' + dText).toLowerCase();
                let fallbackKm = 18;
                if (combined.includes('sân bay')) fallbackKm = 22;
                else if (combined.includes('đà nẵng') && combined.includes('huế')) fallbackKm = 95;
                else if (combined.includes('hội an')) fallbackKm = 32;
                else fallbackKm = Math.max(5, Math.min(120, Math.round((pText.length + dText.length) * 0.6)));

                lastRouteMins = Math.round((fallbackKm / 40) * 60);
                kmInput.value = fallbackKm;
                routeStatus.className = 'small text-secondary mt-1';
                routeStatus.innerHTML = '<i class="ri-map-pin-2-line me-1"></i>Ước tính quãng đường: ~' + fallbackKm + ' km (bạn vẫn có thể chỉnh thêm số nhà/hẻm)';
                recalc();
            } catch (err) {
                routeStatus.className = 'small text-secondary mt-1';
                routeStatus.textContent = 'Đang dùng ước lượng quãng đường mặc định cho lộ trình.';
                recalc();
            }
        }

        function scheduleRouteCalc() {
            clearTimeout(routeTimer);
            routeTimer = setTimeout(calculateRouteKm, 550);
        }

        btnLocate.addEventListener('click', function () {
            if (!navigator.geolocation) {
                locateStatus.className = 'small text-danger mt-1';
                locateStatus.textContent = 'Trình duyệt không hỗ trợ định vị GPS.';
                return;
            }
            locateStatus.className = 'small text-secondary mt-1';
            locateStatus.innerHTML = '<i class="ri-loader-4-line me-1"></i>Đang lấy vị trí hiện tại của bạn...';

            navigator.geolocation.getCurrentPosition(async function (pos) {
                const lat = pos.coords.latitude;
                const lon = pos.coords.longitude;
                pickupCoords = { lat: lat, lon: lon };

                try {
                    const revUrl = 'https://nominatim.openstreetmap.org/reverse?format=json&lat='
                                 + lat + '&lon=' + lon + '&zoom=18&addressdetails=1';
                    const res = await fetch(revUrl, { headers: { 'Accept-Language': 'vi' } });
                    if (res.ok) {
                        const data = await res.json();
                        const addr = data.display_name || ('Vị trí GPS (' + lat.toFixed(5) + ', ' + lon.toFixed(5) + ')');
                        pickupEl.value = addr;
                        locateStatus.className = 'small text-success fw-semibold mt-1';
                        locateStatus.innerHTML = '<i class="ri-checkbox-circle-fill me-1"></i>Đã lấy vị trí hiện tại — bạn có thể thêm số nhà/hẻm cụ thể.';
                    }
                } catch (e) {
                    pickupEl.value = 'Vị trí GPS (' + lat.toFixed(5) + ', ' + lon.toFixed(5) + ')';
                    locateStatus.className = 'small text-success mt-1';
                    locateStatus.textContent = 'Đã gắn tọa độ vị trí của bạn.';
                }
                scheduleRouteCalc();
            }, function () {
                locateStatus.className = 'small text-warning-emphasis mt-1';
                locateStatus.textContent = 'Không lấy được vị trí GPS (hãy cấp quyền vị trí hoặc nhập địa chỉ điểm đón).';
            }, { enableHighAccuracy: true, timeout: 10000 });
        });

        pickupEl.addEventListener('input', function () {
            pickupCoords = null;
            scheduleRouteCalc();
        });
        dropoffEl.addEventListener('input', function () {
            dropoffCoords = null;
            scheduleRouteCalc();
        });

        [tripEl, payEl].forEach(el => el.addEventListener('change', recalc));
        document.getElementById('drApplyV').addEventListener('click', recalc);
        chips.forEach(c => c.addEventListener('click', () => {
            vInput.value = c.dataset.code;
            recalc();
        }));

        recalc();
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />