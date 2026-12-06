<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Chuyến xe đã đặt - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <span class="eco-pill mb-2"><i class="ri-route-line text-success"></i> Hành trình có tài xế</span>
            <h2 class="fw-bold fs-3 mb-0" style="color: var(--eco-dark);">Chuyến xe đã đặt</h2>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm">
                <i class="ri-wallet-3-line me-1"></i>Ví: <strong><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</strong>
            </a>
            <a href="${ctx}/ride/book" class="btn btn-eco btn-sm"><i class="ri-add-line me-1"></i>Đặt chuyến mới</a>
        </div>
    </div>

    <c:if test="${param.created == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã gửi yêu cầu tới tài xế bạn chọn! Họ tên đầy đủ, SĐT và biển số chính xác sẽ hiển thị ngay khi tài xế xác nhận.
        </div>
    </c:if>
    <c:if test="${param.rated == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-star-fill text-warning me-1"></i>Cảm ơn bạn đã đánh giá! Điểm chất lượng tài xế đã được cập nhật.
        </div>
    </c:if>
    <c:if test="${param.cancelled == '1'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">
            <i class="ri-checkbox-circle-fill me-1"></i>Đã hủy chuyến thành công. Quy trình hoàn tiền (nếu có) đang tự động chạy bên dưới.
        </div>
    </c:if>

    <c:if test="${empty rides}">
        <div class="service-tile text-center py-5">
            <p class="text-secondary mb-3">Bạn chưa đặt chuyến xe có tài xế nào.</p>
            <a href="${ctx}/ride/book" class="btn btn-eco">Chọn xe &amp; tài xế ngay</a>
        </div>
    </c:if>

    <div class="d-grid gap-3">
        <c:forEach var="r" items="${rides}">
            <div class="bg-white border rounded-4 p-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 pb-3 mb-3 border-bottom" style="border-color: var(--border-soft) !important;">
                    <div>
                        <span class="fw-bold text-success me-2">#<c:out value="${r.rideCode}" /></span>
                        <strong><c:out value="${r.tripTypeLabel}" /></strong> •
                        <span class="badge bg-light text-secondary border"><c:out value="${r.vehicleClassLabel}" /></span>
                        <div class="small text-dark fw-semibold mt-1">
                            <i class="ri-map-pin-line text-success me-1"></i><c:out value="${r.pickupAddress}" />
                            <i class="ri-arrow-right-line mx-1 text-secondary"></i>
                            <c:out value="${r.dropoffAddress}" />
                            <span class="text-secondary fw-normal">(${r.distanceKm} km • <c:out value="${r.provinceName}" />)</span>
                        </div>
                        <div class="small text-secondary mt-1">
                            <i class="ri-time-line me-1"></i>Đón: <strong><c:out value="${r.pickupTimeFormatted}" /></strong> • Dự kiến xong: <strong><c:out value="${r.estimatedEndFormatted}" /></strong>
                        </div>
                    </div>
                    <span class="badge rounded-pill ${r.status == 'CANCELLED' || r.status == 'REJECTED' ? 'bg-danger-subtle text-danger' : (r.status == 'PENDING_DRIVER' ? 'bg-warning-subtle text-warning-emphasis' : 'bg-success-subtle text-success')} px-3 py-2">
                        <c:out value="${r.statusLabel}" />
                    </span>
                </div>

                <div class="row g-3 align-items-center small">
                    <div class="col-md-7">
                        <div>
                            Tổng cước: <strong class="text-success fs-6"><fmt:formatNumber value="${r.totalFare}" type="number" groupingUsed="true" />đ</strong> •
                            Thanh toán: <strong><c:out value="${r.paymentMethodLabel}" /></strong>
                        </div>

                        <!-- BẢO MẬT THÔNG TIN TÀI XẾ: CHỈ MỞ SAU KHI TÀI XẾ XÁC NHẬN -->
                        <div class="mt-2 p-2 px-3 rounded-3" style="background: var(--eco-bg); border: 1px solid var(--border-soft);">
                            <c:choose>
                                <c:when test="${r.contactRevealed}">
                                    <i class="ri-steering-2-fill text-success me-1"></i>
                                    Tài xế: <strong><c:out value="${r.driverName}" /></strong> •
                                    SĐT: <strong class="text-success"><c:out value="${r.driverPhone}" /></strong> •
                                    Xe: <strong><c:out value="${r.driverVehicleName}" /> (<c:out value="${r.driverLicensePlate}" />)</strong>
                                </c:when>
                                <c:otherwise>
                                    <i class="ri-lock-2-line text-secondary me-1"></i>
                                    Đã chọn: <strong><c:out value="${r.driverShortName}" /></strong> •
                                    Xe: <strong><c:out value="${r.driverVehicleName}" /> (<c:out value="${r.driverMaskedPlate}" />)</strong>
                                    <span class="d-block text-secondary" style="font-size: 0.74rem;">
                                        Họ tên đầy đủ và SĐT tài xế sẽ hiển thị ngay khi tài xế bấm xác nhận chuyến.
                                    </span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="col-md-5 text-md-end">
                        <c:choose>
                            <c:when test="${r.status == 'PENDING_DRIVER'}">
                                <div class="d-flex flex-column align-items-md-end gap-2">
                                    <span class="text-secondary">Tài xế chưa xác nhận — bạn có thể hủy miễn phí</span>
                                    <button type="button" class="btn btn-outline-danger btn-sm"
                                            data-bs-toggle="modal" data-bs-target="#cancelRideModal"
                                            onclick="openCancelRideModal('${r.rideCode}', ${r.paidOnline ? r.totalFare : 0})">
                                        <i class="ri-close-circle-line me-1"></i>Hủy chuyến &amp; Hoàn tiền
                                    </button>
                                </div>
                            </c:when>

                            <c:when test="${r.status == 'COMPLETED'}">
                                <c:choose>
                                    <c:when test="${not r.rated}">
                                        <button type="button" class="btn btn-eco btn-sm"
                                                data-bs-toggle="modal" data-bs-target="#rateDriverModal"
                                                onclick="openRateModal('${r.rideCode}', '<c:out value="${r.driverName}" />')">
                                            <i class="ri-star-line me-1"></i>Chấm sao tài xế
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="d-inline-block p-2 px-3 rounded-3 text-start" style="background: #F0FDF4; border: 1px solid #BBF7D0;">
                                            <strong class="text-success"><i class="ri-star-fill text-warning me-1"></i>Đã đánh giá ${r.ratingStars}/5 sao</strong>
                                            <c:if test="${not empty r.ratingComment}">
                                                <div class="text-secondary" style="font-size: 0.75rem;">"<c:out value="${r.ratingComment}" />"</div>
                                            </c:if>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>

                            <c:when test="${(r.status == 'CANCELLED' || r.status == 'REJECTED') && r.cancelledBy == 'DRIVER'}">
                                <div class="p-3 rounded-3 text-start" style="background: #FEF2F2; border: 1px solid #FECACA;">
                                    <div class="fw-bold text-danger mb-1"><i class="ri-close-circle-fill me-1"></i><c:out value="${r.statusLabel}" /></div>
                                    <div class="text-secondary" style="font-size: 0.78rem;"><strong>Lý do:</strong> <c:out value="${r.cancelReason}" /></div>
                                    <c:if test="${r.refundStatus == 'REFUNDED'}">
                                        <div class="text-success fw-semibold mt-1" style="font-size: 0.78rem;">
                                            Đã hoàn 100% (<fmt:formatNumber value="${r.refundAmount}" type="number" groupingUsed="true" />đ) về Ví XanhDi.
                                        </div>
                                    </c:if>
                                </div>
                            </c:when>

                            <c:when test="${r.status == 'CANCELLED' && r.refundStatus != 'NONE'}">
                                <div class="p-3 rounded-3 text-start"
                                     style="background: ${r.refundStatus == 'REFUNDED' ? '#F0FDF4' : '#FFFBEB'}; border: 1px solid ${r.refundStatus == 'REFUNDED' ? '#BBF7D0' : '#FDE68A'};">
                                    <div class="fw-bold ${r.refundStatus == 'REFUNDED' ? 'text-success' : 'text-warning-emphasis'}">
                                        <c:out value="${r.refundStatusLabel}" /> (<fmt:formatNumber value="${r.refundAmount}" type="number" groupingUsed="true" />đ)
                                    </div>
                                    <div class="text-secondary" style="font-size: 0.76rem;">
                                        Về: <strong><c:out value="${r.refundDestinationLabel}" /></strong>
                                        <c:if test="${r.refundStatus == 'PROCESSING'}">
                                            <span class="d-block ride-refund-cd fw-semibold text-warning-emphasis" data-seconds="${r.refundRemainingSeconds}">
                                                Đang chuyển hoàn (còn ${r.refundRemainingSeconds}s)...
                                            </span>
                                        </c:if>
                                    </div>
                                </div>
                            </c:when>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</main>

<!-- MODAL CHẤM SAO TÀI XẾ -->
<div class="modal fade" id="rateDriverModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/customer/rides" method="post">
                <input type="hidden" name="action" value="rateDriver">
                <input type="hidden" name="rideCode" id="rdRideCode">
                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold" style="color: var(--eco-dark);">
                        <i class="ri-star-fill text-warning me-1"></i>Đánh giá tài xế <span id="rdDriverName"></span>
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body small d-grid gap-3">
                    <div>
                        <label class="form-label fw-semibold">Chọn số sao chất lượng *</label>
                        <select name="stars" class="form-select form-select-sm" required>
                            <option value="5" selected>5 ★ — Xuất sắc, đúng giờ, xe sạch</option>
                            <option value="4">4 ★ — Tốt, hài lòng</option>
                            <option value="3">3 ★ — Bình thường</option>
                            <option value="2">2 ★ — Chưa hài lòng (trừ 2% chuyên cần)</option>
                            <option value="1">1 ★ — Kém (trừ 2% chuyên cần)</option>
                        </select>
                    </div>
                    <div>
                        <label class="form-label fw-semibold">Nhận xét về chuyến đi</label>
                        <textarea name="comment" rows="3" class="form-control form-control-sm"
                                  placeholder="VD: Tài xế lái êm, đón đúng giờ, hỗ trợ hành lý nhiệt tình..."></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Để sau</button>
                    <button type="submit" class="btn btn-eco btn-sm">Gửi đánh giá</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL HỦY CHUYẾN CỦA KHÁCH -->
<div class="modal fade" id="cancelRideModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/customer/rides" method="post">
                <input type="hidden" name="action" value="cancelBeforeAccept">
                <input type="hidden" name="rideCode" id="crRideCode">
                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger"><i class="ri-close-circle-line me-1"></i>Hủy chuyến <span id="crRideLabel"></span></h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body small d-grid gap-3">
                    <div id="crRefundBox">
                        <div class="p-2 px-3 rounded-3 mb-2" style="background: var(--eco-bg);">
                            Số tiền hoàn 100%: <strong class="text-success" id="crPaidAmt">0đ</strong>
                        </div>
                        <label class="form-label fw-semibold">Nơi nhận tiền hoàn *</label>
                        <select name="refundDestination" class="form-select form-select-sm">
                            <option value="WALLET">Ví điện tử XanhDi (Nhanh ~15 giây — đặt ngay chuyến khác)</option>
                            <option value="BANK">Tài khoản Ngân hàng (Đối soát ~60 giây)</option>
                        </select>
                    </div>
                    <div>
                        <label class="form-label fw-semibold">Lý do hủy chuyến</label>
                        <input type="text" name="cancelReason" class="form-control form-control-sm"
                               placeholder="VD: Thay đổi giờ đi / Đổi điểm đón" required>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Giữ chuyến</button>
                    <button type="submit" class="btn btn-danger btn-sm">Xác nhận hủy</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openRateModal(code, driverName) {
        document.getElementById('rdRideCode').value = code;
        document.getElementById('rdDriverName').textContent = driverName;
    }

    function openCancelRideModal(code, paidAmt) {
        document.getElementById('crRideCode').value = code;
        document.getElementById('crRideLabel').textContent = '#' + code;
        document.getElementById('crPaidAmt').textContent = Number(paidAmt || 0).toLocaleString('vi-VN') + 'đ';
        document.getElementById('crRefundBox').classList.toggle('d-none', Number(paidAmt || 0) <= 0);
    }

    (function initRideRefundCd() {
        const els = document.querySelectorAll('.ride-refund-cd');
        if (!els.length) return;
        const timer = setInterval(() => {
            let reload = false;
            els.forEach(el => {
                let s = parseInt(el.dataset.seconds || '0', 10);
                if (s > 0) { s--; el.dataset.seconds = s; el.textContent = 'Đang chuyển hoàn (còn ' + s + 's)...'; }
                else { reload = true; }
            });
            if (reload) { clearInterval(timer); setTimeout(() => window.location.reload(), 1000); }
        }, 1000);
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />