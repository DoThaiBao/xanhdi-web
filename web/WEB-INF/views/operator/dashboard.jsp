<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Quản trị Vận hành - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-dashboard-3-line text-success"></i> Admin Vận hành • Mã NV: <c:out value="${sessionScope.currentUser.staffCode}" /></span>
            <h1 class="h3 fw-bold mb-0" style="color: var(--eco-dark);">Trung tâm Vận hành, Voucher &amp; Doanh thu Sàn</h1>
        </div>
        <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
            <a href="${ctx}/admin/dashboard" class="btn btn-eco-outline btn-sm">
                <i class="ri-vip-crown-2-line me-1"></i>Về trang Super Admin
            </a>
        </c:if>
    </div>

    <c:if test="${param.msg == 'settled' or param.msg == 'demo_settled'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4">
            <i class="ri-shield-check-fill me-1"></i>Đã quét giải ngân sau 24h và cộng phí sàn vào Quỹ Doanh thu cho <strong>${not empty param.count ? param.count : 0}</strong> đơn hàng!
        </div>
    </c:if>
    <c:if test="${param.msg == 'verified'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-checkbox-circle-fill me-1"></i>Đã cập nhật kết quả thẩm định hồ sơ &amp; GPLX!</div>
    </c:if>
    <c:if test="${param.msg == 'voucher_saved'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-coupon-3-fill me-1"></i>Đã phát hành / cập nhật mã Voucher lên hệ thống!</div>
    </c:if>
    <c:if test="${param.msg == 'voucher_disabled'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-4"><i class="ri-close-circle-fill me-1"></i>Đã ngừng kích hoạt mã Voucher!</div>
    </c:if>
    <c:if test="${param.msg == 'notified'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-4"><i class="ri-notification-3-fill me-1"></i>Đã gửi thông báo đến nhóm người dùng đã chọn!</div>
    </c:if>

    <!-- KPI VẬN HÀNH -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Hồ sơ / GPLX chờ duyệt</div>
                <div class="fs-4 fw-bold text-warning-emphasis mt-1">${pendingProfiles.size()}</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Voucher đang hoạt động</div>
                <div class="fs-4 fw-bold text-success mt-1">${vouchers.size()} mã</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Đơn thuê / Chuyến tài xế</div>
                <div class="fs-4 fw-bold text-dark mt-1">${ordersCount} / ${ridesCount}</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm h-100">
                <div class="small text-secondary">Quỹ Tạm giữ an toàn (24h)</div>
                <div class="fs-4 fw-bold text-primary mt-1"><fmt:formatNumber value="${totalSystemEscrow}" type="number" groupingUsed="true" />đ</div>
            </div>
        </div>
    </div>

    <!-- KHỐI THỐNG KÊ DOANH THU PHÍ SÀN SAU 24H -->
    <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h5 class="fw-bold mb-1" style="color: var(--eco-dark);">
                    <i class="ri-funds-box-line text-success me-1"></i>Thống kê Doanh thu Phí sàn (Đã quyết toán sau 24h)
                </h5>
                <div class="small text-secondary">
                    Theo dõi tiền tạm thu đã về ví Đối tác và 10% phí sàn đã cộng vào quỹ doanh thu.
                </div>
            </div>
            <div class="d-flex gap-2">
                <form action="${ctx}/operator/dashboard" method="post" class="m-0">
                    <input type="hidden" name="action" value="settle24hNow">
                    <button type="submit" class="btn btn-eco-outline btn-sm">
                        <i class="ri-refresh-line me-1"></i>Quét giải ngân 24h
                    </button>
                </form>
                <form action="${ctx}/operator/dashboard" method="post" class="m-0"
                      data-confirm-title="Mô phỏng qua 24 giờ?"
                      data-confirm-msg="Giải ngân ngay các khoản đang khóa 24h về Ví Đối tác và cộng phí sàn vào Quỹ Doanh thu (phục vụ kiểm thử)."
                      data-confirm-btn="Giải ngân ngay">
                    <input type="hidden" name="action" value="demoFastForward24h">
                    <button type="submit" class="btn btn-warning btn-sm fw-semibold">
                        <i class="ri-fast-forward-line me-1"></i>Test qua 24h
                    </button>
                </form>
            </div>
        </div>

        <div class="row g-3 mb-4">
            <div class="col-md-3">
                <div class="p-3 rounded-3 border bg-success-subtle bg-opacity-10 h-100">
                    <div class="small text-secondary">Phí sàn thực nhận (Đã về quỹ)</div>
                    <div class="fs-5 fw-bold text-success mt-1">
                        <fmt:formatNumber value="${revSummary.totalSettledFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        Tự lái: <fmt:formatNumber value="${revSummary.rentalSettledFee}" type="number" groupingUsed="true" />đ
                        • Tài xế: <fmt:formatNumber value="${revSummary.rideSettledFee}" type="number" groupingUsed="true" />đ
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border h-100">
                    <div class="small text-secondary">Thực thu ròng (Phí sàn - Voucher)</div>
                    <div class="fs-5 fw-bold text-dark mt-1">
                        <fmt:formatNumber value="${revSummary.totalSettledNet}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        Đã quyết toán: <strong>${revSummary.totalSettledOrders}</strong> đơn/chuyến
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border h-100">
                    <div class="small text-secondary">Phí sàn Hôm nay / Tháng này</div>
                    <div class="fs-6 fw-bold text-primary mt-1">
                        Hôm nay: <fmt:formatNumber value="${revSummary.todayFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="small text-secondary">
                        Tháng này: <strong><fmt:formatNumber value="${revSummary.monthFee}" type="number" groupingUsed="true" />đ</strong>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="p-3 rounded-3 border bg-warning-subtle bg-opacity-25 h-100">
                    <div class="small text-secondary">Phí sàn chờ quyết toán (Đang giữ 24h)</div>
                    <div class="fs-5 fw-bold text-warning-emphasis mt-1">
                        <fmt:formatNumber value="${revSummary.pendingHoldFee}" type="number" groupingUsed="true" />đ
                    </div>
                    <div class="text-secondary" style="font-size: 0.74rem;">
                        ${revSummary.pendingHoldCount} khoản đang trong ngăn tạm thu
                    </div>
                </div>
            </div>
        </div>

        <div class="table-responsive" style="max-height: 280px; overflow-y: auto;">
            <table class="table table-sm table-hover align-middle small mb-0">
                <thead class="table-light sticky-top">
                    <tr>
                        <th>Mã đơn</th>
                        <th>Dịch vụ</th>
                        <th>Hình thức</th>
                        <th class="text-end">GMV đơn</th>
                        <th class="text-end">Phí sàn (10%)</th>
                        <th class="text-end">Trợ giá Voucher</th>
                        <th class="text-end">Thực thu sàn</th>
                        <th class="text-end">Thời điểm cộng quỹ</th>
                    </tr>
                </thead>
                <tbody>
                    <c:if test="${empty revenueLedger}">
                        <tr>
                            <td colspan="8" class="text-center text-secondary py-3">
                                Chưa có giao dịch nào hoàn tất mốc 24h để cộng phí sàn.
                            </td>
                        </tr>
                    </c:if>
                    <c:forEach var="rec" items="${revenueLedger}">
                        <tr>
                            <td><strong>#${rec.orderCode}</strong></td>
                            <td><span class="badge bg-light text-dark border">${rec.serviceLabel}</span></td>
                            <td class="text-secondary">${rec.settlementLabel}</td>
                            <td class="text-end"><fmt:formatNumber value="${rec.grossAmount}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end fw-semibold text-success">+<fmt:formatNumber value="${rec.platformFee}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end text-danger">-<fmt:formatNumber value="${rec.voucherSubsidy}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end fw-bold"><fmt:formatNumber value="${rec.netRevenue}" type="number" groupingUsed="true" />đ</td>
                            <td class="text-end text-secondary">${rec.settledAtText}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div class="row g-4">
        <!-- CỘT TRÁI: QUẢN LÝ VOUCHER & GỬI THÔNG BÁO -->
        <div class="col-lg-5">
            <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-coupon-3-line text-success me-1"></i>Quản lý &amp; Phát hành Voucher</h5>
                <div class="d-grid gap-2 mb-3" style="max-height: 240px; overflow-y: auto;">
                    <c:forEach var="v" items="${vouchers}">
                        <div class="p-2 border rounded-3 d-flex justify-content-between align-items-center small">
                            <div>
                                <strong class="text-success"><c:out value="${v.code}" /></strong>
                                <span class="badge bg-light text-dark border ms-1">${v.paymentChannel}</span>
                                <div class="text-secondary" style="font-size: 0.75rem;"><c:out value="${v.title}" /></div>
                            </div>
                            <form action="${ctx}/operator/dashboard" method="post" class="m-0">
                                <input type="hidden" name="action" value="disableVoucher">
                                <input type="hidden" name="code" value="${v.code}">
                                <button type="submit" class="btn btn-outline-danger btn-sm py-0 px-2" style="font-size: 0.72rem;">Tắt</button>
                            </form>
                        </div>
                    </c:forEach>
                </div>

                <form action="${ctx}/operator/dashboard" method="post" class="d-grid gap-2 pt-3 border-top">
                    <input type="hidden" name="action" value="addVoucher">
                    <div class="small fw-semibold text-secondary">Thêm hoặc cập nhật mã Voucher mới</div>
                    <div class="row g-2">
                        <div class="col-5"><input type="text" name="code" class="form-control form-control-sm text-uppercase" placeholder="Mã VD: XANH50" required></div>
                        <div class="col-7"><input type="text" name="title" class="form-control form-control-sm" placeholder="Mô tả ngắn ưu đãi" required></div>
                    </div>
                    <div class="row g-2">
                        <div class="col-4">
                            <select name="paymentChannel" class="form-select form-select-sm">
                                <option value="WALLET">WALLET</option>
                                <option value="BANK">BANK</option>
                            </select>
                        </div>
                        <div class="col-4">
                            <select name="discountType" class="form-select form-select-sm">
                                <option value="FIXED">FIXED (đ)</option>
                                <option value="PERCENT">PERCENT (%)</option>
                            </select>
                        </div>
                        <div class="col-4"><input type="number" name="discountValue" class="form-control form-control-sm" placeholder="Giá trị" required></div>
                    </div>
                    <div class="row g-2">
                        <div class="col-6"><input type="number" name="maxDiscount" class="form-control form-control-sm" placeholder="Giảm tối đa (đ)"></div>
                        <div class="col-6"><input type="number" name="minOrderAmount" class="form-control form-control-sm" placeholder="Đơn tối thiểu (đ)"></div>
                    </div>
                    <button type="submit" class="btn btn-eco btn-sm mt-1">Phát hành / Cập nhật Voucher</button>
                </form>
            </div>

            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-megaphone-line text-success me-1"></i>Gửi thông báo (Broadcast)</h5>
                <form action="${ctx}/operator/dashboard" method="post" class="d-grid gap-2">
                    <input type="hidden" name="action" value="sendBroadcast">
                    <select name="targetGroup" class="form-select form-select-sm">
                        <option value="ALL">Tất cả người dùng</option>
                        <option value="CUSTOMERS">Chỉ Khách hàng</option>
                        <option value="DRIVERS">Chỉ Đối tác Tài xế</option>
                        <option value="OWNERS">Chỉ Đối tác Chủ xe</option>
                    </select>
                    <input type="text" name="title" class="form-control form-control-sm" placeholder="Tiêu đề thông báo" required>
                    <textarea name="message" rows="3" class="form-control form-control-sm" placeholder="Nội dung thông báo..." required></textarea>
                    <button type="submit" class="btn btn-eco-outline btn-sm">Gửi thông báo ngay</button>
                </form>
            </div>
        </div>

        <!-- CỘT PHẢI: DUYỆT HỒ SƠ / GPLX & GIÁM SÁT TÀI XẾ -->
        <div class="col-lg-7">
            <div class="bg-white border rounded-4 p-4 shadow-sm mb-4">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-id-card-line text-success me-1"></i>Hồ sơ &amp; GPLX chờ thẩm định (${pendingProfiles.size()})</h5>
                <c:choose>
                    <c:when test="${empty pendingProfiles}">
                        <div class="text-center py-4 small text-secondary">Hiện không có hồ sơ hoặc GPLX nào đang chờ duyệt.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-grid gap-2">
                            <c:forEach var="u" items="${pendingProfiles}">
                                <div class="p-3 border rounded-3 d-flex flex-wrap justify-content-between align-items-center gap-2 small">
                                    <div>
                                        <div class="fw-bold text-dark"><c:out value="${u.fullName}" /> <span class="badge bg-light text-dark border">${u.role}</span></div>
                                        <div class="text-secondary">SĐT: ${u.phone} • CCCD: ${not empty u.idNumber ? u.idNumber : 'Chưa có'}</div>
                                        <div class="text-secondary">GPLX: <strong>${not empty u.licenseNumber ? u.licenseNumber : 'Chưa nhập'}</strong> (${u.licenseClass}) • Trạng thái: ${u.licenseStatusLabel}</div>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <form action="${ctx}/operator/dashboard" method="post" class="m-0">
                                            <input type="hidden" name="action" value="verifyUser">
                                            <input type="hidden" name="userId" value="${u.id}">
                                            <input type="hidden" name="decision" value="APPROVE">
                                            <button type="submit" class="btn btn-eco btn-sm">Duyệt</button>
                                        </form>
                                        <form action="${ctx}/operator/dashboard" method="post" class="m-0">
                                            <input type="hidden" name="action" value="verifyUser">
                                            <input type="hidden" name="userId" value="${u.id}">
                                            <input type="hidden" name="decision" value="REJECT">
                                            <button type="submit" class="btn btn-outline-danger btn-sm">Từ chối</button>
                                        </form>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="bg-white border rounded-4 p-4 shadow-sm">
                <h5 class="fw-bold mb-3" style="color: var(--eco-dark);"><i class="ri-steering-2-line text-success me-1"></i>Giám sát chất lượng &amp; chuyên cần Tài xế</h5>
                <div class="table-responsive" style="max-height: 300px; overflow-y: auto;">
                    <table class="table table-sm align-middle small">
                        <thead class="table-light sticky-top">
                            <tr>
                                <th>Tài xế</th>
                                <th>Khu vực</th>
                                <th>Chuyên cần</th>
                                <th>Đánh giá</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="d" items="${drivers}" begin="0" end="14">
                                <tr>
                                    <td>
                                        <div class="fw-semibold"><c:out value="${d.fullName}" /></div>
                                        <div class="text-secondary" style="font-size: 0.72rem;"><c:out value="${d.vehicleName}" /></div>
                                    </td>
                                    <td><c:out value="${d.provinceName}" /></td>
                                    <td>
                                        <span class="badge ${d.diligenceScore >= 90 ? 'bg-success-subtle text-success' : (d.diligenceScore >= 60 ? 'bg-warning-subtle text-warning-emphasis' : 'bg-danger-subtle text-danger')}">
                                            ${d.diligenceScore}%
                                        </span>
                                    </td>
                                    <td><strong>${d.avgRating}★</strong> (${d.completedTrips} chuyến)</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />