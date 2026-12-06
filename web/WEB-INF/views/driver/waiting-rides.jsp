<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="user" value="${sessionScope.currentUser}" />
<c:set var="isPending" value="${user.approvalStatus == 'PENDING_APPROVAL'}" />
<c:set var="pageTitle" value="Kênh Tài xế - XanhDi" scope="request" />

<c:set var="diligence" value="${driverProfile != null ? driverProfile.diligenceScore : 100}" />
<c:set var="avgRating" value="${driverProfile != null ? driverProfile.avgRating : 5.0}" />
<c:set var="pendingCount" value="${pendingRequests != null ? pendingRequests.size() : 0}" />
<c:set var="myTotalCount" value="${myRides != null ? myRides.size() : 0}" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 flex-grow-1">
    <!-- 1. HEADER KÊNH TÀI XẾ -->
    <section class="bg-white border rounded-4 p-3 p-md-4 mb-4 shadow-sm" style="border-color: var(--border-soft) !important;">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                    <span class="eco-pill"><i class="ri-steering-2-line text-success"></i> Kênh Đối tác Tài xế</span>
                    <c:if test="${driverProfile != null && driverProfile.elite}">
                        <span class="badge rounded-pill bg-success-subtle text-success border border-success-subtle px-3 py-2">
                            <i class="ri-medal-fill me-1"></i>Tài xế Ưu tú
                        </span>
                    </c:if>
                    <c:if test="${diligence < 80}">
                        <span class="badge rounded-pill text-bg-danger px-3 py-2">
                            <i class="ri-alert-line me-1"></i>Cảnh báo chuyên cần thấp (${diligence}%)
                        </span>
                    </c:if>
                </div>
                <h1 class="h4 fw-bold mb-1" style="color: var(--eco-dark);">Xin chào, <c:out value="${user.fullName}" /></h1>
                <p class="small text-secondary mb-0">
                    Quản lý các yêu cầu khách đặt đích danh xe của bạn • Giữ Độ chuyên cần &ge; 95% và 5.0★ để luôn lên đầu danh sách
                </p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/wallet" class="btn btn-eco-outline btn-sm px-3">
                    <i class="ri-wallet-3-line me-1"></i>Ví: <strong><fmt:formatNumber value="${walletBalance != null ? walletBalance : 0}" type="number" groupingUsed="true" />đ</strong>
                </a>
                <a href="${ctx}/driver/waiting-rides" class="btn btn-eco btn-sm px-3">
                    <i class="ri-refresh-line me-1"></i>Làm mới
                </a>
            </div>
        </div>
    </section>

    <!-- THÔNG BÁO -->
    <c:if test="${param.msg == 'accepted'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">Đã xác nhận chuyến! SĐT khách hàng đã được mở khóa để bạn liên hệ đón đúng giờ.</div>
    </c:if>
    <c:if test="${param.msg == 'rejected'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3">Đã từ chối yêu cầu (giảm 3% độ chuyên cần) và hoàn 100% tiền về Ví khách.</div>
    </c:if>
    <c:if test="${param.msg == 'started'}">
        <div class="alert alert-info py-2 px-3 small rounded-3 mb-3">Đã bắt đầu hành trình. Chúc bác tài thượng lộ bình an!</div>
    </c:if>
    <c:if test="${param.msg == 'completed'}">
        <div class="alert alert-success py-2 px-3 small rounded-3 mb-3">Đã hoàn tất chuyến (+1% phục hồi chuyên cần)! Tiền online đã vào Ngăn Tạm giữ an toàn 24h.</div>
    </c:if>
    <c:if test="${param.msg == 'cancelled'}">
        <div class="alert alert-warning py-2 px-3 small rounded-3 mb-3">Đã hủy chuyến và gửi thông báo lý do hủy về cho hành khách.</div>
    </c:if>

    <!-- 2. DẢI 4 THẺ KPI (ĐỘ CHUYÊN CẦN + CHẤT LƯỢNG 5 SAO + YÊU CẦU CHỜ + CHUYẾN ĐÃ NHẬN) -->
    <section class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box ${diligence >= 80 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}">
                    <i class="ri-shield-check-line"></i>
                </div>
                <div>
                    <div class="text-secondary" style="font-size: 0.75rem;">Độ chuyên cần</div>
                    <div class="fw-bold fs-5 ${diligence >= 80 ? 'text-success' : 'text-danger'}">${diligence}%</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-warning-subtle text-warning"><i class="ri-star-fill"></i></div>
                <div>
                    <div class="text-secondary" style="font-size: 0.75rem;">Chất lượng dịch vụ</div>
                    <div class="fw-bold fs-5 text-dark">${avgRating} ★</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-warning-subtle text-warning"><i class="ri-notification-badge-line"></i></div>
                <div>
                    <div class="text-secondary" style="font-size: 0.75rem;">Yêu cầu chờ duyệt</div>
                    <div class="fw-bold fs-5 text-dark">${pendingCount}</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="bg-white border rounded-4 p-3 h-100 d-flex align-items-center gap-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="dash-icon-box bg-success-subtle text-success"><i class="ri-route-line"></i></div>
                <div>
                    <div class="text-secondary" style="font-size: 0.75rem;">Lịch đã xác nhận</div>
                    <div class="fw-bold fs-5 text-dark">${myTotalCount}</div>
                </div>
            </div>
        </div>
    </section>

    <!-- 3. BỐ CỤC CHÍNH -->
    <div class="row g-4">
        <div class="col-lg-3">
            <div class="bg-white border rounded-4 p-3 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold pb-2 mb-3 border-bottom" style="color: var(--eco-dark); border-color: var(--border-soft) !important;">
                    <i class="ri-award-line text-success me-1"></i>Quy tắc Chỉ số
                </h6>
                <ul class="list-unstyled small text-secondary d-grid gap-2 mb-0" style="font-size: 0.78rem;">
                    <li>• Từ chối đơn đặt đích danh: <strong class="text-danger">-3%</strong></li>
                    <li>• Tự hủy lỗi tài xế: <strong class="text-danger">-5%</strong></li>
                    <li>• Hủy do lỗi khách (không ra): <strong class="text-success">0%</strong></li>
                    <li>• Bị đánh giá 1–2 ★: <strong class="text-danger">-2%</strong></li>
                    <li>• Hoàn thành tốt 1 chuyến: <strong class="text-success">+1%</strong></li>
                </ul>
            </div>
        </div>

        <div class="col-lg-9 d-flex flex-column gap-4">
            <!-- KHỐI 1: YÊU CẦU KHÁCH ĐẶT ĐÍCH DANH CHỜ DUYỆT (ẨN SĐT KHÁCH) -->
            <div class="bg-white border rounded-4 p-3 p-md-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h6 class="fw-bold mb-0" style="color: var(--eco-dark);">
                        <i class="ri-user-received-2-line text-warning me-1"></i>Yêu cầu đặt đích danh chờ bạn xác nhận (${pendingCount})
                    </h6>
                    <span class="small text-secondary">SĐT khách mở sau khi bạn xác nhận</span>
                </div>

                <c:choose>
                    <c:when test="${empty pendingRequests}">
                        <div class="text-center py-4 small text-secondary">Hiện chưa có yêu cầu mới nào chờ duyệt.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-grid gap-3">
                            <c:forEach var="w" items="${pendingRequests}">
                                <div class="rounded-3 p-3 border" style="border-color: var(--border-soft) !important; border-left: 4px solid #F59E0B !important; background: #FCFDFC;">
                                    <div class="row g-3 align-items-center small">
                                        <div class="col-md-5">
                                            <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                                <span class="fw-bold text-success">#<c:out value="${w.rideCode}" /></span>
                                                <span class="badge bg-light text-dark border"><c:out value="${w.tripTypeLabel}" /></span>
                                            </div>
                                            <div class="fw-bold text-dark">
                                                <c:out value="${w.pickupAddress}" /> &rarr; <c:out value="${w.dropoffAddress}" />
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.78rem;">
                                                Đón: <strong><c:out value="${w.pickupTimeFormatted}" /></strong> • Xong dự kiến: <strong><c:out value="${w.estimatedEndFormatted}" /></strong> (${w.distanceKm} km)
                                            </div>
                                        </div>

                                        <div class="col-6 col-md-3">
                                            <div class="text-secondary" style="font-size: 0.74rem;">Thực nhận (đã trừ 10%)</div>
                                            <div class="fw-bold text-success fs-6">
                                                <fmt:formatNumber value="${w.driverNetAmount}" type="number" groupingUsed="true" />đ
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.74rem;"><c:out value="${w.paymentMethodLabel}" /></div>
                                        </div>

                                        <div class="col-6 col-md-4 text-end">
                                            <fmt:formatNumber var="netFmt" value="${w.driverNetAmount}" type="number" groupingUsed="true" />
                                            <div class="d-flex flex-wrap justify-content-end gap-1">
                                                <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                                    <input type="hidden" name="action" value="accept">
                                                    <input type="hidden" name="rideCode" value="${w.rideCode}">
                                                    <button type="button" class="btn btn-eco btn-sm"
                                                            onclick="xanhdiConfirmButton(this)"
                                                            data-confirm-title="Xác nhận nhận chuyến #${w.rideCode}"
                                                            data-confirm-msg="Bạn chắc chắn nhận lịch đón lúc ${w.pickupTimeFormatted} (${w.pickupAddress} → ${w.dropoffAddress})? Thực nhận: ${netFmt}đ."
                                                            data-confirm-btn="Đồng ý nhận chuyến"
                                                            ${isPending ? 'disabled' : ''}>Xác nhận nhận</button>
                                                </form>

                                                <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                                    <input type="hidden" name="action" value="reject">
                                                    <input type="hidden" name="rideCode" value="${w.rideCode}">
                                                    <button type="button" class="btn btn-outline-danger btn-sm"
                                                            onclick="xanhdiConfirmButton(this)"
                                                            data-confirm-title="Từ chối chuyến #${w.rideCode}?"
                                                            data-confirm-msg="CẢNH BÁO: Từ chối đơn khách đặt đích danh sẽ giảm 3% độ chuyên cần và hoàn 100% tiền về Ví khách. Bạn chắc chắn muốn từ chối?"
                                                            data-confirm-btn="Xác nhận từ chối"
                                                            data-confirm-tone="danger"
                                                            ${isPending ? 'disabled' : ''}>Từ chối</button>
                                                </form>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- KHỐI 2: LỊCH TRÌNH ĐÃ XÁC NHẬN & HOÀN THÀNH (ĐÃ MỞ SĐT KHÁCH) -->
            <div class="bg-white border rounded-4 p-3 p-md-4 shadow-sm" style="border-color: var(--border-soft) !important;">
                <h6 class="fw-bold mb-3" style="color: var(--eco-dark);">
                    <i class="ri-calendar-check-line text-success me-1"></i>Lịch trình của tôi (${myTotalCount})
                </h6>

                <c:choose>
                    <c:when test="${empty myRides}">
                        <div class="text-center py-4 small text-secondary">Chưa có lịch trình nào được xác nhận.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="d-grid gap-3">
                            <c:forEach var="m" items="${myRides}">
                                <div class="rounded-3 p-3 border" style="border-color: var(--border-soft) !important; border-left: 4px solid ${m.status == 'CANCELLED' || m.status == 'REJECTED' ? '#EF4444' : '#00B86B'} !important;">
                                    <div class="row g-3 align-items-center small">
                                        <div class="col-md-5">
                                            <div class="fw-bold text-dark">
                                                <span class="text-success me-1">#<c:out value="${m.rideCode}" /></span>
                                                <c:out value="${m.pickupAddress}" /> &rarr; <c:out value="${m.dropoffAddress}" />
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.78rem;">
                                                Khách: <strong><c:out value="${m.customerName}" /></strong>
                                                <c:if test="${m.contactRevealed}"> • SĐT: <strong class="text-success"><c:out value="${m.customerPhone}" /></strong></c:if>
                                            </div>
                                            <div class="text-secondary" style="font-size: 0.78rem;">
                                                Khung giờ chiếm dụng: <strong><c:out value="${m.slotRangeText}" /></strong>
                                            </div>
                                            <c:if test="${m.rated}">
                                                <div class="text-success fw-semibold mt-1" style="font-size: 0.75rem;">
                                                    <i class="ri-star-fill text-warning me-1"></i>Khách chấm ${m.ratingStars}★: <c:out value="${m.ratingComment}" />
                                                </div>
                                            </c:if>
                                        </div>

                                        <div class="col-6 col-md-3">
                                            <div class="text-secondary" style="font-size: 0.74rem;">Thực nhận / Thanh toán</div>
                                            <div class="fw-bold text-success"><fmt:formatNumber value="${m.driverNetAmount}" type="number" groupingUsed="true" />đ</div>
                                            <div class="text-secondary" style="font-size: 0.74rem;"><c:out value="${m.paymentMethodLabel}" /></div>
                                        </div>

                                        <div class="col-6 col-md-4 text-end">
                                            <div class="mb-2">
                                                <span class="badge rounded-pill ${m.status == 'CANCELLED' || m.status == 'REJECTED' ? 'bg-danger-subtle text-danger' : 'bg-success-subtle text-success'}">
                                                    <c:out value="${m.statusLabel}" />
                                                </span>
                                            </div>

                                            <div class="d-flex flex-wrap justify-content-end gap-1">
                                                <c:if test="${m.status == 'ACCEPTED'}">
                                                    <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="start">
                                                        <input type="hidden" name="rideCode" value="${m.rideCode}">
                                                        <button type="button" class="btn btn-eco btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Bắt đầu đón khách #${m.rideCode}"
                                                                data-confirm-msg="Xác nhận bạn đã đón khách ${m.customerName} lên xe?"
                                                                data-confirm-btn="Bắt đầu chuyến">Đã đón khách</button>
                                                    </form>

                                                    <button type="button" class="btn btn-outline-danger btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                            data-bs-toggle="modal" data-bs-target="#driverCancelModal"
                                                            onclick="openDriverCancelModal('${m.rideCode}', '<c:out value="${m.customerName}" />')">
                                                        Hủy chuyến
                                                    </button>
                                                </c:if>

                                                <c:if test="${m.status == 'IN_PROGRESS'}">
                                                    <form action="${ctx}/driver/waiting-rides" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="complete">
                                                        <input type="hidden" name="rideCode" value="${m.rideCode}">
                                                        <button type="button" class="btn btn-eco btn-sm py-1 px-2" style="font-size: 0.76rem;"
                                                                onclick="xanhdiConfirmButton(this)"
                                                                data-confirm-title="Hoàn tất chuyến #${m.rideCode}"
                                                                data-confirm-msg="Xác nhận đã trả khách an toàn tại điểm đến? Tiền online sẽ vào Ngăn Tạm giữ 24h; chuyến tiền mặt sẽ tự trừ 10% phí sàn."
                                                                data-confirm-btn="Xác nhận hoàn tất">Hoàn tất</button>
                                                    </form>
                                                </c:if>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</main>

