<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Danh sách xe tự lái - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-key-2-line text-success"></i> Thuê xe tự lái toàn quốc</span>
            <h1 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Chọn chiếc xe phù hợp với bạn</h1>
        </div>
        <a href="${ctx}/customer/rentals" class="btn btn-eco-outline btn-sm">
            <i class="ri-file-list-3-line me-1"></i>Đơn thuê &amp; Hóa đơn của tôi
        </a>
    </div>

    <div class="booking-dock mb-4">
        <form action="${ctx}/cars" method="get" class="row g-3 align-items-end" id="carFilterForm">
            <div class="col-md-4 eco-input-group">
                <label for="carQuickSearch">Tìm nhanh tên xe / biển số</label>
                <div class="input-group">
                    <span class="input-group-text bg-white"><i class="ri-search-line"></i></span>
                    <input type="text"
                           id="carQuickSearch"
                           name="q"
                           class="form-control"
                           placeholder="VD: VF 8, CX-5, 51K, 7 chỗ..."
                           value="<c:out value='${param.q}'/>"
                           autocomplete="off">
                    <button type="button" class="btn btn-outline-secondary" id="clearQuickSearch" title="Xóa từ khóa">
                        <i class="ri-close-line"></i>
                    </button>
                </div>
            </div>
            <div class="col-md-3 eco-input-group">
                <label>Tỉnh / Thành phố</label>
                <select name="provinceId" class="form-select">
                    <option value="">Tất cả khu vực</option>
                    <c:forEach var="p" items="${provinces}">
                        <option value="${p.key}" ${selectedProvinceId == p.key.toString() ? 'selected' : ''}><c:out value="${p.value}" /></option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-md-2 eco-input-group">
                <label>Nhiên liệu</label>
                <select name="fuel" class="form-select">
                    <option value="ALL" ${selectedFuel == 'ALL' ? 'selected' : ''}>Tất cả (Điện &amp; Xăng)</option>
                    <option value="ELECTRIC" ${selectedFuel == 'ELECTRIC' ? 'selected' : ''}>Xe điện EV (-15%)</option>
                    <option value="GASOLINE" ${selectedFuel == 'GASOLINE' ? 'selected' : ''}>Xe xăng</option>
                </select>
            </div>
            <div class="col-md-3 d-flex gap-2">
                <button type="submit" class="btn btn-eco flex-grow-1" style="height: 46px;">
                    <i class="ri-filter-3-line me-1"></i>Lọc xe
                </button>
            </div>
        </form>

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mt-3 pt-2 border-top small text-secondary" style="border-color: var(--border-soft) !important;">
            <span id="carResultCount">Đang hiển thị toàn bộ xe phù hợp</span>
            <div class="d-flex flex-wrap gap-1">
                <button type="button" class="btn btn-sm btn-light border quick-tag" data-query="VinFast">VinFast</button>
                <button type="button" class="btn btn-sm btn-light border quick-tag" data-query="Mazda">Mazda</button>
                <button type="button" class="btn btn-sm btn-light border quick-tag" data-query="7 chỗ">7 chỗ</button>
                <button type="button" class="btn btn-sm btn-light border quick-tag" data-query="Số tự động">Số tự động</button>
            </div>
        </div>
    </div>

    <div class="row g-4" id="carListGrid">
        <c:forEach var="car" items="${cars}">
            <div class="col-sm-6 col-lg-3 car-card-item"
                 data-search="<c:out value='${car.name} ${car.licensePlate} ${car.provinceName} ${car.seats} chỗ ${car.transmission} ${car.fuelType}'/>">
                <div class="vehicle-card h-100 d-flex flex-column">
                    <div class="vehicle-thumb">
                        <img src="${car.thumbnail}" alt="<c:out value='${car.name}'/>">
                        <c:if test="${car.fuelType == 'ELECTRIC'}">
                            <span class="badge-ev"><i class="ri-flashlight-fill me-1"></i>Xe điện -15%</span>
                        </c:if>
                    </div>
                    <div class="p-3 d-flex flex-column flex-grow-1">
                        <div class="d-flex justify-content-between small text-secondary mb-1">
                            <span><i class="ri-map-pin-2-line me-1"></i><c:out value="${car.provinceName}" /></span>
                            <span class="fw-semibold text-dark"><i class="ri-star-fill text-warning me-1"></i>${car.avgRating} (${car.tripCount})</span>
                        </div>
                        <h6 class="fw-bold mb-1"><c:out value="${car.name}" /></h6>
                        <div class="small text-secondary mb-2">Biển số: <strong><c:out value="${car.licensePlate}" /></strong> • Pin/Xăng giao: <strong>${car.batteryOrFuelPercent}%</strong></div>
                        <div class="d-flex gap-1 mb-3">
                            <span class="spec-chip">${car.seats} chỗ</span>
                            <span class="spec-chip">${car.transmission}</span>
                        </div>
                        <div class="mt-auto pt-2 border-top d-flex justify-content-between align-items-center" style="border-color: var(--border-soft) !important;">
                            <div>
                                <span class="price-tag"><fmt:formatNumber value="${car.pricePerDay}" type="number" groupingUsed="true" />đ</span>
                                <span class="small text-secondary">/ngày</span>
                            </div>
                            <a href="${ctx}/car/detail?id=${car.id}" class="btn btn-eco btn-sm px-3">Chi tiết &amp; Đặt</a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>

    <div id="emptySearchState" class="text-center py-5 d-none">
        <p class="text-secondary mb-2">Không tìm thấy xe khớp với từ khóa hiện tại.</p>
        <button type="button" class="btn btn-eco-outline btn-sm" id="resetSearchBtn">Xem lại tất cả xe</button>
    </div>
</main>

<script>
(function () {
    const input = document.getElementById('carQuickSearch');
    const clearBtn = document.getElementById('clearQuickSearch');
    const resetBtn = document.getElementById('resetSearchBtn');
    const countEl = document.getElementById('carResultCount');
    const emptyEl = document.getElementById('emptySearchState');
    const items = Array.from(document.querySelectorAll('#carListGrid .car-card-item'));

    const MIN_SIMILARITY = 0.85; // ngưỡng giống tối thiểu 85%

    // 1. Bỏ dấu, chuyển thường, bỏ ký tự đặc biệt thừa
    function normalize(str) {
        return (str || '')
            .toLowerCase()
            .normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .replace(/đ/g, 'd')
            .replace(/[^a-z0-9\s]/g, ' ')
            .replace(/\s+/g, ' ')
            .trim();
    }

    // 2. Nén bỏ toàn bộ khoảng trắng để bắt dính liền (VD: "toyota2020" == "toyota 2020")
    function compact(str) {
        return normalize(str).replace(/\s+/g, '');
    }

    // 3. Thuật toán Levenshtein tính độ giống (0..1)
    function similarity(a, b) {
        if (!a && !b) return 1;
        if (!a || !b) return 0;
        if (a === b) return 1;

        const m = a.length;
        const n = b.length;
        const dp = Array.from({ length: m + 1 }, () => new Array(n + 1).fill(0));

        for (let i = 0; i <= m; i++) dp[i][0] = i;
        for (let j = 0; j <= n; j++) dp[0][j] = j;

        for (let i = 1; i <= m; i++) {
            for (let j = 1; j <= n; j++) {
                const cost = a[i - 1] === b[j - 1] ? 0 : 1;
                dp[i][j] = Math.min(
                    dp[i - 1][j] + 1,
                    dp[i][j - 1] + 1,
                    dp[i - 1][j - 1] + cost
                );
            }
        }
        return 1 - dp[m][n] / Math.max(m, n);
    }

    // 4. Tách chuỗi dính chữ-số (VD: "toyota2020" -> ["toyota", "2020"])
    function splitAlphaNum(str) {
        return normalize(str)
            .replace(/([a-z])(\d)/g, '$1 $2')
            .replace(/(\d)([a-z])/g, '$1 $2')
            .split(/\s+/)
            .filter(Boolean);
    }

    // 5. Kiểm tra 1 từ khóa có khớp với chuỗi dữ liệu xe hay không (>= 85%)
    function matchTerm(term, rawHay, normHay, compactHay, hayWords) {
        if (!term) return true;
        const compactTerm = term.replace(/\s+/g, '');

        // Khớp chính xác chuỗi thường hoặc chuỗi dính liền
        if (normHay.includes(term) || compactHay.includes(compactTerm)) {
            return true;
        }

        // Khớp từng token đã tách chữ/số (VD: "toyota2020" -> "toyota" & "2020")
        const subTerms = splitAlphaNum(term);
        if (subTerms.length > 1) {
            return subTerms.every(st => matchTerm(st, rawHay, normHay, compactHay, hayWords));
        }

        // Fuzzy >= 85% với từng từ trong tên/thông tin xe
        for (const w of hayWords) {
            if (similarity(compactTerm, w) >= MIN_SIMILARITY) {
                return true;
            }
        }

        // Fuzzy >= 85% trượt trên chuỗi dính liền (dành cho từ dài dính nhau)
        if (compactTerm.length >= 4 && compactHay.length >= compactTerm.length) {
            const win = compactTerm.length;
            for (let i = 0; i <= compactHay.length - win; i++) {
                const slice = compactHay.slice(i, i + win);
                if (similarity(compactTerm, slice) >= MIN_SIMILARITY) {
                    return true;
                }
            }
        }

        return false;
    }

    function applyFilter() {
        const rawQuery = input.value.trim();
        const terms = normalize(rawQuery).split(/\s+/).filter(Boolean);
        let visible = 0;

        items.forEach(item => {
            const rawHay = item.getAttribute('data-search') || '';
            const normHay = normalize(rawHay);
            const compactHay = normHay.replace(/\s+/g, '');
            const hayWords = splitAlphaNum(rawHay);

            const match = terms.every(t => matchTerm(t, rawHay, normHay, compactHay, hayWords));
            item.classList.toggle('d-none', !match);
            if (match) visible++;
        });

        if (countEl) {
            countEl.textContent = terms.length
                ? `Tìm thấy ${visible}/${items.length} xe khớp "${rawQuery}" (hỗ trợ gõ dính & gần đúng ≥85%)`
                : `Đang hiển thị ${items.length} xe`;
        }
        if (emptyEl) {
            emptyEl.classList.toggle('d-none', visible > 0);
        }
    }

    input?.addEventListener('input', applyFilter);
    clearBtn?.addEventListener('click', () => {
        input.value = '';
        applyFilter();
        input.focus();
    });
    resetBtn?.addEventListener('click', () => {
        input.value = '';
        applyFilter();
    });
    document.querySelectorAll('.quick-tag').forEach(btn => {
        btn.addEventListener('click', () => {
            input.value = btn.dataset.query || '';
            applyFilter();
        });
    });

    applyFilter();
})();
</script>
<jsp:include page="/WEB-INF/views/common/footer.jsp" />