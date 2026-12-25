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
                    <li>
                        <a href="${pageContext.request.contextPath}/guide#insurance-dispute" class="text-secondary text-decoration-none">
                            eKYC &amp; Chính sách bảo hiểm
                        </a>
                    </li>
                </ul>
            </div>
        </div>
        <div class="border-top mt-4 pt-3 text-center small text-secondary" style="border-color: var(--border-soft) !important;">
            © 2026 XanhDi Vietnam. All rights reserved.
        </div>
    </div>
</footer>

<!-- 1. MODAL XÁC NHẬN -->
<div class="modal fade" id="globalConfirmModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 420px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div class="modal-body p-4 text-center">
                <div id="gcIconWrap" class="mx-auto mb-3 d-flex align-items-center justify-content-center rounded-circle"
                     style="width: 54px; height: 54px; background: #FEF3C7; color: #D97706;">
                    <i id="gcIcon" class="ri-alert-line fs-3"></i>
                </div>
                <h5 id="gcTitle" class="fw-bold mb-2" style="color: var(--eco-dark);">Xác nhận</h5>
                <p id="gcMessage" class="small text-secondary mb-4" style="line-height: 1.6;">
                    Bạn chắc chắn muốn tiếp tục?
                </p>
                <div class="d-flex gap-2 justify-content-center">
                    <button type="button" class="btn btn-eco-outline flex-fill" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" id="gcConfirmBtn" class="btn btn-eco flex-fill">Xác nhận</button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 2. MÀN HÌNH LOADING -->
<style>
    #xanhdiLoaderOverlay {
        position: fixed;
        inset: 0;
        z-index: 99999;
        background: rgba(255, 255, 255, 0.82);
        backdrop-filter: blur(4px);
        display: none;
        align-items: center;
        justify-content: center;
        flex-direction: column;
        opacity: 0;
        transition: opacity 0.15s ease;
    }
    #xanhdiLoaderOverlay.active {
        display: flex;
        opacity: 1;
    }
    .xanhdi-loader-card {
        background: #ffffff;
        border: 1px solid #d1fae5;
        border-radius: 16px;
        padding: 22px 30px;
        box-shadow: 0 12px 32px rgba(10, 92, 68, 0.12);
        text-align: center;
        min-width: 220px;
    }
</style>

<div id="xanhdiLoaderOverlay" aria-hidden="true">
    <div class="xanhdi-loader-card">
        <div class="spinner-border text-success mb-3" style="width: 2.3rem; height: 2.3rem;" role="status">
            <span class="visually-hidden">Loading...</span>
        </div>
        <div id="xanhdiLoaderText" class="fw-semibold small" style="color: var(--eco-dark, #0A5C44);">
            Đang tải...
        </div>
    </div>
</div>

<!-- 3. MODAL THANH TOÁN QR ZALOPAY -->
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
                        <img id="qrGwImg" src="" alt="Mã QR ZaloPay" style="width: 210px; height: 210px;"
                             onerror="if(!this.dataset.fb){this.dataset.fb='1';this.src='https://quickchart.io/qr?size=210&text='+encodeURIComponent(this.dataset.raw||'XANHDI');}">
                    </div>

                    <div class="small text-secondary mb-3">
                        Mã GD: <strong id="qrGwCode"></strong> • Còn <strong id="qrGwTimer" class="text-danger">05:00</strong>
                    </div>

                    <div id="qrGwStatusBadge" class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
                        <span class="spinner-border spinner-border-sm me-1"></span>
                        Đang chờ tự động xác nhận chuyển tiền...
                    </div>

                    <a id="qrGwPayUrlBtn" href="#" target="_blank" class="btn btn-outline-primary w-100 py-2 mb-2 fw-semibold" data-no-loader>
                        <i class="ri-external-link-line me-1"></i>Mở cổng thanh toán ZaloPay
                    </a>

                    <button type="button" id="qrCancelPendingBtn" class="btn btn-link btn-sm text-secondary text-decoration-none d-none mb-2" data-no-loader>
                        Hủy phiên thanh toán này để tạo mã khác
                    </button>

                    <!-- CHỈ HIỆN & MỞ KHÓA SAU KHI SERVER XÁC THỰC VERIFIED_PAID -->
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

<!-- THANH NỔI KHÔI PHỤC GIAO DỊCH ZALOPAY DANG DỞ -->
<div id="zlpResumeBar" class="d-none position-fixed start-0 p-3 rounded-4 shadow-lg bg-white border"
     style="bottom: 68px; left: 18px; z-index: 1055; max-width: 380px; border-color: #0068ff !important;">
    <div class="d-flex align-items-start gap-2">
        <div id="zlpResumeIcon" class="rounded-circle d-flex align-items-center justify-content-center flex-shrink-0 text-white"
             style="width: 36px; height: 36px; background: #0068ff;">
            <i class="ri-qr-scan-2-line"></i>
        </div>
        <div class="flex-grow-1 small">
            <div id="zlpResumeTitle" class="fw-bold text-dark">Giao dịch ZaloPay đang chờ</div>
            <div id="zlpResumeDesc" class="text-secondary" style="font-size: 0.78rem;"></div>
            <div class="d-flex gap-2 mt-2">
                <button type="button" id="zlpResumeOpenBtn" class="btn btn-primary btn-sm fw-semibold px-3" data-no-loader>
                    Quay lại quét QR
                </button>
                <button type="button" id="zlpResumeCancelBtn" class="btn btn-outline-secondary btn-sm px-2" data-no-loader>
                    Hủy
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 4. MODAL CHỌN KHU VỰC / ĐỊNH VỊ GPS TỰ ĐỘNG -->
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

                <div class="small text-secondary text-center" style="font-size: 0.75rem;">
                    Vị trí sẽ được lưu để lọc chính xác xe tự lái &amp; tài xế trong khu vực của bạn.
                </div>
            </div>
        </div>
    </div>
</div>

<!-- NÚT HIỂN THỊ / ĐỔI KHU VỰC HIỆN TẠI -->
<button type="button" id="xdLocationBadgeBtn"
        class="btn btn-white bg-white border shadow-sm rounded-pill position-fixed d-none align-items-center gap-1 px-3 py-2 small fw-semibold"
        style="bottom: 18px; left: 18px; z-index: 1040; border-color: #C2F0DC !important; color: var(--eco-dark);"
        title="Đổi khu vực tìm xe" data-no-loader>
    <i class="ri-map-pin-2-fill text-success"></i>
    <span id="xdLocationBadgeText">Chọn khu vực</span>
    <i class="ri-arrow-down-s-line text-secondary"></i>
</button>

<!-- 5. WIDGET CHAT AI & CSKH -->
<div class="xanhdi-chat-wrapper">
    <button type="button" id="chatToggleBtn" class="chat-fab" aria-label="Hỗ trợ XanhDi">
        <i class="ri-robot-2-line fs-4" id="chatFabIcon"></i>
        <span class="chat-fab-badge">AI</span>
    </button>

    <div id="chatBox" class="chat-box d-none" data-user-name="<c:out value='${chatUserName}' />">
        <div class="chat-header">
            <div class="d-flex align-items-center gap-2">
                <div class="chat-avatar" id="chatHeaderAvatar">
                    <i class="ri-robot-2-line"></i>
                </div>
                <div>
                    <div class="fw-bold small text-white" id="chatHeaderTitle">Trợ lý AI XanhDi</div>
                    <div class="d-flex align-items-center gap-1" style="font-size: 0.72rem; color: #C2F0DC;">
                        <span class="online-dot"></span>
                        <span id="chatHeaderStatus">Trực tuyến 24/7</span>
                    </div>
                </div>
            </div>
            <div class="d-flex align-items-center gap-1">
                <button type="button" id="switchAgentTopBtn" class="btn btn-sm text-white-50 p-1" title="Gặp CSKH">
                    <i class="ri-customer-service-2-line fs-5"></i>
                </button>
                <button type="button" id="endAgentChatBtn" class="btn btn-sm text-white-50 p-1 d-none" title="Kết thúc">
                    <i class="ri-logout-circle-r-line fs-5"></i>
                </button>
                <button type="button" id="chatCloseBtn" class="btn btn-sm text-white p-1" aria-label="Đóng">
                    <i class="ri-close-line fs-5"></i>
                </button>
            </div>
        </div>

        <div id="chatMessages" class="chat-messages">
            <div class="chat-msg bot">
                <div class="chat-bubble">
                    Xin chào! Mình là <strong>Trợ lý AI XanhDi</strong>. Bạn cần hỗ trợ gì hôm nay?
                </div>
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
            <input type="text" id="chatInput" class="form-control form-control-sm border-0 shadow-none"
                   placeholder="Nhập câu hỏi..." autocomplete="off">
            <button type="submit" class="btn btn-eco btn-sm px-3" aria-label="Gửi">
                <i class="ri-send-plane-2-fill"></i>
            </button>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<!-- SCRIPT 1: LOADER (KHÔNG CHẶN DELAY 450ms KHI CHUYỂN TRANG) -->
<script>
    (function initXanhDiLoader() {
        const overlay = document.getElementById('xanhdiLoaderOverlay');
        const textEl = document.getElementById('xanhdiLoaderText');
        if (!overlay) return;

        let loaderTimer = null;

        window.showXanhDiLoader = function (msg) {
            if (loaderTimer) { clearTimeout(loaderTimer); loaderTimer = null; }
            if (textEl) textEl.textContent = msg || 'Đang xử lý...';
            overlay.classList.add('active');
        };

        window.hideXanhDiLoader = function () {
            if (loaderTimer) { clearTimeout(loaderTimer); loaderTimer = null; }
            overlay.classList.remove('active');
        };

        window.addEventListener('pageshow', function () {
            window.hideXanhDiLoader();
        });

        // Không e.preventDefault() để trình duyệt điều hướng ngay ở 0ms;
        // Chỉ hiện loader nếu trang tải chậm quá 120ms để cảm giác chuyển trang mượt mà
        document.addEventListener('click', function (e) {
            if (e.defaultPrevented) return;
            const link = e.target.closest('a');
            if (!link) return;

            const href = link.getAttribute('href');
            if (!href || href.startsWith('#') || href.startsWith('javascript:')
                    || href.startsWith('mailto:') || href.startsWith('tel:')) return;
            if (link.target === '_blank' || link.hasAttribute('download')
                    || link.hasAttribute('data-bs-toggle') || link.hasAttribute('data-no-loader')) return;
            if (e.ctrlKey || e.metaKey || e.shiftKey || e.altKey || e.button !== 0) return;

            const msg = link.dataset.loadingText || 'Đang tải...';
            loaderTimer = setTimeout(function () {
                window.showXanhDiLoader(msg);
            }, 120);
        });

        document.addEventListener('submit', function (e) {
            if (e.defaultPrevented) return;
            const form = e.target;
            if (!form || form.hasAttribute('data-no-loader')) return;
            if (form.dataset.confirmMsg && form.dataset.confirmed !== 'true') return;

            window.showXanhDiLoader(form.dataset.loadingText || 'Đang xử lý...');
        });
    })();
</script>

<!-- SCRIPT 2: MODAL XÁC NHẬN -->
<script>
    (function initGlobalConfirm() {
        let pendingForm = null;

        function submitWithLoader(form) {
            if (window.showXanhDiLoader) {
                window.showXanhDiLoader(form.dataset.loadingText || 'Đang xử lý...');
            }
            form.dataset.loaderDone = 'true';
            HTMLFormElement.prototype.submit.call(form);
        }

        function openConfirm(form, e) {
            if (!form || !form.dataset || !form.dataset.confirmMsg) return true;
            if (form.dataset.confirmed === 'true') return true;
            if (e) e.preventDefault();

            const title = form.dataset.confirmTitle || 'Xác nhận';
            const msg = form.dataset.confirmMsg;
            const btnText = form.dataset.confirmBtn || 'Xác nhận';
            const tone = form.dataset.confirmTone || 'eco';

            const modalEl = document.getElementById('globalConfirmModal');
            if (!modalEl || typeof bootstrap === 'undefined' || !bootstrap.Modal) {
                if (window.confirm(title + '\n\n' + msg)) {
                    form.dataset.confirmed = 'true';
                    submitWithLoader(form);
                }
                return false;
            }

            pendingForm = form;
            document.getElementById('gcTitle').textContent = title;
            document.getElementById('gcMessage').textContent = msg;

            const confirmBtn = document.getElementById('gcConfirmBtn');
            const iconWrap = document.getElementById('gcIconWrap');
            const iconEl = document.getElementById('gcIcon');

            confirmBtn.textContent = btnText;
            confirmBtn.className = 'btn flex-fill ' + (tone === 'danger' ? 'btn-danger' : 'btn-eco');

            if (tone === 'danger') {
                iconWrap.style.background = '#FEE2E2';
                iconWrap.style.color = '#DC2626';
                iconEl.className = 'ri-error-warning-line fs-3';
            } else {
                iconWrap.style.background = '#FEF3C7';
                iconWrap.style.color = '#D97706';
                iconEl.className = 'ri-shield-check-line fs-3';
            }

            bootstrap.Modal.getOrCreateInstance(modalEl).show();
            return false;
        }

        window.xanhdiConfirmForm = openConfirm;

        window.xanhdiConfirmButton = function (btn) {
            if (!btn) return;
            const form = btn.closest('form');
            if (!form) return;

            if (btn.dataset.confirmTitle) form.dataset.confirmTitle = btn.dataset.confirmTitle;
            if (btn.dataset.confirmMsg) form.dataset.confirmMsg = btn.dataset.confirmMsg;
            if (btn.dataset.confirmBtn) form.dataset.confirmBtn = btn.dataset.confirmBtn;
            if (btn.dataset.confirmTone) form.dataset.confirmTone = btn.dataset.confirmTone;

            form.dataset.confirmed = 'false';
            openConfirm(form, null);
        };

        document.addEventListener('submit', function (e) {
            if (e.defaultPrevented) return;
            const form = e.target;
            if (form && form.dataset && form.dataset.confirmMsg && form.dataset.confirmed !== 'true') {
                openConfirm(form, e);
            }
        }, true);

        const confirmBtn = document.getElementById('gcConfirmBtn');
        if (confirmBtn) {
            confirmBtn.addEventListener('click', function () {
                if (!pendingForm) return;
                const formToSubmit = pendingForm;
                pendingForm = null;
                formToSubmit.dataset.confirmed = 'true';

                const modalEl = document.getElementById('globalConfirmModal');
                if (modalEl && typeof bootstrap !== 'undefined') {
                    bootstrap.Modal.getOrCreateInstance(modalEl).hide();
                }
                submitWithLoader(formToSubmit);
            });
        }
    })();
</script>

<!-- SCRIPT 3: CỔNG THANH TOÁN QR ZALOPAY (CHỈ GỌI /active KHI THỰC SỰ CÓ PHIÊN ĐANG CHỜ) -->
<script>
    (function initZaloPayGateway() {
        const ctxPath = '${pageContext.request.contextPath}';
        const isLoggedIn = ${not empty sessionScope.currentUser};
        const ZLP_FLAG_KEY = 'xanhdi_zlp_has_active_v1';

        const EP = {
            create: ctxPath + '/api/zalopay/create',
            status: ctxPath + '/api/zalopay/status',
            finalize: ctxPath + '/api/zalopay/finalize',
            active: ctxPath + '/api/zalopay/active',
            cancel: ctxPath + '/api/zalopay/cancel'
        };

        let pollTimer = null;
        let countdownTimer = null;
        let bgResumeTimer = null;
        let activeOrderId = null;
        let activeStatus = 'NONE';
        let isFinalizing = false;
        let isModalOpen = false;
        let pendingHideModal = false;
        let cachedActiveZlp = null;

        function setZlpActiveFlag(val) {
            try {
                if (val) localStorage.setItem(ZLP_FLAG_KEY, '1');
                else localStorage.removeItem(ZLP_FLAG_KEY);
            } catch (e) {}
        }

        function hasZlpActiveFlag() {
            try {
                return localStorage.getItem(ZLP_FLAG_KEY) === '1';
            } catch (e) {
                return false;
            }
        }

        function escHtml(str) {
            return String(str || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        }

        function stopTimers() {
            if (pollTimer) { clearInterval(pollTimer); pollTimer = null; }
            if (countdownTimer) { clearInterval(countdownTimer); countdownTimer = null; }
        }

        function stopBgResumeTimer() {
            if (bgResumeTimer) { clearInterval(bgResumeTimer); bgResumeTimer = null; }
        }

        const modalEl = document.getElementById('qrGatewayModal');
        const finalizeBtn = document.getElementById('zlpFinalizeBtn');
        const cancelPendingBtn = document.getElementById('qrCancelPendingBtn');
        const resumeBar = document.getElementById('zlpResumeBar');
        const resumeIcon = document.getElementById('zlpResumeIcon');
        const resumeTitle = document.getElementById('zlpResumeTitle');
        const resumeDesc = document.getElementById('zlpResumeDesc');
        const resumeOpenBtn = document.getElementById('zlpResumeOpenBtn');
        const resumeCancelBtn = document.getElementById('zlpResumeCancelBtn');

        function hideModalSafely() {
            if (!modalEl || typeof bootstrap === 'undefined') return;
            const instance = bootstrap.Modal.getOrCreateInstance(modalEl);
            if (!isModalOpen) pendingHideModal = true;
            instance.hide();
        }

        function hideResumeBar() {
            stopBgResumeTimer();
            if (resumeBar) resumeBar.classList.add('d-none');
        }

        function showResumeBar(tx) {
            if (!resumeBar || !tx) return;
            cachedActiveZlp = tx;
            setZlpActiveFlag(true);

            const isPaid = tx.status === 'VERIFIED_PAID';
            resumeIcon.style.background = isPaid ? '#16a34a' : '#0068ff';
            resumeIcon.innerHTML = isPaid ? '<i class="ri-shield-check-fill"></i>' : '<i class="ri-qr-scan-2-line"></i>';
            resumeTitle.textContent = isPaid
                ? 'ZaloPay đã thanh toán thành công!'
                : 'Giao dịch ZaloPay đang chờ thanh toán';
            resumeDesc.innerHTML = '<strong>' + Number(tx.amount).toLocaleString('vi-VN') + 'đ</strong> • ' + escHtml(tx.orderInfo || '');
            resumeOpenBtn.className = isPaid ? 'btn btn-success btn-sm fw-semibold px-3' : 'btn btn-primary btn-sm fw-semibold px-3';
            resumeOpenBtn.textContent = isPaid ? 'Hoàn tất & Xuất hóa đơn' : 'Quay lại quét QR';
            resumeCancelBtn.classList.toggle('d-none', isPaid);
            resumeBar.classList.remove('d-none');

            if (!isPaid && !isModalOpen && !bgResumeTimer) {
                bgResumeTimer = setInterval(function () {
                    if (isModalOpen || isFinalizing || document.hidden) return;
                    checkActiveZaloPayOnPageLoad(true);
                }, 8000);
            } else if (isPaid) {
                stopBgResumeTimer();
            }
        }

        async function executeFinalize(orderId) {
            if (!orderId || isFinalizing) return;
            isFinalizing = true;
            stopTimers();
            stopBgResumeTimer();

            if (finalizeBtn) {
                finalizeBtn.disabled = true;
                finalizeBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang hoàn tất &amp; xuất hóa đơn...';
            }
            if (window.showXanhDiLoader) {
                window.showXanhDiLoader('Đang xác thực & xuất hóa đơn...');
            }

            try {
                const body = new URLSearchParams({ orderId: orderId });
                const res = await fetch(EP.finalize, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                    body: body.toString()
                });
                const data = await res.json();
                if (data.ok) {
                    activeStatus = 'COMPLETED';
                    setZlpActiveFlag(false);
                    hideResumeBar();
                    window.location.href = data.redirectUrl || (ctxPath + '/wallet');
                } else {
                    isFinalizing = false;
                    if (window.hideXanhDiLoader) window.hideXanhDiLoader();
                    alert(data.message || 'Không thể hoàn tất giao dịch.');
                    if (finalizeBtn) {
                        finalizeBtn.disabled = false;
                        finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Xuất hóa đơn';
                    }
                }
            } catch (err) {
                isFinalizing = false;
                if (window.hideXanhDiLoader) window.hideXanhDiLoader();
                alert('Lỗi kết nối khi hoàn tất giao dịch.');
                if (finalizeBtn) {
                    finalizeBtn.disabled = false;
                    finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Xuất hóa đơn';
                }
            }
        }

        function applyVerifiedState(transId) {
            stopTimers();
            activeStatus = 'VERIFIED_PAID';
            setZlpActiveFlag(true);
            const qrImgWrap = document.getElementById('qrImgWrap');
            const payUrlBtn = document.getElementById('qrGwPayUrlBtn');
            const statusBadge = document.getElementById('qrGwStatusBadge');
            if (qrImgWrap) qrImgWrap.classList.add('d-none');
            if (payUrlBtn) payUrlBtn.classList.add('d-none');
            if (cancelPendingBtn) cancelPendingBtn.classList.add('d-none');
            if (statusBadge) {
                statusBadge.className = 'alert alert-success py-2 px-3 small rounded-3 mb-3 fw-semibold';
                statusBadge.innerHTML = '<i class="ri-shield-check-fill me-1"></i>ZaloPay đã xác nhận thanh toán thành công!'
                    + (transId ? '<br><span class="fw-normal">Mã GD: <strong>' + escHtml(transId) + '</strong></span>' : '');
            }
            if (finalizeBtn) {
                finalizeBtn.classList.remove('d-none');
                finalizeBtn.disabled = false;
                finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Xuất hóa đơn';
            }
        }

        function renderQrModalWithData(data) {
            activeOrderId = data.orderId;
            activeStatus = data.status || 'PENDING';
            setZlpActiveFlag(activeStatus === 'PENDING' || activeStatus === 'VERIFIED_PAID');

            const amountEl = document.getElementById('qrGwAmount');
            const payUrlBtn = document.getElementById('qrGwPayUrlBtn');
            const loadingBox = document.getElementById('qrGwLoading');
            const readyBox = document.getElementById('qrGwReady');
            const statusBadge = document.getElementById('qrGwStatusBadge');
            const qrImgWrap = document.getElementById('qrImgWrap');
            const serviceTag = document.getElementById('qrGwServiceTag');

            if (serviceTag) serviceTag.textContent = data.serviceLabel || 'XanhDi Vietnam';
            document.getElementById('qrGwDesc').textContent = data.orderInfo || '';
            amountEl.textContent = Number(data.amount).toLocaleString('vi-VN') + 'đ';

            const qrImgEl = document.getElementById('qrGwImg');
            qrImgEl.dataset.fb = '';
            qrImgEl.dataset.raw = data.payUrl || data.orderId || 'XANHDI';
            qrImgEl.src = data.qrImgUrl;
            document.getElementById('qrGwCode').textContent = data.orderId;
            payUrlBtn.href = data.payUrl || '#';

            loadingBox.classList.add('d-none');
            readyBox.classList.remove('d-none');
            hideResumeBar();

            if (activeStatus === 'VERIFIED_PAID') {
                applyVerifiedState(data.zpTransId || '');
                return;
            }

            qrImgWrap.classList.remove('d-none');
            payUrlBtn.classList.toggle('d-none', !data.payUrl);
            if (cancelPendingBtn) cancelPendingBtn.classList.remove('d-none');
            finalizeBtn.classList.add('d-none');
            finalizeBtn.disabled = true;

            statusBadge.className = 'alert alert-warning py-2 px-3 small rounded-3 mb-3';
            statusBadge.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang chờ tự động xác nhận chuyển tiền...';

            let remain = Math.max(0, Number(data.expiresIn) || 300);
            const timerEl = document.getElementById('qrGwTimer');
            const updateTimerText = function () {
                const m = String(Math.floor(remain / 60)).padStart(2, '0');
                const s = String(remain % 60).padStart(2, '0');
                timerEl.textContent = m + ':' + s;
            };
            updateTimerText();

            stopTimers();
            countdownTimer = setInterval(function () {
                remain = Math.max(0, remain - 1);
                updateTimerText();
            }, 1000);

            pollTimer = setInterval(async function () {
                if (!activeOrderId || document.hidden) return;
                try {
                    const stRes = await fetch(EP.status + '?orderId=' + encodeURIComponent(activeOrderId));
                    const st = await stRes.json();
                    if (st.status === 'VERIFIED_PAID') {
                        applyVerifiedState(st.zpTransId || '');
                    } else if (st.status === 'COMPLETED') {
                        stopTimers();
                        activeStatus = 'COMPLETED';
                        setZlpActiveFlag(false);
                        window.location.href = st.redirectUrl || (ctxPath + '/wallet');
                    } else if (st.status === 'FAILED' || st.status === 'EXPIRED' || st.status === 'CANCELLED') {
                        stopTimers();
                        activeStatus = st.status;
                        setZlpActiveFlag(false);
                        payUrlBtn.classList.add('d-none');
                        if (cancelPendingBtn) cancelPendingBtn.classList.add('d-none');
                        statusBadge.className = 'alert alert-danger py-2 px-3 small rounded-3 mb-3';
                        statusBadge.innerHTML = '<i class="ri-close-circle-fill me-1"></i>' + escHtml(st.message || 'Giao dịch đã hủy hoặc hết hạn.');
                    }
                } catch (e) {}
            }, 3000);
        }

        if (modalEl) {
            modalEl.addEventListener('shown.bs.modal', function () {
                isModalOpen = true;
                stopBgResumeTimer();
                if (pendingHideModal) {
                    pendingHideModal = false;
                    bootstrap.Modal.getOrCreateInstance(modalEl).hide();
                }
            });
            modalEl.addEventListener('hidden.bs.modal', function () {
                isModalOpen = false;
                pendingHideModal = false;
                stopTimers();
                const closedOrderId = activeOrderId;
                const closedStatus = activeStatus;
                if (closedStatus === 'VERIFIED_PAID' && closedOrderId && !isFinalizing) {
                    executeFinalize(closedOrderId);
                    return;
                }
                if (closedStatus === 'PENDING' && closedOrderId) {
                    checkActiveZaloPayOnPageLoad(true);
                }
            });
        }

        if (finalizeBtn) {
            finalizeBtn.addEventListener('click', function () {
                executeFinalize(activeOrderId);
            });
        }

        async function cancelZaloPaySession(orderId) {
            if (!orderId) return;
            if (!confirm('Hủy phiên chờ thanh toán ZaloPay này?')) return;
            try {
                const body = new URLSearchParams({ orderId: orderId });
                const res = await fetch(EP.cancel, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                    body: body.toString()
                });
                const data = await res.json();
                if (data.alreadyPaid) {
                    alert(data.message);
                    executeFinalize(orderId);
                    return;
                }
                stopTimers();
                activeOrderId = null;
                activeStatus = 'CANCELLED';
                cachedActiveZlp = null;
                setZlpActiveFlag(false);
                hideResumeBar();
                hideModalSafely();
            } catch (e) {
                alert('Không thể hủy phiên lúc này.');
            }
        }

        if (cancelPendingBtn) {
            cancelPendingBtn.addEventListener('click', function () {
                cancelZaloPaySession(activeOrderId);
            });
        }

        if (resumeOpenBtn) {
            resumeOpenBtn.addEventListener('click', function () {
                if (!cachedActiveZlp) return;
                if (cachedActiveZlp.status === 'VERIFIED_PAID') {
                    executeFinalize(cachedActiveZlp.orderId);
                    return;
                }
                pendingHideModal = false;
                const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
                modal.show();
                renderQrModalWithData(cachedActiveZlp);
            });
        }

        if (resumeCancelBtn) {
            resumeCancelBtn.addEventListener('click', function () {
                if (cachedActiveZlp) cancelZaloPaySession(cachedActiveZlp.orderId);
            });
        }

        async function checkActiveZaloPayOnPageLoad(force) {
            if (!isLoggedIn) {
                setZlpActiveFlag(false);
                return;
            }
            if (!force && !hasZlpActiveFlag()) {
                return; // Không có giao dịch dang dở -> bỏ qua ngay, 0ms
            }
            try {
                const res = await fetch(EP.active);
                const data = await res.json();
                if (data.ok && data.hasActive) {
                    setZlpActiveFlag(true);
                    if (!isModalOpen) showResumeBar(data);
                } else {
                    cachedActiveZlp = null;
                    setZlpActiveFlag(false);
                    hideResumeBar();
                }
            } catch (e) {}
        }

        window.openXanhDiQrGateway = async function (payloadObj) {
            if (!modalEl || typeof bootstrap === 'undefined') {
                alert('Không thể mở cổng thanh toán ZaloPay. Vui lòng tải lại trang.');
                return;
            }
            stopTimers();
            stopBgResumeTimer();
            activeOrderId = null;
            activeStatus = 'NONE';
            isFinalizing = false;
            pendingHideModal = false;
            const serviceTag = document.getElementById('qrGwServiceTag');
            if (serviceTag) serviceTag.textContent = 'XanhDi Vietnam';
            document.getElementById('qrGwLoading').classList.remove('d-none');
            document.getElementById('qrGwReady').classList.add('d-none');
            const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
            modal.show();
            try {
                const cleanPayload = Object.assign({}, payloadObj);
                delete cleanPayload.gateway;
                const body = new URLSearchParams(cleanPayload);
                const res = await fetch(EP.create, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                    body: body.toString()
                });
                const data = await res.json();
                if (!data.ok) {
                    hideModalSafely();
                    alert(data.message || 'Không thể tạo mã QR ZaloPay.');
                    if (data.hasActivePending) {
                        setZlpActiveFlag(true);
                        checkActiveZaloPayOnPageLoad(true);
                    }
                    return;
                }
                renderQrModalWithData(data);
            } catch (err) {
                hideModalSafely();
                alert('Không thể kết nối cổng thanh toán ZaloPay.');
            }
        };

        checkActiveZaloPayOnPageLoad(false);
    })();
</script>

<!-- SCRIPT 4: ĐỊNH VỊ GPS & CHỌN KHU VỰC (CACHE LOCALSTORAGE, KHÔNG GỌI /current Ở MỌI TRANG) -->
<script>
    (function initXanhDiLocationGate() {
        const ctxPath = '${pageContext.request.contextPath}';
        const STORAGE_KEY = 'xanhdi_user_location_v1';
        const PROVINCES_CACHE_KEY = 'xanhdi_provinces_cache_v1';
        const SESSION_SYNC_KEY = 'xanhdi_loc_synced_v1';

        const modalEl = document.getElementById('xanhdiLocationModal');
        const gpsBtn = document.getElementById('xdAutoGpsBtn');
        const gpsStatus = document.getElementById('xdGpsStatus');
        const provListEl = document.getElementById('xdProvinceList');
        const badgeBtn = document.getElementById('xdLocationBadgeBtn');
        const badgeText = document.getElementById('xdLocationBadgeText');
        if (!modalEl) return;

        let provincesCache = loadCachedProvinces();
        let currentLoc = loadLocalLoc();
        let pendingTargetUrl = null;
        let loadingProvinces = false;

        function loadLocalLoc() {
            try {
                const raw = localStorage.getItem(STORAGE_KEY);
                return raw ? JSON.parse(raw) : null;
            } catch (e) { return null; }
        }

        function saveLocalLoc(loc) {
            currentLoc = loc;
            try {
                localStorage.setItem(STORAGE_KEY, JSON.stringify(loc));
                sessionStorage.setItem(SESSION_SYNC_KEY, '1');
            } catch (e) {}
            updateBadgeUI();
        }

        function loadCachedProvinces() {
            try {
                const raw = localStorage.getItem(PROVINCES_CACHE_KEY);
                if (!raw) return [];
                const parsed = JSON.parse(raw);
                // Cache danh sách tỉnh trong 24 giờ
                if (parsed && Array.isArray(parsed.list) && (Date.now() - parsed.ts) < 86400000) {
                    return parsed.list;
                }
            } catch (e) {}
            return [];
        }

        function saveCachedProvinces(list) {
            if (!Array.isArray(list) || !list.length) return;
            provincesCache = list;
            try {
                localStorage.setItem(PROVINCES_CACHE_KEY, JSON.stringify({ ts: Date.now(), list: list }));
            } catch (e) {}
        }

        function updateBadgeUI() {
            if (!badgeBtn || !badgeText) return;
            if (currentLoc && currentLoc.provinceName) {
                badgeText.textContent = currentLoc.provinceName;
                badgeBtn.classList.remove('d-none');
                badgeBtn.classList.add('d-inline-flex');
            }
        }

        async function syncLocationToServer(payload) {
            const body = new URLSearchParams();
            if (payload.provinceId) body.append('provinceId', String(payload.provinceId));
            if (payload.provinceName) body.append('provinceName', payload.provinceName);
            if (payload.address) body.append('address', payload.address);
            if (payload.lat != null) body.append('lat', String(payload.lat));
            if (payload.lng != null) body.append('lng', String(payload.lng));
            const res = await fetch(ctxPath + '/api/location/save', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: body.toString()
            });
            return await res.json();
        }

        async function ensureProvincesLoaded() {
            if (provincesCache.length > 0 || loadingProvinces) return;
            loadingProvinces = true;
            if (provListEl) {
                provListEl.innerHTML = '<div class="small text-secondary py-2"><span class="spinner-border spinner-border-sm me-1"></span>Đang tải danh sách khu vực...</div>';
            }
            try {
                const res = await fetch(ctxPath + '/api/location/current');
                const data = await res.json();
                if (data.ok && Array.isArray(data.provinces)) {
                    saveCachedProvinces(data.provinces);
                }
            } catch (e) {
            } finally {
                loadingProvinces = false;
                renderProvinces();
            }
        }

        function buildFilteredUrl(targetHref, loc) {
            try {
                const url = new URL(targetHref, window.location.origin);
                const path = url.pathname;
                if (path.endsWith('/cars') && !url.searchParams.get('provinceId') && loc.provinceId) {
                    url.searchParams.set('provinceId', String(loc.provinceId));
                } else if (path.endsWith('/ride/book') && !url.searchParams.get('province') && loc.provinceName) {
                    url.searchParams.set('province', loc.provinceName);
                }
                return url.toString();
            } catch (e) {
                return targetHref;
            }
        }

        function finishSelection(loc) {
            saveLocalLoc(loc);
            bootstrap.Modal.getOrCreateInstance(modalEl).hide();
            if (pendingTargetUrl) {
                const dest = buildFilteredUrl(pendingTargetUrl, loc);
                pendingTargetUrl = null;
                window.location.href = dest;
                return;
            }
            const p = window.location.pathname;
            if (p.endsWith('/cars')) {
                window.location.href = ctxPath + '/cars?provinceId=' + encodeURIComponent(loc.provinceId);
            } else if (p.endsWith('/ride/book')) {
                window.location.href = ctxPath + '/ride/book?province=' + encodeURIComponent(loc.provinceName);
            }
        }

        function renderProvinces() {
            if (!provListEl) return;
            if (!provincesCache.length) return;
            provListEl.innerHTML = '';
            provincesCache.forEach(function (p) {
                const btn = document.createElement('button');
                btn.type = 'button';
                const isSelected = currentLoc && Number(currentLoc.provinceId) === Number(p.id);
                btn.className = 'btn btn-sm rounded-pill px-3 ' + (isSelected ? 'btn-eco' : 'btn-outline-secondary');
                btn.textContent = p.name;
                btn.addEventListener('click', async function () {
                    btn.disabled = true;
                    try {
                        const data = await syncLocationToServer({ provinceId: p.id, provinceName: p.name });
                        if (data.ok) finishSelection(data);
                    } finally {
                        btn.disabled = false;
                    }
                });
                provListEl.appendChild(btn);
            });
        }

        function openLocationModal(targetUrl) {
            pendingTargetUrl = targetUrl || null;
            bootstrap.Modal.getOrCreateInstance(modalEl).show();
            if (provincesCache.length > 0) {
                renderProvinces();
            } else {
                ensureProvincesLoaded();
            }
        }

        if (badgeBtn) {
            badgeBtn.addEventListener('click', function () { openLocationModal(null); });
        }

        if (gpsBtn) {
            gpsBtn.addEventListener('click', function () {
                if (!navigator.geolocation) {
                    gpsStatus.className = 'small text-danger text-center mb-3';
                    gpsStatus.textContent = 'Trình duyệt không hỗ trợ GPS. Vui lòng chọn Tỉnh/Thành bên dưới.';
                    gpsStatus.classList.remove('d-none');
                    return;
                }
                gpsBtn.disabled = true;
                gpsStatus.className = 'small text-primary text-center mb-3';
                gpsStatus.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang lấy tọa độ GPS và xác định khu vực...';
                gpsStatus.classList.remove('d-none');
                navigator.geolocation.getCurrentPosition(async function (pos) {
                    const lat = pos.coords.latitude;
                    const lng = pos.coords.longitude;
                    try {
                        const nomRes = await fetch(
                            'https://nominatim.openstreetmap.org/reverse?format=jsonv2&accept-language=vi&lat='
                            + encodeURIComponent(lat) + '&lon=' + encodeURIComponent(lng)
                        );
                        const nom = await nomRes.json();
                        const addr = nom.address || {};
                        const provGuess = addr.city || addr.state || addr.province || addr.county || '';
                        const fullAddr = nom.display_name || provGuess;
                        const saved = await syncLocationToServer({
                            provinceName: provGuess,
                            address: fullAddr,
                            lat: lat,
                            lng: lng
                        });
                        if (saved.ok) {
                            gpsStatus.className = 'small text-success text-center mb-3 fw-semibold';
                            gpsStatus.textContent = 'Đã định vị: ' + saved.provinceName;
                            setTimeout(function () { finishSelection(saved); }, 300);
                        } else {
                            gpsStatus.className = 'small text-warning-emphasis text-center mb-3';
                            gpsStatus.textContent = saved.message || 'Vui lòng chọn tỉnh/thành gần bạn nhất bên dưới.';
                        }
                    } catch (e) {
                        gpsStatus.className = 'small text-danger text-center mb-3';
                        gpsStatus.textContent = 'Không thể tra cứu địa chỉ từ GPS. Vui lòng chọn Tỉnh/Thành bên dưới.';
                    } finally {
                        gpsBtn.disabled = false;
                    }
                }, function () {
                    gpsBtn.disabled = false;
                    gpsStatus.className = 'small text-warning-emphasis text-center mb-3';
                    gpsStatus.textContent = 'Bạn chưa cấp quyền vị trí. Vui lòng chọn Tỉnh/Thành bên dưới.';
                }, { enableHighAccuracy: true, timeout: 10000 });
            });
        }

        document.addEventListener('click', function (e) {
            const link = e.target.closest('a');
            if (!link) return;
            const href = link.getAttribute('href') || '';
            const isCarList = href.includes('/cars') && !href.includes('/car/detail');
            const isRideBook = href.includes('/ride/book');
            if (!isCarList && !isRideBook) return;
            if (!currentLoc || !currentLoc.provinceId) {
                e.preventDefault();
                e.stopImmediatePropagation();
                openLocationModal(link.href);
            }
        }, true);

        window.getXanhDiSavedLocation = function () { return currentLoc; };
        window.openXanhDiLocationModal = openLocationModal;

        // Khởi động siêu nhẹ: hiển thị ngay từ localStorage, KHÔNG gọi /api/location/current lặp lại mỗi lần chuyển trang
        (async function bootLocation() {
            if (currentLoc && currentLoc.provinceId) {
                updateBadgeUI();
                // Chỉ đồng bộ ngầm lên server session đúng 1 lần duy nhất mỗi phiên trình duyệt
                let synced = false;
                try { synced = sessionStorage.getItem(SESSION_SYNC_KEY) === '1'; } catch (e) {}
                if (!synced) {
                    try {
                        const res = await syncLocationToServer(currentLoc);
                        if (res && res.ok) saveLocalLoc(res);
                    } catch (e) {}
                }
                return;
            }

            // Chỉ gọi /api/location/current khi khách mới vào lần đầu (chưa có khu vực trong localStorage)
            try {
                const res = await fetch(ctxPath + '/api/location/current');
                const data = await res.json();
                if (data.ok) {
                    if (Array.isArray(data.provinces)) saveCachedProvinces(data.provinces);
                    if (data.hasLocation) {
                        saveLocalLoc({
                            provinceId: data.provinceId,
                            provinceName: data.provinceName,
                            address: data.address,
                            lat: data.lat,
                            lng: data.lng
                        });
                    } else {
                        const p = window.location.pathname;
                        const isHome = p === ctxPath + '/' || p === ctxPath + '/home' || p.endsWith('/home');
                        const isTargetList = p.endsWith('/cars') || p.endsWith('/ride/book');
                        if (isHome || isTargetList) {
                            setTimeout(function () { openLocationModal(null); }, 400);
                        }
                    }
                }
            } catch (e) {}
        })();
    })();
</script>

<!-- SCRIPT 5: CHAT AI & CSKH -->
<script>
    (function initXanhDiChat() {
        const ctxPath = '${pageContext.request.contextPath}';
        const STORAGE_KEY = 'xanhdi_active_ticket';
        const toggleBtn = document.getElementById('chatToggleBtn');
        const closeBtn = document.getElementById('chatCloseBtn');
        const switchAgentTopBtn = document.getElementById('switchAgentTopBtn');
        const endAgentChatBtn = document.getElementById('endAgentChatBtn');
        const chatBox = document.getElementById('chatBox');
        const messagesEl = document.getElementById('chatMessages');
        const quickRepliesEl = document.getElementById('chatQuickReplies');
        const chatForm = document.getElementById('chatForm');
        const chatInput = document.getElementById('chatInput');
        const headerTitle = document.getElementById('chatHeaderTitle');
        const headerStatus = document.getElementById('chatHeaderStatus');
        const headerAvatar = document.getElementById('chatHeaderAvatar');
        if (!toggleBtn || !chatBox) return;

        const currentUserName = chatBox.dataset.userName || 'Khách hàng';
        let mode = 'AI';
        let activeTicketCode = null;
        let ws = null;

        function escapeHtml(str) {
            return (str || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        }

        function toggleChat(forceOpen) {
            const isHidden = chatBox.classList.contains('d-none');
            const shouldOpen = (typeof forceOpen === 'boolean') ? forceOpen : isHidden;
            chatBox.classList.toggle('d-none', !shouldOpen);
            if (shouldOpen) chatInput.focus();
        }

        toggleBtn.addEventListener('click', function () { toggleChat(); });
        closeBtn.addEventListener('click', function () { toggleChat(false); });
        switchAgentTopBtn.addEventListener('click', function () {
            if (mode !== 'AGENT') connectToHumanAgent('Yêu cầu gặp CSKH.');
        });
        if (endAgentChatBtn) {
            endAgentChatBtn.addEventListener('click', function () { resetToAiMode(); });
        }

        function appendMessage(htmlText, sender) {
            const wrap = document.createElement('div');
            wrap.className = 'chat-msg ' + sender;
            const bubble = document.createElement('div');
            bubble.className = 'chat-bubble';
            bubble.innerHTML = htmlText;
            wrap.appendChild(bubble);
            messagesEl.appendChild(wrap);
            messagesEl.scrollTop = messagesEl.scrollHeight;
            return wrap;
        }

        function appendSystemNote(text) {
            const note = document.createElement('div');
            note.className = 'chat-system-note';
            note.textContent = text;
            messagesEl.appendChild(note);
            messagesEl.scrollTop = messagesEl.scrollHeight;
        }

        function renderServerMessage(m) {
            if (m.senderRole === 'SYSTEM') {
                appendSystemNote(m.message);
            } else if (m.senderRole === 'CUSTOMER') {
                appendMessage(escapeHtml(m.message), 'user');
            } else if (m.senderRole === 'SUPPORT') {
                appendMessage('<strong>' + escapeHtml(m.senderName) + ':</strong><br>' + escapeHtml(m.message), 'bot');
            }
        }

        function openWebSocket(ticketCode) {
            if (ws) {
                try { ws.close(); } catch (e) {}
            }
            const proto = window.location.protocol === 'https:' ? 'wss://' : 'ws://';
            const wsUrl = proto + window.location.host + ctxPath + '/ws/support/' + encodeURIComponent(ticketCode);
            ws = new WebSocket(wsUrl);
            ws.onmessage = function (event) {
                try {
                    const m = JSON.parse(event.data);
                    renderServerMessage(m);
                } catch (e) {}
            };
            ws.onclose = function () {
                if (mode === 'AGENT' && activeTicketCode === ticketCode) {
                    setTimeout(function () {
                        if (mode === 'AGENT' && activeTicketCode === ticketCode) {
                            openWebSocket(ticketCode);
                        }
                    }, 2500);
                }
            };
        }

        function enterAgentUi(ticketCode, staffName, staffCode) {
            mode = 'AGENT';
            activeTicketCode = ticketCode;
            localStorage.setItem(STORAGE_KEY, ticketCode);
            quickRepliesEl.classList.add('d-none');
            switchAgentTopBtn.classList.add('d-none');
            if (endAgentChatBtn) endAgentChatBtn.classList.remove('d-none');
            headerTitle.textContent = staffName + ' (' + staffCode + ')';
            headerStatus.textContent = 'CSKH • ' + ticketCode;
            headerAvatar.innerHTML = '<i class="ri-customer-service-2-fill"></i>';
        }

        function resetToAiMode() {
            mode = 'AI';
            activeTicketCode = null;
            localStorage.removeItem(STORAGE_KEY);
            if (ws) {
                try { ws.close(); } catch (e) {}
                ws = null;
            }
            quickRepliesEl.classList.remove('d-none');
            switchAgentTopBtn.classList.remove('d-none');
            if (endAgentChatBtn) endAgentChatBtn.classList.add('d-none');
            headerTitle.textContent = 'Trợ lý AI XanhDi';
            headerStatus.textContent = 'Trực tuyến 24/7';
            headerAvatar.innerHTML = '<i class="ri-robot-2-line"></i>';
            appendSystemNote('Đã chuyển lại Trợ lý AI.');
        }

        function restoreExistingSession() {
            const savedTicket = localStorage.getItem(STORAGE_KEY);
            if (!savedTicket) return;
            fetch(ctxPath + '/api/support/chat?ticketCode=' + encodeURIComponent(savedTicket) + '&afterId=0')
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (!data.ok || !data.staffCode || data.status === 'CLOSED' || data.status === 'RESOLVED') {
                        localStorage.removeItem(STORAGE_KEY);
                        return;
                    }
                    messagesEl.innerHTML = '';
                    enterAgentUi(savedTicket, data.staffName, data.staffCode);
                    (data.messages || []).forEach(renderServerMessage);
                    openWebSocket(savedTicket);
                })
                .catch(function () {});
        }

        function connectToHumanAgent(initialReason) {
            quickRepliesEl.classList.add('d-none');
            headerStatus.textContent = 'Đang kết nối CSKH...';
            appendSystemNote('Đang kết nối nhân viên CSKH...');
            const body = new URLSearchParams();
            body.append('action', 'connect');
            body.append('message', initialReason || 'Yêu cầu gặp CSKH');
            fetch(ctxPath + '/api/support/chat', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: body.toString()
            })
            .then(function (r) { return r.json(); })
            .then(function (data) {
                if (!data.ok) {
                    appendSystemNote('Không kết nối được CSKH. Vui lòng thử lại.');
                    return;
                }
                enterAgentUi(data.ticketCode, data.staffName, data.staffCode);
                fetch(ctxPath + '/api/support/chat?ticketCode=' + encodeURIComponent(data.ticketCode) + '&afterId=0')
                    .then(function (r) { return r.json(); })
                    .then(function (hist) {
                        if (hist.ok && hist.messages) {
                            hist.messages.forEach(renderServerMessage);
                        }
                        openWebSocket(data.ticketCode);
                    });
            })
            .catch(function () { appendSystemNote('Lỗi kết nối hệ thống hỗ trợ.'); });
        }

        function isGreetingMessage(rawText) {
            const cleaned = (rawText || '')
                .toLowerCase()
                .normalize('NFD')
                .replace(/[\u0300-\u036f]/g, '')
                .replace(/đ/g, 'd')
                .replace(/[^a-z0-9\s]/g, ' ')
                .replace(/([a-z])\1{2,}/g, '$1')
                .replace(/\s+/g, ' ')
                .trim();

            if (!cleaned) return false;

            const hasSpecificIntent = /(gia|thue|dat|xe|coc|ekyc|tai\s*xe|lich|hoa\s*don|huy|thu\s*tuc|gplx|cccd|uu\s*dai|giam)/.test(cleaned);
            if (cleaned.split(' ').length > 4 && hasSpecificIntent) {
                return false;
            }

            return /^(hi|hey|hello|helo|halo|yo|alo|hola|sup|xin\s*chao|chao(\s+(ad|bot|ban|xanhdi))?|ad\s*oi|bot\s*oi|good\s*(morning|afternoon|evening))(\s|$)/.test(cleaned);
        }

        function hasQuestionWordLa(rawText) {
            const normalized = (rawText || '')
                .toLowerCase()
                .replace(/[.,!?;:()"'“”‘’]/g, ' ')
                .replace(/\s+/g, ' ')
                .trim();
            return /(^|\s)là(\s|$)/.test(normalized);
        }

        function getAiReply(text) {
            const q = text.toLowerCase();
            if (q.includes('nhân viên') || q.includes('tổng đài') || q.includes('khiếu nại') || q.includes('sự cố') || q.includes('tai nạn')) {
                return { handoffNow: true };
            }
            if (isGreetingMessage(text)) {
                return {
                    text: 'Xin chào! Mình là <strong>Trợ lý AI XanhDi</strong>. Bạn đang cần <strong>thuê xe tự lái</strong>, <strong>đặt xe có tài xế</strong>, xem <strong>ưu đãi xe điện -15%</strong> hay kiểm tra <strong>thủ tục &amp; tiền cọc</strong>?',
                    showHandoffBtn: false
                };
            }
            if (q.includes('thủ tục') || q.includes('cccd') || q.includes('gplx') || q.includes('giấy tờ')) {
                return { text: '<strong>Thủ tục thuê xe:</strong><br>• CCCD &amp; GPLX hạng B1 trở lên.<br>• Cập nhật tại <em>Hồ sơ &amp; GPLX</em> để xác minh.' };
            }
            if (q.includes('điện') || q.includes('15%') || q.includes('giảm giá') || q.includes('ưu đãi')) {
                return { text: '<strong>Ưu đãi xe điện:</strong><br>• Giảm trực tiếp <strong>15%</strong> mọi dòng xe điện.<br>• Áp thêm Voucher khi thanh toán trực tuyến.' };
            }
            if (q.includes('tài xế') || q.includes('sân bay') || q.includes('liên tỉnh')) {
                return { text: '<strong>Đặt xe có tài xế:</strong><br>• Vào mục <em>Đặt xe có tài xế</em> để chọn tài xế và xem lịch trống thực tế.' };
            }
            if (q.includes('cọc') || q.includes('hủy') || q.includes('hoàn')) {
                return { text: '<strong>Cọc &amp; hoàn tiền:</strong><br>• Hủy trước khi chủ xe/tài xế duyệt được hoàn 100%.' };
            }
            if (hasQuestionWordLa(text)) {
                return {
                    text: 'Yêu cầu này cần kiểm tra thêm chi tiết. Bạn có muốn chuyển sang <strong>nhân viên CSKH</strong> để được hỗ trợ trực tiếp không?',
                    showHandoffBtn: true
                };
            }
            return {
                text: 'Nội dung này mình chưa giải đáp sâu được. Bạn muốn gặp <strong>nhân viên CSKH</strong> ngay không?',
                showHandoffBtn: true
            };
        }

        function handleUserMessage(rawText) {
            const text = rawText.trim();
            if (!text) return;
            if (text === '__CONNECT_AGENT__') {
                appendMessage('Tôi muốn gặp CSKH', 'user');
                connectToHumanAgent('Yêu cầu gặp CSKH');
                return;
            }
            if (mode === 'AGENT' && activeTicketCode) {
                if (ws && ws.readyState === WebSocket.OPEN) {
                    ws.send('CUSTOMER|||' + currentUserName + '|||' + text);
                } else {
                    appendSystemNote('Đang nối lại kết nối...');
                    openWebSocket(activeTicketCode);
                }
                return;
            }
            appendMessage(escapeHtml(text), 'user');
            setTimeout(function () {
                const reply = getAiReply(text);
                if (reply.handoffNow) {
                    connectToHumanAgent(text);
                    return;
                }
                const msgEl = appendMessage(reply.text, 'bot');
                if (reply.showHandoffBtn) {
                    const btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'btn btn-eco btn-sm mt-2 w-100';
                    btn.innerHTML = '<i class="ri-customer-service-2-line me-1"></i>Kết nối CSKH ngay';
                    btn.addEventListener('click', function () {
                        btn.disabled = true;
                        connectToHumanAgent(text);
                    });
                    msgEl.querySelector('.chat-bubble').appendChild(btn);
                    messagesEl.scrollTop = messagesEl.scrollHeight;
                }
            }, 300);
        }

        quickRepliesEl.querySelectorAll('.quick-chip').forEach(function (chip) {
            chip.addEventListener('click', function () { handleUserMessage(chip.dataset.q); });
        });

        chatForm.addEventListener('submit', function (e) {
            e.preventDefault();
            handleUserMessage(chatInput.value);
            chatInput.value = '';
        });

        restoreExistingSession();
    })();
</script>

<c:if test="${dbOffline}">
<script>
    (function lockFormsWhenDbOffline() {
        document.querySelectorAll('main form').forEach(function (form) {
            form.querySelectorAll('input, select, textarea, button').forEach(function (el) {
                el.disabled = true;
            });
            var retryBtn = document.createElement('button');
            retryBtn.type = 'button';
            retryBtn.className = 'btn btn-outline-danger w-100 mt-2';
            retryBtn.innerHTML = '<i class="ri-refresh-line me-1"></i>Thử kết nối lại';
            retryBtn.addEventListener('click', function () {
                window.location.reload();
            });
            form.appendChild(retryBtn);
        });
    })();
</script>
</c:if>
</body>
</html>