<!-- MODAL TÀI XẾ HỦY CHUYẾN -->
<div class="modal fade" id="driverCancelModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4 shadow-lg">
            <form action="${ctx}/driver/waiting-rides" method="post">
                <input type="hidden" name="action" value="driverCancel">
                <input type="hidden" name="rideCode" id="dcRideCode">
                <div class="modal-header border-bottom" style="border-color: var(--border-soft) !important;">
                    <h6 class="modal-title fw-bold text-danger"><i class="ri-close-circle-line me-1"></i>Hủy chuyến <span id="dcRideLabel"></span></h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body small d-grid gap-3">
                    <div class="p-2 px-3 rounded-3" style="background: #FEF2F2; border: 1px solid #FECACA;">
                        Khách: <strong id="dcCustomerName"></strong> • Hủy do lỗi khách không trừ chuyên cần; hủy do lỗi tài xế bị <strong>-5% chuyên cần</strong>.
                    </div>
                    <div class="d-grid gap-2">
                        <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                            <input class="form-check-input mt-0" type="radio" name="reasonCode" value="NO_SHOW" checked>
                            <span>Không thấy khách ra điểm đón quá giờ hẹn (0% phạt)</span>
                        </label>
                        <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                            <input class="form-check-input mt-0" type="radio" name="reasonCode" value="CUSTOMER_CANCELLED">
                            <span>Khách gọi báo không cần đi nữa (0% phạt)</span>
                        </label>
                        <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                            <input class="form-check-input mt-0" type="radio" name="reasonCode" value="WRONG_PICKUP">
                            <span>Sai điểm đón / không liên lạc được (0% phạt)</span>
                        </label>
                        <label class="p-2 px-3 rounded-3 border d-flex align-items-center gap-2" style="cursor: pointer;">
                            <input class="form-check-input mt-0" type="radio" name="reasonCode" value="VEHICLE_ISSUE">
                            <span>Xe gặp sự cố đột xuất (-5% chuyên cần)</span>
                        </label>
                    </div>
                    <div>
                        <label class="form-label fw-semibold">Ghi chú thêm gửi về cho khách</label>
                        <textarea name="cancelNote" rows="2" class="form-control form-control-sm" placeholder="Nhập ghi chú nếu có..."></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: var(--border-soft) !important;">
                    <button type="button" class="btn btn-eco-outline btn-sm" data-bs-dismiss="modal">Quay lại</button>
                    <button type="submit" class="btn btn-danger btn-sm">Xác nhận hủy &amp; Báo khách</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openDriverCancelModal(rideCode, customerName) {
        document.getElementById('dcRideCode').value = rideCode;
        document.getElementById('dcRideLabel').textContent = '#' + rideCode;
        document.getElementById('dcCustomerName').textContent = customerName;
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />