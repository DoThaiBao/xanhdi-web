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
        transition: opacity 0.18s ease;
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

<!-- 3. MODAL THANH TOÁN QR MOMO / ZALOPAY -->
<div class="modal fade" id="qrGatewayModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 430px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div id="qrGwHeader" class="modal-header border-0 text-white" style="background: linear-gradient(135deg, #a50064 0%, #d82d8b 100%);">
                <div class="d-flex align-items-center gap-2">
                    <i class="ri-qr-code-line fs-5"></i>
                    <div>
                        <h6 id="qrGwTitle" class="modal-title fw-bold mb-0">Thanh toán QR MoMo</h6>
                        <div id="qrGwServiceTag" class="opacity-75" style="font-size: 0.72rem;">XanhDi Vietnam</div>
                    </div>
                </div>
                <button type="button" class="btn-close btn-close-white" id="qrModalCloseBtn" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center p-4">
                <div id="qrGwLoading" class="py-4">
                    <div class="spinner-border text-primary mb-2"></div>
                    <div class="small text-secondary">Đang tạo mã QR...</div>
                </div>

                <div id="qrGwReady" class="d-none">
                    <div class="small text-secondary mb-1" id="qrGwDesc"></div>
                    <div id="qrGwAmount" class="fs-3 fw-bold mb-2" style="color: #a50064;">0đ</div>

                    <div id="qrImgWrap" class="d-inline-block p-2 bg-white border rounded-4 shadow-sm mb-2">
                        <img id="qrGwImg" src="" alt="Mã QR thanh toán" style="width: 210px; height: 210px;"
                             onerror="if(!this.dataset.fb){this.dataset.fb='1';this.src='https://quickchart.io/qr?size=210&text='+encodeURIComponent(this.dataset.raw||'XANHDI');}">
                    </div>

                    <div class="small text-secondary mb-3">
                        Mã GD: <strong id="qrGwCode"></strong> • Còn <strong id="qrGwTimer" class="text-danger">05:00</strong>
                    </div>

                    <div id="qrGwStatusBadge" class="alert alert-warning py-2 px-3 small rounded-3 mb-3">
                        <span class="spinner-border spinner-border-sm me-1"></span>
                        Đang chờ tự động xác nhận chuyển tiền...
                    </div>

                    <a id="qrGwPayUrlBtn" href="#" target="_blank" class="btn btn-outline-danger w-100 py-2 mb-2 fw-semibold" data-no-loader>
                        <i class="ri-external-link-line me-1"></i>Mở trang thanh toán QR
                    </a>

                    <!-- CHỈ HIỆN & MỞ KHÓA SAU KHI SERVER XÁC THỰC VERIFIED_PAID -->
                    <button type="button" id="momoFinalizeBtn" class="btn btn-eco w-100 py-2 fw-bold d-none" disabled>
                        <i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Lưu vào CSDL
                    </button>

                    <div id="qrGwHint" class="text-secondary mt-2" style="font-size: 0.74rem;">
                        Quét mã QR hoặc mở trang thanh toán trên môi trường thử nghiệm. Nút xác nhận sẽ tự động mở khóa sau khi hệ thống xác thực thành công.
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 4. WIDGET CHAT AI & CSKH -->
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

<!-- SCRIPT 1: LOADER -->
<script>
    (function initXanhDiLoader() {
        const DELAY_MS = 450;
        const overlay = document.getElementById('xanhdiLoaderOverlay');
        const textEl = document.getElementById('xanhdiLoaderText');
        if (!overlay) return;

        let isNavigating = false;

        window.showXanhDiLoader = function (msg) {
            if (textEl) textEl.textContent = msg || 'Đang xử lý...';
            overlay.classList.add('active');
        };

        window.hideXanhDiLoader = function () {
            isNavigating = false;
            overlay.classList.remove('active');
        };

        window.addEventListener('pageshow', function () {
            window.hideXanhDiLoader();
        });

        document.addEventListener('click', function (e) {
            const link = e.target.closest('a');
            if (!link) return;

            const href = link.getAttribute('href');
            if (!href || href.startsWith('#') || href.startsWith('javascript:')
                    || href.startsWith('mailto:') || href.startsWith('tel:')) return;
            if (link.target === '_blank' || link.hasAttribute('download')
                    || link.hasAttribute('data-bs-toggle') || link.hasAttribute('data-no-loader')) return;
            if (e.ctrlKey || e.metaKey || e.shiftKey || e.altKey || e.button !== 0) return;

            e.preventDefault();
            if (isNavigating) return;
            isNavigating = true;

            window.showXanhDiLoader(link.dataset.loadingText || 'Đang tải...');
            setTimeout(function () {
                window.location.href = link.href;
            }, DELAY_MS);
        });

        document.addEventListener('submit', function (e) {
            if (e.defaultPrevented) return;
            const form = e.target;
            if (!form || form.hasAttribute('data-no-loader')) return;
            if (form.dataset.confirmMsg && form.dataset.confirmed !== 'true') return;
            if (form.dataset.loaderDone === 'true') return;

            e.preventDefault();
            if (isNavigating) return;
            isNavigating = true;

            window.showXanhDiLoader(form.dataset.loadingText || 'Đang xử lý...');
            const submitBtn = form.querySelector('button[type="submit"], input[type="submit"]');
            if (submitBtn) submitBtn.disabled = true;

            setTimeout(function () {
                form.dataset.loaderDone = 'true';
                HTMLFormElement.prototype.submit.call(form);
            }, DELAY_MS);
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
            setTimeout(function () {
                form.dataset.loaderDone = 'true';
                HTMLFormElement.prototype.submit.call(form);
            }, 450);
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

<!-- SCRIPT 3: CỔNG THANH TOÁN QR MOMO & ZALOPAY -->
<script>
    (function initQrPaymentGateway() {
        const ctxPath = '${pageContext.request.contextPath}';
        let pollTimer = null;
        let countdownTimer = null;
        let activeOrderId = null;
        let activeGateway = 'MOMO';

        function stopTimers() {
            if (pollTimer) { clearInterval(pollTimer); pollTimer = null; }
            if (countdownTimer) { clearInterval(countdownTimer); countdownTimer = null; }
        }

        function getEndpoints(gw) {
            if (gw === 'ZALOPAY') {
                return {
                    create: ctxPath + '/api/zalopay/create',
                    status: ctxPath + '/api/zalopay/status',
                    finalize: ctxPath + '/api/zalopay/finalize'
                };
            }
            return {
                create: ctxPath + '/api/momo/create',
                status: ctxPath + '/api/momo/status',
                finalize: ctxPath + '/api/momo/finalize'
            };
        }

        const modalEl = document.getElementById('qrGatewayModal');
        const finalizeBtn = document.getElementById('momoFinalizeBtn');

        function applyVerifiedState(transId) {
            stopTimers();
            const qrImgWrap = document.getElementById('qrImgWrap');
            const payUrlBtn = document.getElementById('qrGwPayUrlBtn');
            const statusBadge = document.getElementById('qrGwStatusBadge');
            if (qrImgWrap) qrImgWrap.classList.add('d-none');
            if (payUrlBtn) payUrlBtn.classList.add('d-none');
            if (statusBadge) {
                statusBadge.className = 'alert alert-success py-2 px-3 small rounded-3 mb-3 fw-semibold';
                statusBadge.innerHTML = '<i class="ri-shield-check-fill me-1"></i>Đã xác nhận thanh toán thành công!'
                    + (transId ? '<br><span class="fw-normal">Mã GD: <strong>' + transId + '</strong></span>' : '');
            }
            if (finalizeBtn) {
                finalizeBtn.classList.remove('d-none');
                finalizeBtn.disabled = false;
            }
        }

        if (modalEl) {
            modalEl.addEventListener('hidden.bs.modal', function () {
                stopTimers();
                activeOrderId = null;
            });
        }

        if (finalizeBtn) {
            finalizeBtn.addEventListener('click', async function () {
                if (!activeOrderId || finalizeBtn.disabled) return;
                finalizeBtn.disabled = true;
                finalizeBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang hoàn tất...';

                const ep = getEndpoints(activeGateway);
                try {
                    const body = new URLSearchParams({ orderId: activeOrderId });
                    const res = await fetch(ep.finalize, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                        body: body.toString()
                    });
                    const data = await res.json();
                    if (data.ok) {
                        if (window.showXanhDiLoader) {
                            window.showXanhDiLoader('Hoàn tất thanh toán...');
                        }
                        setTimeout(function () {
                            window.location.href = data.redirectUrl || (ctxPath + '/wallet');
                        }, 600);
                    } else {
                        alert(data.message || 'Không thể hoàn tất giao dịch.');
                        finalizeBtn.disabled = false;
                        finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Lưu vào CSDL';
                    }
                } catch (err) {
                    alert('Lỗi kết nối, vui lòng thử lại.');
                    finalizeBtn.disabled = false;
                    finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Lưu vào CSDL';
                }
            });
        }

        window.openXanhDiQrGateway = async function (payloadObj) {
            if (!modalEl || typeof bootstrap === 'undefined') {
                alert('Không thể mở cổng thanh toán. Vui lòng tải lại trang.');
                return;
            }
            stopTimers();
            activeOrderId = null;

            const checkedOpt = document.querySelector('input[name="payOption"]:checked, input[name="paymentMethod"]:checked');
            const selectedVal = checkedOpt ? checkedOpt.value : '';
            const gw = ((payloadObj && payloadObj.gateway === 'ZALOPAY') || selectedVal === 'ZALOPAY') ? 'ZALOPAY' : 'MOMO';
            activeGateway = gw;
            const ep = getEndpoints(gw);

            const headerEl = document.getElementById('qrGwHeader');
            const titleEl = document.getElementById('qrGwTitle');
            const amountEl = document.getElementById('qrGwAmount');
            const payUrlBtn = document.getElementById('qrGwPayUrlBtn');

            if (gw === 'ZALOPAY') {
                headerEl.style.background = 'linear-gradient(135deg, #0068ff 0%, #00a8ff 100%)';
                titleEl.textContent = 'Thanh toán QR ZaloPay';
                amountEl.style.color = '#0068ff';
                payUrlBtn.className = 'btn btn-outline-primary w-100 py-2 mb-2 fw-semibold';
                payUrlBtn.innerHTML = '<i class="ri-external-link-line me-1"></i>Mở trang thanh toán ZaloPay';
            } else {
                headerEl.style.background = 'linear-gradient(135deg, #a50064 0%, #d82d8b 100%)';
                titleEl.textContent = 'Thanh toán QR MoMo';
                amountEl.style.color = '#a50064';
                payUrlBtn.className = 'btn btn-outline-danger w-100 py-2 mb-2 fw-semibold';
                payUrlBtn.innerHTML = '<i class="ri-external-link-line me-1"></i>Mở trang thanh toán MoMo';
            }

            const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
            const loadingBox = document.getElementById('qrGwLoading');
            const readyBox = document.getElementById('qrGwReady');
            const statusBadge = document.getElementById('qrGwStatusBadge');
            const qrImgWrap = document.getElementById('qrImgWrap');

            loadingBox.classList.remove('d-none');
            readyBox.classList.add('d-none');
            qrImgWrap.classList.remove('d-none');
            payUrlBtn.classList.remove('d-none');
            finalizeBtn.classList.add('d-none');
            finalizeBtn.disabled = true;
            finalizeBtn.innerHTML = '<i class="ri-checkbox-circle-line me-1"></i>Xác nhận thanh toán &amp; Lưu vào CSDL';

            statusBadge.className = 'alert alert-warning py-2 px-3 small rounded-3 mb-3';
            statusBadge.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang chờ tự động xác nhận chuyển tiền...';
            modal.show();

            try {
                const cleanPayload = Object.assign({}, payloadObj);
                delete cleanPayload.gateway;
                const body = new URLSearchParams(cleanPayload);
                const res = await fetch(ep.create, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                    body: body.toString()
                });
                const data = await res.json();
                if (!data.ok) {
                    modal.hide();
                    alert(data.message || 'Không thể tạo mã QR thanh toán.');
                    return;
                }

                activeOrderId = data.orderId;
                const serviceTag = document.getElementById('qrGwServiceTag');
                if (serviceTag) serviceTag.textContent = data.serviceLabel || 'XanhDi Vietnam';
                document.getElementById('qrGwDesc').textContent = data.orderInfo;
                amountEl.textContent = Number(data.amount).toLocaleString('vi-VN') + 'đ';
                const qrImgEl = document.getElementById('qrGwImg');
                qrImgEl.dataset.fb = '';
                qrImgEl.dataset.raw = data.payUrl || data.orderId || 'XANHDI';
                qrImgEl.src = data.qrImgUrl;
                document.getElementById('qrGwCode').textContent = data.orderId;
                payUrlBtn.href = data.payUrl || '#';
                if (!data.payUrl) payUrlBtn.classList.add('d-none');

                loadingBox.classList.add('d-none');
                readyBox.classList.remove('d-none');

                let remain = data.expiresIn || 300;
                const timerEl = document.getElementById('qrGwTimer');
                countdownTimer = setInterval(function () {
                    remain = Math.max(0, remain - 1);
                    const m = String(Math.floor(remain / 60)).padStart(2, '0');
                    const s = String(remain % 60).padStart(2, '0');
                    timerEl.textContent = m + ':' + s;
                }, 1000);

                pollTimer = setInterval(async function () {
                    if (!activeOrderId) return;
                    try {
                        const stRes = await fetch(ep.status + '?orderId=' + encodeURIComponent(activeOrderId));
                        const st = await stRes.json();

                        if (st.status === 'VERIFIED_PAID') {
                            applyVerifiedState(st.momoTransId || '');
                        } else if (st.status === 'COMPLETED') {
                            stopTimers();
                            window.location.href = st.redirectUrl || (ctxPath + '/wallet');
                        } else if (st.status === 'FAILED' || st.status === 'EXPIRED') {
                            stopTimers();
                            payUrlBtn.classList.add('d-none');
                            statusBadge.className = 'alert alert-danger py-2 px-3 small rounded-3 mb-3';
                            statusBadge.innerHTML = '<i class="ri-close-circle-fill me-1"></i>' + (st.message || 'Giao dịch đã hủy hoặc hết hạn.');
                        }
                    } catch (e) {}
                }, 3000);
            } catch (err) {
                modal.hide();
                alert('Không thể kết nối cổng thanh toán.');
            }
        };
    })();
</script>

<!-- SCRIPT 4: CHAT AI & CSKH -->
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
                headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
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

        function getAiReply(text) {
            const q = text.toLowerCase();
            if (q.includes('nhân viên') || q.includes('tổng đài') || q.includes('khiếu nại') || q.includes('sự cố') || q.includes('tai nạn')) {
                return { handoffNow: true };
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
            return {
                text: 'Câu hỏi này cần hỗ trợ chi tiết hơn. Bạn muốn gặp <strong>nhân viên CSKH</strong> ngay không?',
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
