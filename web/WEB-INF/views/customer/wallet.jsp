<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="user" value="${sessionScope.currentUser}" />
<c:set var="pageTitle" value="Ví điện tử XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-wallet-3-line text-success"></i> Ví điện tử XanhDi</span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Quản lý số dư &amp; Ngăn tạm giữ an toàn</h1>
        </div>
        <a href="${ctx}/cars" class="btn btn-eco-outline btn-sm">Thuê xe ngay</a>
    </div>

    <!-- THÔNG BÁO THAO TÁC -->
    <c:if test="${param.msg == 'topup_ok'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">Đã nạp tiền vào Ví chính thành công!</div>
    </c:if>
    <c:if test="${param.msg == 'withdraw_ok'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">Yêu cầu rút tiền về tài khoản ngân hàng đã được xử lý!</div>
    </c:if>
    <c:if test="${param.msg == 'released_24h'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Các khoản đủ 24 giờ an toàn đã được giải ngân sang <strong>Số dư khả dụng (Ví chính)</strong>.
        </div>
    </c:if>
    <c:if test="${param.msg == 'insufficient'}">
        <div class="alert alert-danger py-2 px-3 small rounded-3 mb-3">Số dư ví chính khả dụng không đủ để rút (không thể rút phần tiền đang tạm giữ).</div>
    </c:if>

    <!-- BANNER THÔNG BÁO RÕ VỊ TRÍ SỐ DƯ TẠM GIỮ KHI CÓ TIỀN ĐANG KHÓA -->
    <c:if test="${pendingBalance > 0}">
        <div class="p-3 p-md-4 rounded-4 mb-4 d-flex flex-wrap justify-content-between align-items-center gap-3"
             style="background: #FFFBEB; border: 1.5px solid #FDE68A;">
            <div class="d-flex align-items-start gap-3">
                <div class="rounded-circle d-grid place-items-center flex-shrink-0"
                     style="width: 44px; height: 44px; background: #FEF3C7; color: #D97706;">
                    <i class="ri-lock-2-fill fs-5"></i>
                </div>
                <div class="small" style="color: #78350F; line-height: 1.6;">
                    <div class="fw-bold fs-6 mb-1" style="color: #92400E;">
                        Bạn đang có <fmt:formatNumber value="${pendingBalance}" type="number" groupingUsed="true" />đ nằm tại Ngăn Tạm giữ an toàn XanhDi
                    </div>
                    <div>
                        Số tiền này <strong>chưa được cộng vào Ví chính</strong> và <strong>chưa thể rút</strong> để đảm bảo đối soát an toàn 24 giờ sau chuyến đi.
                        Số dư Ví chính hiện tại vẫn giữ nguyên mức khả dụng là
                        <strong><fmt:formatNumber value="${availableBalance}" type="number" groupingUsed="true" />đ</strong>.
                    </div>
                </div>
            </div>
            <a href="#escrowSection" class="btn btn-sm bg-white border fw-semibold" style="color: #92400E; border-color: #F59E0B !important;">
                Xem chi tiết ngăn tạm giữ <i class="ri-arrow-down-line ms-1"></i>
            </a>
        </div>
    </c:if>

    <!-- 2 NGĂN TIỀN TÁCH BIỆT RÕ RÀNG -->
    <div class="row g-3 mb-4">
        <!-- NGĂN 1: VÍ CHÍNH (SỐ DƯ CŨ / KHẢ DỤNG) -->
        <div class="col-md-6">
            <div class="p-4 rounded-4 text-white h-100 d-flex flex-column justify-content-between"
                 style="background: linear-gradient(135deg, var(--eco-dark) 0%, #0A5C44 100%);">
                <div>
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small opacity-75">Ví chính • Số dư khả dụng (Được phép rút)</span>
                        <span class="badge bg-success bg-opacity-50 text-white rounded-pill">Dùng ngay</span>
                    </div>
                    <div class="fs-2 fw-bold mb-2">
                        <fmt:formatNumber value="${availableBalance}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small opacity-75">
                        Chỉ bao gồm tiền đã khả dụng / đã hết hạn giữ 24h. Không cộng gộp tiền đang tạm giữ.
                    </div>
                </div>
                <div class="pt-3 mt-3 border-top border-white border-opacity-10 small opacity-75">
                    Chủ ví: <strong><c:out value="${user.fullName}" /></strong> • SĐT: <c:out value="${user.phone}" />
                    <c:if test="${availableBalance < 0}">
                        <span class="badge bg-danger ms-2">Công nợ phí sàn cần nạp bù</span>
                    </c:if>
                </div>
            </div>
        </div>

        <!-- NGĂN 2: NGĂN TẠM GIỮ AN TOÀN (CHƯA VỀ VÍ CHÍNH) -->
        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm d-flex flex-column justify-content-between"
                 style="border-color: ${pendingBalance > 0 ? '#F59E0B' : 'var(--border-soft)'} !important;">
                <div>
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small fw-semibold text-warning-emphasis">
                            <i class="ri-shield-keyhole-line me-1"></i>Ngăn Tạm giữ an toàn (Escrow)
                        </span>
                        <span class="badge rounded-pill text-bg-warning">Chưa về ví chính</span>
                    </div>
                    <div class="fs-2 fw-bold text-warning-emphasis mb-2">
                        <fmt:formatNumber value="${pendingBalance}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary" style="line-height: 1.55;">
                        <strong>Vị trí tiền:</strong> Lưu giữ bảo vệ tại <strong>Quỹ đối soát XanhDi</strong>. Sau khi hoàn tất chuyến và qua đủ <strong>24 giờ không phát sinh khiếu nại</strong>, tiền sẽ tự động chuyển sang Ví chính bên trái.
                    </div>
                </div>
                <div class="pt-3 mt-3 border-top small d-flex justify-content-between align-items-center"
                     style="border-color: var(--border-soft) !important;">
                    <span class="text-secondary">Số khoản đang khóa: <strong>${activeHolds != null ? activeHolds.size() : 0}</strong></span>
                    <a href="#escrowSection" class="text-success fw-semibold text-decoration-none">Xem chi tiết vị trí &darr;</a>
                </div>
            </div>
        </div>
    </div>

    <!-- KHU VỰC CHI TIẾT NGĂN TẠM GIỮ AN TOÀN (LUÔN HIỂN THỊ RÕ TRONG VÍ) -->
    <section id="escrowSection" class="bg-white border rounded-4 p-4 shadow-sm mb-4"
             style="border-color: ${not empty activeHolds ? '#FDE68A' : 'var(--border-soft)'} !important;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pb-3 mb-3 border-bottom"
             style="border-color: var(--border-soft) !important;">
            <div>
                <h6 class="fw-bold mb-1" style="color: var(--eco-dark);">
                    <i class="ri-safe-2-line text-warning me-1"></i>Chi tiết các khoản đang nằm tại Ngăn Tạm giữ an toàn (Giữ 24h)
                </h6>
                <div class="small text-secondary">
                    Hiển thị chính xác từng đơn hàng có tiền đang bị sàn tạm giữ và mốc giờ tự động về Ví chính.
                </div>
            </div>
            <c:if test="${not empty activeHolds}">
                <form action="${ctx}/wallet" method="post" class="m-0"
                      data-confirm-title="Mô phỏng qua 24 giờ (Demo)"
                      data-confirm-msg="Tua nhanh thời gian qua 24h để chuyển các khoản đang khóa về Ví chính khả dụng?">
                    <input type="hidden" name="action" value="demoRelease24h">
                    <button type="submit" class="btn btn-eco-outline btn-sm">
                        <i class="ri-fast-forward-line me-1"></i>Test qua 24h (Demo)
                    </button>
                </form>
            </c:if>
        </div>

        <c:choose>
            <c:when test="${empty activeHolds}">
                <div class="text-center py-3 small text-secondary">
                    <i class="ri-shield-check-line fs-4 text-success d-block mb-1"></i>
                    Hiện không có khoản tiền nào đang nằm trong Ngăn Tạm giữ. Toàn bộ doanh thu đủ điều kiện đã nằm ở Ví chính.
                </div>
            </c:when>
            <c:otherwise>
                <div class="d-grid gap-3">
                    <c:forEach var="h" items="${activeHolds}">
                        <div class="p-3 rounded-3 border" style="background: #FFFDF5; border-color: #FDE68A !important;">
                            <div class="row g-2 align-items-center small">
                                <div class="col-md-5">
                                    <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                        <span class="fw-bold text-success">#<c:out value="${h.orderCode}" /></span>
                                        <span class="badge rounded-pill text-bg-warning"><c:out value="${h.statusLabel}" /></span>
                                    </div>
                                    <div class="text-dark fw-semibold"><c:out value="${h.description}" /></div>
                                </div>
                                <div class="col-md-4">
                                    <div class="text-secondary" style="font-size: 0.76rem;">
                                        <i class="ri-map-pin-line text-warning me-1"></i><strong>Vị trí:</strong> <c:out value="${h.holdLocation}" />
                                    </div>
                                    <div class="text-secondary mt-1" style="font-size: 0.76rem;">
                                        <i class="ri-time-line text-warning me-1"></i><strong>Dự kiến về ví chính:</strong> <c:out value="${h.unlockAtFormatted}" />
                                        <span class="d-block text-warning-emphasis fw-semibold"><c:out value="${h.remainingTimeText}" /></span>
                                    </div>
                                </div>
                                <div class="col-md-3 text-md-end">
                                    <div class="text-secondary" style="font-size: 0.72rem;">Số tiền tạm giữ</div>
                                    <strong class="fs-5 text-warning-emphasis">
                                        <fmt:formatNumber value="${h.amount}" type="number" groupingUsed="true" />đ
                                    </strong>
                                    <div class="text-secondary" style="font-size: 0.72rem;">Chưa cộng Ví chính</div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <!-- NẠP TIỀN & RÚT TIỀN (CHỈ THAO TÁC TRÊN VÍ CHÍNH) -->
    <div class="row g-4 mb-4">
        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-add-circle-line text-success me-1"></i>Nạp tiền vào Ví chính (Demo)</h6>
                <form action="${ctx}/wallet" method="post" class="d-grid gap-3"
                      data-confirm-title="Xác nhận nạp tiền"
                      data-confirm-msg="Bạn chắc chắn muốn nạp số tiền này vào Ví chính XanhDi?">
                    <input type="hidden" name="action" value="topup">
                    <div class="eco-input-group">
                        <label>Số tiền cần nạp (tối thiểu 50.000đ)</label>
                        <input type="number" name="amount" class="form-control" value="1000000" min="50000" step="50000" required>
                    </div>
                    <button type="submit" class="btn btn-eco">Nạp tiền ngay qua VietQR</button>
                </form>
            </div>
        </div>

        <div class="col-md-6">
            <div class="bg-white border rounded-4 p-4 h-100 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold mb-1" style="color: var(--eco-dark);"><i class="ri-bank-card-line text-success me-1"></i>Rút tiền từ Ví chính về Ngân hàng</h6>
                <div class="small text-secondary mb-3">
                    Hạn mức rút tối đa hiện tại: <strong class="text-success"><fmt:formatNumber value="${availableBalance > 0 ? availableBalance : 0}" type="number" groupingUsed="true" />đ</strong>
                </div>
                <form action="${ctx}/wallet" method="post" class="d-grid gap-3"
                      data-confirm-title="Xác nhận rút tiền"
                      data-confirm-msg="Bạn chắc chắn muốn rút số tiền này từ Ví chính về tài khoản ngân hàng đã nhập?">
                    <input type="hidden" name="action" value="withdraw">
                    <div class="eco-input-group">
                        <label>Số tiền muốn rút (tối thiểu 50.000đ)</label>
                        <input type="number" name="amount" class="form-control" value="200000" min="50000" step="50000" required>
                    </div>
                    <div class="eco-input-group">
                        <label>Thông tin tài khoản nhận</label>
                        <input type="text" name="bankInfo" class="form-control" placeholder="VD: Vietcombank - 0123456789" required>
                    </div>
                    <button type="submit" class="btn btn-eco-outline" ${availableBalance < 50000 ? 'disabled' : ''}>Gửi lệnh rút tiền</button>
                </form>
            </div>
        </div>
    </div>

    <!-- SỔ CÁI BIẾN ĐỘNG SỐ DƯ -->
    <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
        <h6 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-history-line text-success me-1"></i>Lịch sử giao dịch &amp; đối soát</h6>
        <div class="table-responsive">
            <table class="table table-hover align-middle small mb-0">
                <thead class="table-light">
                    <tr>
                        <th>Mã GD</th>
                        <th>Thời gian</th>
                        <th>Loại giao dịch</th>
                        <th>Nội dung</th>
                        <th class="text-end">Số tiền</th>
                        <th class="text-end">Số dư Ví chính sau GD</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="tx" items="${transactions}">
                        <tr>
                            <td class="fw-semibold text-secondary"><c:out value="${tx.txCode}" /></td>
                            <td><c:out value="${tx.createdAt}" /></td>
                            <td>
                                <c:choose>
                                    <c:when test="${tx.type == 'ESCROW_IN'}">
                                        <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">Vào ngăn tạm giữ</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-light text-dark border"><c:out value="${tx.typeLabel}" /></span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td><c:out value="${tx.description}" /></td>
                            <td class="text-end fw-bold">
                                <c:choose>
                                    <c:when test="${tx.type == 'ESCROW_IN'}">
                                        <span class="text-warning-emphasis">Tạm giữ <fmt:formatNumber value="${tx.amount}" type="number" groupingUsed="true" />đ</span>
                                        <div class="text-secondary fw-normal" style="font-size: 0.7rem;">Chưa cộng ví chính</div>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="${tx.amount >= 0 ? 'text-success' : 'text-danger'}">
                                            ${tx.amount >= 0 ? '+' : ''}<fmt:formatNumber value="${tx.amount}" type="number" groupingUsed="true" />đ
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-end fw-semibold">
                                <fmt:formatNumber value="${tx.balanceAfter}" type="number" groupingUsed="true" />đ
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />