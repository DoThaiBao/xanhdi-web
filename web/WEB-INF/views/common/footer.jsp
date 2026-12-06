<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="uFooter" value="${sessionScope.currentUser}" />
<c:set var="isStaffFooter" value="${uFooter != null && (uFooter.role == 'ADMIN' || uFooter.role == 'OPERATOR' || uFooter.role == 'SUPPORT')}" />

<c:choose>
    <c:when test="${isStaffFooter}">
        <footer class="border-top bg-white py-3 mt-auto text-center small text-secondary" style="border-color: var(--border-soft) !important;">
            © 2026 Hệ thống Quản trị Nội bộ XanhDi • Nhân viên: <strong><c:out value="${uFooter.fullName}" /> (<c:out value="${uFooter.staffCode}" />)</strong>
        </footer>
    </c:when>
    <c:otherwise>
        <footer class="border-top bg-white py-5 mt-5" style="border-color: var(--border-soft) !important;">
            <div class="container">
                <div class="row g-4">
                    <div class="col-md-5">
                        <div class="fw-bold fs-5 mb-2" style="color: var(--eco-dark);">
                            <i class="ri-flashlight-fill text-success me-1"></i>XanhDi
                        </div>
                        <p class="text-secondary small mb-0" style="max-width: 340px;">
                            Nền tảng thuê xe tự lái &amp; đặt xe có tài xế ưu tiên xe điện phủ sóng 63 tỉnh thành Việt Nam.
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
                        <h6 class="fw-bold small mb-3">Hỗ trợ khách hàng</h6>
                        <ul class="list-unstyled small d-grid gap-2 mb-0 text-secondary">
                            <li>Hotline 24/7: <strong class="text-dark">1900 8868</strong></li>
                            <li>Email: hotro@xanhdi.vn</li>
                            <li><a href="${pageContext.request.contextPath}/guide#insurance-dispute" class="text-secondary text-decoration-none">Thủ tục eKYC &amp; Chính sách bảo hiểm</a></li>
                        </ul>
                    </div>
                </div>
                <div class="border-top mt-4 pt-3 text-center small text-secondary" style="border-color: var(--border-soft) !important;">
                    © 2026 XanhDi Vietnam. All rights reserved.
                </div>
            </div>
        </footer>

        <!-- WIDGET CHAT AI & CSKH REALTIME (CHỈ HIỆN CHO KHÁCH / TÀI XẾ / CHỦ XE) -->
        <div class="xanhdi-chat-wrapper">
            <button type="button" id="chatToggleBtn" class="chat-fab" aria-label="Mở trợ lý hỗ trợ XanhDi">
                <i class="ri-robot-2-line fs-4" id="chatFabIcon"></i>
                <span class="chat-fab-badge">AI</span>
            </button>

            <div id="chatBox" class="chat-box d-none"
                 data-user-name="<c:out value='${not empty sessionScope.currentUser ? sessionScope.currentUser.fullName : "Khách hàng"}' />">
                <div class="chat-header">
                    <div class="d-flex align-items-center gap-2">
                        <div class="chat-avatar" id="chatHeaderAvatar"><i class="ri-robot-2-line"></i></div>
                        <div>
                            <div class="fw-bold small text-white" id="chatHeaderTitle">Trợ lý AI XanhDi</div>
                            <div class="d-flex align-items-center gap-1" style="font-size: 0.72rem; color: #C2F0DC;">
                                <span class="online-dot"></span>
                                <span id="chatHeaderStatus">Trả lời tức thì 24/7</span>
                            </div>
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-1">
                        <button type="button" id="switchAgentTopBtn" class="btn btn-sm text-white-50 p-1" title="Gặp nhân viên hỗ trợ">
                            <i class="ri-customer-service-2-line fs-5"></i>
                        </button>
                        <button type="button" id="endAgentChatBtn" class="btn btn-sm text-white-50 p-1 d-none" title="Rời phiên CSKH">
                            <i class="ri-logout-circle-r-line fs-5"></i>
                        </button>
                        <button type="button" id="chatCloseBtn" class="btn btn-sm text-white p-1" aria-label="Đóng chat">
                            <i class="ri-close-line fs-5"></i>
                        </button>
                    </div>
                </div>

                <div id="chatMessages" class="chat-messages">
                    <div class="chat-msg bot">
                        <div class="chat-bubble">
                            Xin chào! Mình là <strong>Trợ lý AI XanhDi</strong>. Bạn cần hỗ trợ thuê xe tự lái hay đặt xe có tài xế? Chọn nhanh bên dưới hoặc nhắn câu hỏi nhé!
                        </div>
                    </div>
                </div>

                <div id="chatQuickReplies" class="chat-quick-replies">
                    <button type="button" class="quick-chip" data-q="Thủ tục thuê xe tự lái cần gì?">📄 Thủ tục thuê xe</button>
                    <button type="button" class="quick-chip" data-q="Ưu đãi giảm 15% xe điện áp dụng thế nào?">⚡ Ưu đãi xe điện 15%</button>
                    <button type="button" class="quick-chip" data-q="Đặt xe có tài xế sân bay, liên tỉnh thế nào?">🧑‍✈️ Đặt xe có tài xế</button>
                    <button type="button" class="quick-chip" data-q="Chính sách cọc và hủy chuyến ra sao?">🛡️ Chính sách cọc &amp; hủy</button>
                    <button type="button" class="quick-chip chip-agent" data-q="__CONNECT_AGENT__">🎧 Gặp nhân viên hỗ trợ</button>
                </div>

                <form id="chatForm" class="chat-input-area">
                    <input type="text" id="chatInput" class="form-control form-control-sm border-0 shadow-none"
                           placeholder="Nhập câu hỏi của bạn..." autocomplete="off">
                    <button type="submit" id="chatSendBtn" class="btn btn-eco btn-sm px-3" aria-label="Gửi tin nhắn">
                        <i class="ri-send-plane-2-fill"></i>
                    </button>
                </form>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<!-- MODAL XÁC NHẬN DÙNG CHUNG CHO CẢ HỆ THỐNG -->
<div class="modal fade" id="globalConfirmModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 430px;">
        <div class="modal-content border-0 rounded-4 shadow-lg overflow-hidden">
            <div class="modal-body p-4 text-center">
                <div id="gcIconWrap" class="mx-auto mb-3 d-flex align-items-center justify-content-center rounded-circle"
                     style="width: 56px; height: 56px; background: #FEF3C7; color: #D97706;">
                    <i id="gcIcon" class="ri-alert-line fs-3"></i>
                </div>
                <h5 id="gcTitle" class="fw-bold mb-2" style="color: var(--eco-dark);">Xác nhận thao tác</h5>
                <p id="gcMessage" class="small text-secondary mb-4" style="line-height: 1.65;">
                    Bạn có chắc chắn muốn thực hiện thao tác này không?
                </p>
                <div class="d-flex gap-2 justify-content-center">
                    <button type="button" class="btn btn-eco-outline flex-fill" data-bs-dismiss="modal">Hủy bỏ</button>
                    <button type="button" id="gcConfirmBtn" class="btn btn-eco flex-fill">Đồng ý xác nhận</button>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    (function initGlobalConfirm() {
        let pendingForm = null;

        function openConfirm(form, e) {
            if (!form || !form.dataset || !form.dataset.confirmMsg) return true;
            if (form.dataset.confirmed === 'true') return true;
            if (e) e.preventDefault();

            const title = form.dataset.confirmTitle || 'Xác nhận thao tác';
            const msg = form.dataset.confirmMsg;
            const btnText = form.dataset.confirmBtn || 'Đồng ý xác nhận';
            const tone = form.dataset.confirmTone || 'eco';

            const modalEl = document.getElementById('globalConfirmModal');
            if (!modalEl || typeof bootstrap === 'undefined' || !bootstrap.Modal) {
                if (window.confirm(title + '\n\n' + msg)) {
                    form.dataset.confirmed = 'true';
                    HTMLFormElement.prototype.submit.call(form);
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
                HTMLFormElement.prototype.submit.call(formToSubmit);
            });
        }
    })();
</script>

<c:if test="${!isStaffFooter}">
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
        const chatSendBtn = document.getElementById('chatSendBtn');
        const headerTitle = document.getElementById('chatHeaderTitle');
        const headerStatus = document.getElementById('chatHeaderStatus');
        const headerAvatar = document.getElementById('chatHeaderAvatar');

        if (!toggleBtn || !chatBox) return;

        const currentUserName = chatBox.dataset.userName || 'Khách hàng';
        let mode = 'AI'; // AI, WAITING, AGENT
        let activeTicketCode = null;
        let ws = null;

        function escapeHtml(str) {
            return (str || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        }

        function setInputLocked(locked, placeholder) {
            chatInput.disabled = locked;
            if (chatSendBtn) chatSendBtn.disabled = locked;
            chatInput.placeholder = placeholder || 'Nhập câu hỏi của bạn...';
        }

        function toggleChat(forceOpen) {
            const isHidden = chatBox.classList.contains('d-none');
            const shouldOpen = (typeof forceOpen === 'boolean') ? forceOpen : isHidden;
            chatBox.classList.toggle('d-none', !shouldOpen);
            if (shouldOpen && !chatInput.disabled) chatInput.focus();
        }

        toggleBtn.addEventListener('click', () => toggleChat());
        closeBtn.addEventListener('click', () => toggleChat(false));
        switchAgentTopBtn.addEventListener('click', () => {
            if (mode === 'AI') connectToHumanAgent('Khách bấm nút kết nối nhân viên hỗ trợ.');
        });
        if (endAgentChatBtn) {
            endAgentChatBtn.addEventListener('click', () => resetToAiMode('Bạn đã rời phiên hỗ trợ và quay lại Trợ lý AI.'));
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

        function enterWaitingUi(ticketCode, queuePos) {
            mode = 'WAITING';
            activeTicketCode = ticketCode;
            localStorage.setItem(STORAGE_KEY, ticketCode);
            quickRepliesEl.classList.add('d-none');
            switchAgentTopBtn.classList.add('d-none');
            if (endAgentChatBtn) endAgentChatBtn.classList.remove('d-none');

            headerTitle.textContent = 'Đang chờ nhân viên CSKH';
            headerStatus.textContent = 'Hàng đợi #' + (queuePos || 1) + ' • ' + ticketCode;
            headerAvatar.innerHTML = '<i class="ri-hourglass-2-fill"></i>';
            setInputLocked(false, 'Bạn có thể nhắn trước vấn đề trong khi chờ...');
        }

        function enterAgentUi(ticketCode, staffName, staffCode) {
            mode = 'AGENT';
            activeTicketCode = ticketCode;
            localStorage.setItem(STORAGE_KEY, ticketCode);
            quickRepliesEl.classList.add('d-none');
            switchAgentTopBtn.classList.add('d-none');
            if (endAgentChatBtn) endAgentChatBtn.classList.remove('d-none');

            headerTitle.textContent = staffName + ' (' + staffCode + ')';
            headerStatus.textContent = 'CSKH Trực tuyến • ' + ticketCode;
            headerAvatar.innerHTML = '<i class="ri-customer-service-2-fill"></i>';
            setInputLocked(false, 'Nhắn tin trực tiếp cho ' + staffName + '...');
        }

        function handleSessionClosedByStaff(closeMsg) {
            mode = 'AI';
            activeTicketCode = null;
            localStorage.removeItem(STORAGE_KEY);
            if (ws) {
                try { ws.close(); } catch (e) {}
                ws = null;
            }
            appendSystemNote(closeMsg || 'Nhân viên CSKH đã kết thúc phiên hỗ trợ.');
            headerTitle.textContent = 'Phiên CSKH đã kết thúc';
            headerStatus.textContent = 'Đã đóng phiên';
            headerAvatar.innerHTML = '<i class="ri-checkbox-circle-line"></i>';
            setInputLocked(true, 'Phiên hỗ trợ đã kết thúc');
            if (endAgentChatBtn) endAgentChatBtn.classList.add('d-none');

            // Hiện nút cho khách quay lại Trợ lý AI hoặc tạo phiên mới nếu cần
            const msgEl = appendMessage('Phiên hỗ trợ với nhân viên đã khép lại. Bạn có thể bấm bên dưới nếu cần hỗ trợ thêm.', 'bot');
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'btn btn-eco btn-sm mt-2 w-100';
            btn.textContent = 'Quay lại Trợ lý AI XanhDi';
            btn.addEventListener('click', () => {
                btn.disabled = true;
                resetToAiMode('Đã sẵn sàng trò chuyện mới với Trợ lý AI XanhDi.');
            });
            msgEl.querySelector('.chat-bubble').appendChild(btn);
            messagesEl.scrollTop = messagesEl.scrollHeight;
        }

        function resetToAiMode(noteText) {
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
            headerStatus.textContent = 'Trả lời tức thì 24/7';
            headerAvatar.innerHTML = '<i class="ri-robot-2-line"></i>';
            setInputLocked(false, 'Nhập câu hỏi của bạn...');
            if (noteText) appendSystemNote(noteText);
        }

        function openWebSocket(ticketCode) {
            if (ws) {
                try { ws.close(); } catch (e) {}
            }
            const proto = window.location.protocol === 'https:' ? 'wss://' : 'ws://';
            ws = new WebSocket(proto + window.location.host + ctxPath + '/ws/support/' + encodeURIComponent(ticketCode));

            ws.onmessage = function (event) {
                try {
                    const data = JSON.parse(event.data);
                    // 1. Nhân viên CSKH kết thúc phiên -> Đóng ngay bên khách hàng
                    if (data.event === 'SESSION_CLOSED') {
                        handleSessionClosedByStaff(data.message);
                        return;
                    }
                    // 2. Nhân viên CSKH vừa chủ động nhận khách từ hàng đợi
                    if (data.event === 'STAFF_ASSIGNED') {
                        enterAgentUi(ticketCode, data.staffName, data.staffCode);
                        appendSystemNote(data.message);
                        return;
                    }
                    // 3. Tin nhắn realtime bình thường
                    if (data.senderRole) {
                        renderServerMessage(data);
                    }
                } catch (e) {}
            };

            ws.onclose = function () {
                if ((mode === 'AGENT' || mode === 'WAITING') && activeTicketCode === ticketCode) {
                    setTimeout(() => {
                        if ((mode === 'AGENT' || mode === 'WAITING') && activeTicketCode === ticketCode) {
                            openWebSocket(ticketCode);
                        }
                    }, 2500);
                }
            };
        }

        function restoreExistingSession() {
            const savedTicket = localStorage.getItem(STORAGE_KEY);
            if (!savedTicket) return;

            fetch(ctxPath + '/api/support/chat?ticketCode=' + encodeURIComponent(savedTicket) + '&afterId=0')
                .then(r => r.json())
                .then(data => {
                    if (!data.ok || data.status === 'CLOSED' || data.status === 'RESOLVED') {
                        localStorage.removeItem(STORAGE_KEY);
                        return;
                    }
                    messagesEl.innerHTML = '';
                    if (data.status === 'WAITING') {
                        enterWaitingUi(savedTicket, data.queuePos);
                    } else {
                        enterAgentUi(savedTicket, data.staffName, data.staffCode);
                    }
                    (data.messages || []).forEach(renderServerMessage);
                    openWebSocket(savedTicket);
                })
                .catch(() => {});
        }

        function connectToHumanAgent(initialReason) {
            quickRepliesEl.classList.add('d-none');
            headerStatus.textContent = 'Đang tìm nhân viên CSKH trực tuyến...';
            appendSystemNote('Hệ thống đang kiểm tra nhân viên CSKH đang hoạt động...');

            const body = new URLSearchParams();
            body.append('action', 'connect');
            body.append('message', initialReason || 'Yêu cầu gặp nhân viên hỗ trợ');

            fetch(ctxPath + '/api/support/chat', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8'},
                body: body.toString()
            })
            .then(r => r.json())
            .then(data => {
                if (!data.ok) {
                    appendSystemNote('Hiện không kết nối được máy chủ CSKH. Vui lòng thử lại.');
                    return;
                }
                if (data.status === 'WAITING') {
                    enterWaitingUi(data.ticketCode, data.queuePos);
                } else {
                    enterAgentUi(data.ticketCode, data.staffName, data.staffCode);
                }

                fetch(ctxPath + '/api/support/chat?ticketCode=' + encodeURIComponent(data.ticketCode) + '&afterId=0')
                    .then(r => r.json())
                    .then(hist => {
                        if (hist.ok && hist.messages) hist.messages.forEach(renderServerMessage);
                        openWebSocket(data.ticketCode);
                    });
            })
            .catch(() => appendSystemNote('Lỗi kết nối tới hệ thống hỗ trợ.'));
        }

        function getAiReply(text) {
            const q = text.toLowerCase();
            if (q.includes('nhân viên') || q.includes('tổng đài') || q.includes('khiếu nại') || q.includes('sự cố') || q.includes('tai nạn')) {
                return { handoffNow: true };
            }
            if (q.includes('thủ tục') || q.includes('cccd') || q.includes('gplx') || q.includes('giấy tờ')) {
                return { text: '<strong>Thủ tục thuê xe tự lái:</strong><br>• CCCD gắn chip &amp; GPLX hạng B1 trở lên.<br>• Cập nhật GPLX tại mục <em>Hồ sơ &amp; GPLX</em> để Vận hành xác minh.' };
            }
            if (q.includes('điện') || q.includes('15%') || q.includes('giảm giá') || q.includes('ưu đãi')) {
                return { text: '<strong>Ưu đãi xe điện EV:</strong><br>• Giảm trực tiếp <strong>15%</strong> giá thuê cho mọi dòng xe điện.<br>• Áp thêm Voucher Ví XanhDi hoặc VietQR khi thanh toán.' };
            }
            if (q.includes('tài xế') || q.includes('sân bay') || q.includes('liên tỉnh')) {
                return { text: '<strong>Đặt xe có tài xế:</strong><br>• Chọn mục <em>Đặt xe có tài xế</em> để chọn tài xế đích danh và kiểm tra lịch rảnh thực tế.' };
            }
            if (q.includes('cọc') || q.includes('hủy') || q.includes('hoàn')) {
                return { text: '<strong>Chính sách cọc &amp; hoàn tiền:</strong><br>• Hủy trước khi chủ xe/tài xế duyệt được hoàn 100% về Ví XanhDi hoặc Ngân hàng.' };
            }
            return {
                text: 'Câu hỏi này cần kiểm tra chi tiết. Bạn có muốn mình <strong>kết nối nhân viên CSKH</strong> ngay bây giờ không?',
                showHandoffBtn: true
            };
        }

        function handleUserMessage(rawText) {
            const text = rawText.trim();
            if (!text) return;

            if (text === '__CONNECT_AGENT__') {
                appendMessage('Tôi muốn gặp nhân viên hỗ trợ', 'user');
                connectToHumanAgent('Khách bấm chọn Gặp nhân viên hỗ trợ');
                return;
            }

            if ((mode === 'AGENT' || mode === 'WAITING') && activeTicketCode) {
                if (ws && ws.readyState === WebSocket.OPEN) {
                    ws.send('CUSTOMER|||' + currentUserName + '|||' + text);
                } else {
                    appendSystemNote('Đang nối lại đường truyền, vui lòng gửi lại sau 1 giây...');
                    openWebSocket(activeTicketCode);
                }
                return;
            }

            appendMessage(escapeHtml(text), 'user');
            setTimeout(() => {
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
                    btn.innerHTML = '<i class="ri-customer-service-2-line me-1"></i>Kết nối nhân viên hỗ trợ ngay';
                    btn.addEventListener('click', () => {
                        btn.disabled = true;
                        connectToHumanAgent(text);
                    });
                    msgEl.querySelector('.chat-bubble').appendChild(btn);
                    messagesEl.scrollTop = messagesEl.scrollHeight;
                }
            }, 300);
        }

        quickRepliesEl.querySelectorAll('.quick-chip').forEach(chip => {
            chip.addEventListener('click', () => handleUserMessage(chip.dataset.q));
        });

        chatForm.addEventListener('submit', (e) => {
            e.preventDefault();
            handleUserMessage(chatInput.value);
            chatInput.value = '';
        });

        restoreExistingSession();
    })();
</script>
</c:if>
</body>
</html>