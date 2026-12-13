<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="chatUserName" value="Khách hàng" />
<c:if test="${not empty sessionScope.currentUser and not empty sessionScope.currentUser.fullName}">
    <c:set var="chatUserName" value="${sessionScope.currentUser.fullName}" />
</c:if>

<footer class="border-top bg-white py-5 mt-5" style="border-color: var(--border-soft) !important;">
    <div class="container">
        <div class="row g-4">
            <div class="col-md-5">
                <div class="fw-bold fs-5 mb-2" style="color: var(--eco-dark);">
                    <i class="ri-flashlight-fill text-success me-1"></i>XanhDi
                </div>
                <p class="text-secondary small mb-0" style="max-width: 340px;">
                    Thuê xe tự lái &amp; đặt xe có tài xế phủ sóng 63 tỉnh thành Việt Nam.
                </p>
            </div>
            <div class="col-6 col-md-3">
                <h6 class="fw-bold small mb-3">Dịch vụ</h6>
                <ul class="list-unstyled small d-grid gap-2 mb-0">
                    <li><a href="${pageContext.request.contextPath}/cars" class="text-secondary text-decoration-none">Thuê xe tự lái</a></li>
                    <li><a href="${pageContext.request.contextPath}/ride/book" class="text-secondary text-decoration-none">Đặt xe có tài xế</a></li>
                    <li><a href="${pageContext.request.contextPath}/register/owner" class="text-secondary text-decoration-none">Đăng ký chủ xe</a></li>
                </ul>
            </div>
            <div class="col-6 col-md-4">
                <h6 class="fw-bold small mb-3">Hỗ trợ</h6>
                <ul class="list-unstyled small d-grid gap-2 mb-0 text-secondary">
                    <li>Hotline 24/7: <strong class="text-dark">1900 8868</strong></li>
                    <li>Email: hotro@xanhdi.vn</li>
                    <li><a href="${pageContext.request.contextPath}/guide#insurance-dispute" class="text-secondary text-decoration-none">eKYC &amp; Chính sách bảo hiểm</a></li>
                </ul>
            </div>
        </div>
        <div class="border-top mt-4 pt-3 text-center small text-secondary" style="border-color: var(--border-soft) !important;">
            © 2026 XanhDi Vietnam. All rights reserved.
        </div>
    </div>
</footer>

<!-- MODAL XÁC NHẬN -->
<div class="modal fade" id="globalConfirmModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 420px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div class="modal-body p-4 text-center">
                <div id="gcIconWrap" class="mx-auto mb-3 d-flex align-items-center justify-content-center rounded-circle" style="width: 54px; height: 54px; background: #FEF3C7; color: #D97706;">
                    <i id="gcIcon" class="ri-alert-line fs-3"></i>
                </div>
                <h5 id="gcTitle" class="fw-bold mb-2" style="color: var(--eco-dark);">Xác nhận</h5>
                <p id="gcMessage" class="small text-secondary mb-4" style="line-height: 1.6;">Bạn chắc chắn muốn tiếp tục?</p>
                <div class="d-flex gap-2 justify-content-center">
                    <button type="button" class="btn btn-eco-outline flex-fill" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" id="gcConfirmBtn" class="btn btn-eco flex-fill">Xác nhận</button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- MÀN HÌNH LOADING -->
<style>
    #xanhdiLoaderOverlay { position: fixed; inset: 0; z-index: 99999; background: rgba(255, 255, 255, 0.82); backdrop-filter: blur(4px); display: none; align-items: center; justify-content: center; flex-direction: column; opacity: 0; transition: opacity 0.15s ease; }
    #xanhdiLoaderOverlay.active { display: flex; opacity: 1; }
    .xanhdi-loader-card { background: #ffffff; border: 1px solid #d1fae5; border-radius: 16px; padding: 22px 30px; box-shadow: 0 12px 32px rgba(10, 92, 68, 0.12); text-align: center; min-width: 220px; }
</style>
<div id="xanhdiLoaderOverlay" aria-hidden="true">
    <div class="xanhdi-loader-card">
        <div class="spinner-border text-success mb-3" style="width: 2.3rem; height: 2.3rem;" role="status">
            <span class="visually-hidden">Loading...</span>
        </div>
        <div id="xanhdiLoaderText" class="fw-semibold small" style="color: var(--eco-dark, #0A5C44);">Đang tải...</div>
    </div>
</div>

<!-- MODAL THANH TOÁN QR ZALOPAY -->
<div class="modal fade" id="qrGatewayModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 430px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div id="qrGwHeader" class="modal-header border-0 text-white" style="background: linear-gradient(135deg, #0068ff 0%, #00a8ff 100%);">
                <div class="d-flex align-items-center gap-2">
                    <i class="ri-qr-scan-2-line fs-5"></i>
                    <div>
                        <h6 id="qrGwTitle" class="modal-title fw-bold mb-0">Thanh toán QR ZaloPay</h6>
                        <div id="qrGwServiceTag" class="opacity-75" style="font-size: 0.72rem;">XanhDi Vietnam</div>
                    </div>
                </div>
                <button type="button" class="btn-close btn-close-white" id="qrModalCloseBtn" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center p-4">
                <div id="qrGwLoading" class="py-4">
                    <div class="spinner-border text-primary mb-2"></div>
                    <div class="small text-secondary">Đang tạo mã QR ZaloPay...</div>
                </div>
                <div id="qrGwReady" class="d-none">
                    <div class="small text-secondary mb-1" id="qrGwDesc"></div>
                    <div id="qrGwAmount" class="fs-3 fw-bold mb-2" style="color: #0068ff;">0đ</div>
                    <div id="qrImgWrap" class="d-inline-block p-2 bg-white border rounded-4 shadow-sm mb-2">
                        <img id="qrGwImg" src="" alt="Mã QR ZaloPay" style="width: 210px; height: 210px;" onerror="if(!this.dataset.fb){this.dataset.fb='1';this.src='https://quickchart.io/qr?size=210&text='+encodeURIComponent(this.dataset.raw||'XANHDI');}">
                    </div>
                    <div class="small text-secondary mb-3">
                        Mã GD: <strong id="qrGwCode"></strong> • Còn <strong id="qrGwTimer" class="text-danger">05:00</strong>
                    </div>
                    <div id="qrGwStatusBadge" class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
                        <span class="spinner-border spinner-border-sm me-1"></span>Đang chờ tự động xác nhận chuyển tiền...
                    </div>
                    <a id="qrGwPayUrlBtn" href="#" target="_blank" class="btn btn-outline-primary w-100 py-2 mb-2 fw-semibold" data-no-loader>
                        <i class="ri-external-link-line me-1"></i>Mở cổng thanh toán ZaloPay
                    </a>
                    <button type="button" id="qrCancelPendingBtn" class="btn btn-link btn-sm text-secondary text-decoration-none d-none mb-2" data-no-loader>Hủy phiên thanh toán này để tạo mã khác</button>
                    <button type="button" id="zlpFinalizeBtn" class="btn btn-eco w-100 py-2 fw-bold d-none" disabled>
                        <i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Xuất hóa đơn
                    </button>
                    <div id="qrGwHint" class="text-secondary mt-2" style="font-size: 0.74rem;">
                        Dùng ứng dụng <strong>ZaloPay / ZaloPayQC</strong> quét mã QR hoặc bấm mở cổng thanh toán. Nút hoàn tất sẽ tự mở khóa ngay khi nhận tiền.
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- THANH NỔI KHÔI PHỤC GIAO DỊCH ZALOPAY -->
<div id="zlpResumeBar" class="d-none position-fixed start-0 p-3 rounded-4 shadow-lg bg-white border" style="bottom: 68px; left: 18px; z-index: 1055; max-width: 380px; border-color: #0068ff !important;">
    <div class="d-flex align-items-start gap-2">
        <div id="zlpResumeIcon" class="rounded-circle d-flex align-items-center justify-content-center flex-shrink-0 text-white" style="width: 36px; height: 36px; background: #0068ff;"><i class="ri-qr-scan-2-line"></i></div>
        <div class="flex-grow-1 small">
            <div id="zlpResumeTitle" class="fw-bold text-dark">Giao dịch ZaloPay đang chờ</div>
            <div id="zlpResumeDesc" class="text-secondary" style="font-size: 0.78rem;"></div>
            <div class="d-flex gap-2 mt-2">
                <button type="button" id="zlpResumeOpenBtn" class="btn btn-primary btn-sm fw-semibold px-3" data-no-loader>Quay lại quét QR</button>
                <button type="button" id="zlpResumeCancelBtn" class="btn btn-outline-secondary btn-sm px-2" data-no-loader>Hủy</button>
            </div>
        </div>
    </div>
</div>

<!-- MODAL CHỌN KHU VỰC / ĐỊNH VỊ -->
<div class="modal fade" id="xanhdiLocationModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 440px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div class="modal-header border-0 text-white" style="background: linear-gradient(135deg, #0A5C44 0%, #16A34A 100%);">
                <div class="d-flex align-items-center gap-2">
                    <i class="ri-map-pin-user-fill fs-5"></i>
                    <div>
                        <h6 class="modal-title fw-bold mb-0">Bạn đang ở khu vực nào?</h6>
                        <div class="opacity-75" style="font-size: 0.74rem;">XanhDi sẽ ưu tiên xe &amp; tài xế ngay gần bạn</div>
                    </div>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="modal-body p-4">
                <button type="button" id="xdAutoGpsBtn" class="btn btn-eco w-100 py-2 fw-semibold mb-3" data-no-loader>
                    <i class="ri-crosshair-2-line me-1"></i>Định vị GPS tự động vị trí hiện tại
                </button>
                <div id="xdGpsStatus" class="small text-secondary text-center mb-3 d-none"></div>
                <div class="text-center small text-secondary mb-2">— hoặc chọn Tỉnh / Thành phố —</div>
                <div id="xdProvinceList" class="d-flex flex-wrap gap-2 justify-content-center mb-3"></div>
                <div class="small text-secondary text-center" style="font-size: 0.75rem;">Vị trí sẽ được lưu để lọc chính xác xe tự lái &amp; tài xế trong khu vực của bạn.</div>
            </div>
        </div>
    </div>
</div>

<button type="button" id="xdLocationBadgeBtn" class="btn btn-white bg-white border shadow-sm rounded-pill position-fixed d-none align-items-center gap-1 px-3 py-2 small fw-semibold" style="bottom: 18px; left: 18px; z-index: 1040; border-color: #C2F0DC !important; color: var(--eco-dark);" title="Đổi khu vực tìm xe" data-no-loader>
    <i class="ri-map-pin-2-fill text-success"></i>
    <span id="xdLocationBadgeText">Chọn khu vực</span>
    <i class="ri-arrow-down-s-line text-secondary"></i>
</button>

<!-- WIDGET CHAT AI & CSKH -->
<div class="xanhdi-chat-wrapper">
    <button type="button" id="chatToggleBtn" class="chat-fab" aria-label="Hỗ trợ XanhDi">
        <i class="ri-robot-2-line fs-4" id="chatFabIcon"></i>
        <span class="chat-fab-badge">AI</span>
    </button>
    <div id="chatBox" class="chat-box d-none" data-user-name="<c:out value='${chatUserName}' />">
        <div class="chat-header">
            <div class="d-flex align-items-center gap-2">
                <div class="chat-avatar" id="chatHeaderAvatar"><i class="ri-robot-2-line"></i></div>
                <div>
                    <div class="fw-bold small text-white" id="chatHeaderTitle">Trợ lý AI XanhDi</div>
                    <div class="d-flex align-items-center gap-1" style="font-size: 0.72rem; color: #C2F0DC;">
                        <span class="online-dot"></span>
                        <span id="chatHeaderStatus">Trực tuyến 24/7</span>
                    </div>
                </div>
            </div>
            <div class="d-flex align-items-center gap-1">
                <button type="button" id="switchAgentTopBtn" class="btn btn-sm text-white-50 p-1" title="Gặp CSKH"><i class="ri-customer-service-2-line fs-5"></i></button>
                <button type="button" id="endAgentChatBtn" class="btn btn-sm text-white-50 p-1 d-none" title="Kết thúc"><i class="ri-logout-circle-r-line fs-5"></i></button>
                <button type="button" id="chatCloseBtn" class="btn btn-sm text-white p-1" aria-label="Đóng"><i class="ri-close-line fs-5"></i></button>
            </div>
        </div>
        <div id="chatMessages" class="chat-messages">
            <div class="chat-msg bot">
                <div class="chat-bubble">Xin chào! Mình là <strong>Trợ lý AI XanhDi</strong>. Bạn cần hỗ trợ gì hôm nay?</div>
            </div>
        </div>
        <div id="chatQuickReplies" class="chat-quick-replies">
            <button type="button" class="quick-chip" data-q="Thủ tục thuê xe tự lái cần gì?">📄 Thủ tục thuê xe</button>
            <button type="button" class="quick-chip" data-q="Ưu đãi giảm 15% xe điện áp dụng thế nào?">⚡ Ưu đãi xe điện</button>
            <button type="button" class="quick-chip" data-q="Đặt xe có tài xế sân bay, liên tỉnh thế nào?">🧑‍✈️ Đặt xe có tài xế</button>
            <button type="button" class="quick-chip" data-q="Chính sách cọc và hủy chuyến ra sao?">🛡️ Cọc &amp; hủy chuyến</button>
            <button type="button" class="quick-chip chip-agent" data-q="__CONNECT_AGENT__">🎧 Gặp CSKH</button>
        </div>
        <form id="chatForm" class="chat-input-area" data-no-loader>
            <input type="text" id="chatInput" class="form-control form-control-sm border-0 shadow-none" placeholder="Nhập câu hỏi..." autocomplete="off">
            <button type="submit" class="btn btn-eco btn-sm px-3" aria-label="Gửi"><i class="ri-send-plane-2-fill"></i></button>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<!-- SCRIPT 1: LOADER (ĐÃ SỬA LỖI TREO KHI CLICK MENU ANCHOR) -->
<script