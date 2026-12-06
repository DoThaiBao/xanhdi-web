<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Chính sách, Điều khoản & Ưu đãi Xe điện - XanhDi" scope="request" />

<jsp:include page="/WEB-INF/views/common/header.jsp" />

<main class="container py-4 py-lg-5 flex-grow-1">
    <!-- 1. BANNER ĐẦU TRANG CHÍNH SÁCH -->
    <section class="policy-hero p-4 p-lg-5 mb-4">
        <div class="row align-items-center g-4">
            <div class="col-lg-8">
                <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
                    <span class="eco-pill"><i class="ri-scales-3-line text-success"></i> Tuân thủ Pháp luật Việt Nam</span>
                    <span class="badge bg-white text-secondary border px-3 py-2 rounded-pill">
                        Phiên bản <c:out value="${policyVersion}" /> • Hiệu lực từ <c:out value="${effectiveDate}" />
                    </span>
                </div>
                <h1 class="fw-bold mb-2" style="color: var(--eco-dark); font-size: clamp(1.75rem, 3.2vw, 2.4rem);">
                    Trung tâm Chính sách &amp; Điều khoản XanhDi
                </h1>
                <p class="text-secondary mb-0" style="max-width: 680px; line-height: 1.65;">
                    Toàn bộ điều khoản bắt buộc, chính sách bảo mật dữ liệu eKYC và quy định khuyến mãi thuê/đặt xe điện được công bố công khai, minh bạch giá cước ngay từ đầu và tuân thủ đầy đủ quy định pháp luật hiện hành.
                </p>
            </div>
            <div class="col-lg-4">
                <div class="bg-white p-3 rounded-4 border" style="border-color: var(--border-soft) !important;">
                    <label for="policySearch" class="small fw-bold text-uppercase text-secondary mb-2 d-block">
                        Tra cứu nhanh điều khoản
                    </label>
                    <div class="input-group input-group-sm mb-2">
                        <span class="input-group-text bg-light border-end-0"><i class="ri-search-line"></i></span>
                        <input type="text" id="policySearch" class="form-control border-start-0 shadow-none"
                               placeholder="VD: phạt nguội, 15%, cọc, eKYC...">
                    </div>
                    <div class="d-flex justify-content-between align-items-center">
                        <span id="searchCount" class="small text-secondary">6 mục chính sách</span>
                        <button type="button" class="btn btn-eco-outline btn-sm py-1 px-2" onclick="window.print()">
                            <i class="ri-printer-line me-1"></i>In / Lưu PDF
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <div class="row g-4">
        <!-- CỘT TRÁI: MỤC LỤC BÁM DÍNH (STICKY) -->
        <aside class="col-lg-3 d-print-none">
            <div class="policy-sidebar sticky-top" style="top: 88px;">
                <div class="small fw-bold text-uppercase text-secondary mb-2 px-2">Nội dung chính sách</div>
                <nav class="nav flex-column gap-1" id="policyNav">
                    <a class="policy-nav-link active" href="#legal-basis">
                        <i class="ri-government-line"></i> 1. Căn cứ pháp lý
                    </a>
                    <a class="policy-nav-link" href="#mandatory-terms">
                        <i class="ri-file-list-3-line"></i> 2. Điều khoản bắt buộc
                    </a>
                    <a class="policy-nav-link" href="#deposit-cancel">
                        <i class="ri-refund-2-line"></i> 3. Cọc, Hủy &amp; Phạt nguội
                    </a>
                    <a class="policy-nav-link" href="#ev-promotions">
                        <i class="ri-flashlight-line"></i> 4. Khuyến mãi Xe điện (EV)
                    </a>
                    <a class="policy-nav-link" href="#privacy-ekyc">
                        <i class="ri-shield-keyhole-line"></i> 5. Bảo mật &amp; Dữ liệu eKYC
                    </a>
                    <a class="policy-nav-link" href="#insurance-dispute">
                        <i class="ri-hand-heart-line"></i> 6. Bảo hiểm &amp; Khiếu nại
                    </a>
                </nav>

                <div class="mt-3 p-3 rounded-4" style="background: var(--eco-mint); border: 1px solid #C2F0DC;">
                    <div class="fw-bold small mb-1" style="color: var(--eco-dark);">Cần giải đáp điều khoản?</div>
                    <p class="small text-secondary mb-2" style="font-size: 0.78rem;">
                        Trợ lý AI và bộ phận Pháp chế - CSKH hỗ trợ giải thích trực tiếp 24/7.
                    </p>
                    <button type="button" class="btn btn-eco btn-sm w-100"
                            onclick="document.getElementById('chatToggleBtn').click()">
                        <i class="ri-chat-smile-3-line me-1"></i>Hỏi Trợ lý XanhDi
                    </button>
                </div>
            </div>
        </aside>

        <!-- CỘT PHẢI: CHI TIẾT 6 NHÓM CHÍNH SÁCH -->
        <div class="col-lg-9 d-grid gap-4">

            <!-- MỤC 1: CĂN CỨ PHÁP LÝ -->
            <section id="legal-basis" class="policy-card">
                <div class="policy-card-head">
                    <span class="policy-step">01</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Căn cứ pháp lý &amp; Phạm vi áp dụng</h2>
                        <div class="small text-secondary">Nền tảng pháp lý điều chỉnh mọi giao dịch trên hệ thống XanhDi</div>
                    </div>
                </div>
                <p class="small text-secondary mb-3" style="line-height: 1.7;">
                    Khi đăng ký tài khoản, xác thực OTP hoặc thực hiện giao dịch thuê/đặt xe trên XanhDi, Người dùng (Khách thuê, Chủ xe, Tài xế) xác nhận đã đọc, hiểu và đồng ý chịu sự điều chỉnh của chính sách này cùng các văn bản pháp luật Việt Nam hiện hành:
                </p>
                <div class="row g-2 small">
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Bộ luật Dân sự 2015:</strong> Hợp đồng thuê tài sản (Điều 472–482) và Hợp đồng vận chuyển hành khách (Điều 522–529).
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Luật TTATGT Đường bộ 2024 &amp; NĐ 168/2024/NĐ-CP:</strong> Điều kiện người lái, giấy tờ xe, xử phạt vi phạm hành chính và trừ điểm GPLX.
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Luật Giao dịch điện tử 2023:</strong> Công nhận giá trị pháp lý của hợp đồng điện tử, xác thực OTP và biên bản giao nhận xe điện tử.
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Luật Bảo vệ dữ liệu cá nhân &amp; NĐ 13/2023/NĐ-CP:</strong> Thu thập, mã hóa, lưu trữ và bảo vệ thông tin eKYC, CCCD, GPLX.
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Luật Bảo vệ quyền lợi người tiêu dùng 2023:</strong> Niêm yết giá minh bạch, 0% phí ẩn và cơ chế tiếp nhận khiếu nại công khai.
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="legal-chip">
                            <strong>Luật Thương mại &amp; NĐ 81/2018/NĐ-CP (sửa đổi NĐ 128/2024):</strong> Công bố trung thực hạn mức, thời hạn và điều kiện chương trình khuyến mãi.
                        </div>
                    </div>
                </div>
            </section>

            <!-- MỤC 2: ĐIỀU KHOẢN SỬ DỤNG BẮT BUỘC -->
            <section id="mandatory-terms" class="policy-card">
                <div class="policy-card-head">
                    <span class="policy-step">02</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Điều khoản sử dụng bắt buộc</h2>
                        <div class="small text-secondary">Quyền và nghĩa vụ bắt buộc của các bên tham gia giao dịch</div>
                    </div>
                </div>

                <div class="row g-3 mb-3">
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold text-success mb-2">
                                <i class="ri-key-2-line me-1"></i>A. Đối với dịch vụ Thuê xe tự lái
                            </h3>
                            <ul class="policy-list mb-0">
                                <li><strong>Điều kiện người thuê:</strong> Đủ 21 tuổi trở lên, có CCCD gắn chip (hoặc VNeID định danh mức độ 2) và GPLX ô tô còn hiệu lực phù hợp hạng xe thuê.</li>
                                <li><strong>Nghiêm cấm tuyệt đối:</strong> Cầm cố, thế chấp, cho thuê lại xe; chở hàng cấm, chất dễ cháy nổ; điều khiển xe khi trong máu hoặc hơi thở có nồng độ cồn hoặc chất kích thích.</li>
                                <li><strong>Biên bản giao nhận điện tử:</strong> Hai bên bắt buộc chụp ảnh tình trạng ngoại thất, nội thất, số ODO và mức pin/nhiên liệu ngay trên hệ thống trước và sau chuyến đi.</li>
                                <li><strong>Trách nhiệm Chủ xe:</strong> Giao đúng xe đã đăng ký, còn hạn đăng kiểm, có đủ giấy chứng nhận bảo hiểm bắt buộc TNDS và đảm bảo an toàn kỹ thuật.</li>
                            </ul>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold text-success mb-2">
                                <i class="ri-taxi-wifi-line me-1"></i>B. Đối với dịch vụ Đặt xe có tài xế
                            </h3>
                            <ul class="policy-list mb-0">
                                <li><strong>Điều kiện Đối tác Tài xế:</strong> Đã qua quy trình xét duyệt hồ sơ của đội ngũ XanhDi (CCCD, GPLX hạng B2/B kinh doanh trở lên, lý lịch rõ ràng) trước khi được mở quyền nhận chuyến.</li>
                                <li><strong>Minh bạch cước phí:</strong> Giá trọn gói hiển thị trước khi khách bấm xác nhận đã bao gồm thuế GTGT (VAT). Các chi phí phát sinh theo lộ trình thực tế (phí cầu đường BOT, bến bãi sân bay, chờ thêm giờ) được ghi chú công khai trên màn hình báo giá.</li>
                                <li><strong>An toàn hành trình:</strong> Hành khách và tài xế tuân thủ thắt dây an toàn, không chở quá số người quy định và tôn trọng lộ trình đã thống nhất.</li>
                            </ul>
                        </div>
                    </div>
                </div>

                <div class="alert mb-0 small rounded-3 d-flex gap-2 align-items-start" style="background: #f8fafc; border: 1px solid var(--border-soft);">
                    <i class="ri-information-line text-success fs-5"></i>
                    <div>
                        <strong>Vai trò của XanhDi:</strong> XanhDi là nền tảng công nghệ trung gian kết nối, xác thực eKYC, lưu trữ biên bản điện tử và bảo vệ thanh toán giữa Khách hàng với Chủ xe / Đối tác Tài xế. Mọi tài khoản đối tác chưa được phê duyệt (`PENDING_APPROVAL`) đều bị khóa chức năng giao dịch công khai để bảo đảm an toàn cho khách hàng.
                    </div>
                </div>
            </section>

            <!-- MỤC 3: CỌC, HỦY CHUYẾN & PHẠT NGUỘI -->
            <section id="deposit-cancel" class="policy-card">
                <div class="policy-card-head">
                    <span class="policy-step">03</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Chính sách Cọc, Hủy chuyến &amp; Xử lý Phạt nguội</h2>
                        <div class="small text-secondary">Áp dụng thống nhất toàn quốc — hoàn tiền đúng hạn, không phí ẩn</div>
                    </div>
                </div>

                <div class="table-responsive mb-3">
                    <table class="table table-bordered align-middle small mb-0 policy-table">
                        <thead>
                            <tr>
                                <th>Thời điểm hủy chuyến</th>
                                <th>Khách thuê hủy</th>
                                <th>Chủ xe / Tài xế hủy đột xuất</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td class="fw-semibold">Trong vòng 1 giờ sau khi đặt cọc</td>
                                <td><span class="badge bg-success-subtle text-success">Hoàn 100% cọc</span></td>
                                <td>Hoàn 100% cọc cho khách</td>
                            </tr>
                            <tr>
                                <td class="fw-semibold">Trước giờ nhận xe / đón khách &ge; 24 giờ</td>
                                <td><span class="badge bg-success-subtle text-success">Hoàn 100% cọc</span></td>
                                <td>Hoàn 100% + hỗ trợ đổi xe tương đương miễn phí</td>
                            </tr>
                            <tr>
                                <td class="fw-semibold">Từ 6 giờ đến dưới 24 giờ trước giờ khởi hành</td>
                                <td>Hoàn 70% tiền cọc (phí giữ lịch 30%)</td>
                                <td>Hoàn 100% + đền bù voucher 15% giá trị chuyến</td>
                            </tr>
                            <tr>
                                <td class="fw-semibold">Dưới 6 giờ hoặc không đến nhận xe</td>
                                <td>Không hoàn tiền cọc giữ xe</td>
                                <td>Hoàn 100% + phạt tài khoản đối tác theo quy chế</td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div class="sub-box">
                    <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">
                        <i class="ri-camera-lens-line text-success me-1"></i>Cơ chế minh bạch xử lý Phạt nguội (theo NĐ 168/2024/NĐ-CP)
                    </h3>
                    <ul class="policy-list mb-0">
                        <li>Khách thuê tự lái chịu hoàn toàn trách nhiệm dân sự và hành chính đối với các lỗi vi phạm giao thông phát sinh <strong>trong khung thời gian giữa lúc nhận xe và trả xe</strong> được ghi nhận trên biên bản giao nhận điện tử.</li>
                        <li>Khi có thông báo phạt nguội từ Cục CSGT (tra cứu công khai tại <code>csgt.vn</code>), Chủ xe phải cung cấp đầy đủ bằng chứng hình ảnh, thời gian và quyết định xử phạt cho XanhDi đối chiếu.</li>
                        <li>Trong vòng <strong>05 ngày làm việc</strong> kể từ khi nhận thông báo hợp lệ, Khách thuê phối hợp nộp phạt trực tiếp trên Cổng Dịch vụ công Quốc gia hoặc hoàn trả đúng số tiền ghi trên biên lai kho bạc (XanhDi nghiêm cấm thu thêm phí chênh lệch).</li>
                    </ul>
                </div>
            </section>

            <!-- MỤC 4: CHÍNH SÁCH KHUYẾN MÃI XE ĐIỆN (EV) -->
            <section id="ev-promotions" class="policy-card ev-promo-card">
                <div class="policy-card-head">
                    <span class="policy-step bg-success text-white">04</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Chính sách Khuyến mãi Thuê xe điện &amp; Đặt xe điện (EV)</h2>
                        <div class="small text-secondary">Ưu đãi hành trình xanh — công khai điều kiện theo NĐ 81/2018/NĐ-CP</div>
                    </div>
                </div>

                <div class="row g-3 mb-3">
                    <!-- CỘT 1: THUÊ XE ĐIỆN TỰ LÁI -->
                    <div class="col-md-6">
                        <div class="ev-box h-100">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="badge bg-success px-2 py-1 rounded-pill"><i class="ri-flashlight-fill me-1"></i>Thuê xe điện tự lái</span>
                                <strong class="text-success fs-5">Giảm 15%</strong>
                            </div>
                            <ul class="policy-list mb-0">
                                <li><strong>Phạm vi áp dụng:</strong> Mọi dòng ô tô điện thuần (EV như VinFast VF 3, VF 5, VF e34, VF 6, VF 7, VF 8, VF 9...) hiển thị nhãn <em>Xe điện -15%</em> trên toàn quốc.</li>
                                <li><strong>Cách tính minh bạch:</strong> Giảm trực tiếp <strong>15% trên giá thuê ngày niêm yết</strong> (tối đa 500.000đ/đơn cho chuyến 1–2 ngày; tối đa 1.500.000đ/đơn cho chuyến từ 3 ngày trở lên).</li>
                                <li><strong>Quy định pin &amp; sạc minh bạch:</strong> Chủ xe giao xe với mức pin <strong>&ge; 85%</strong>. Khách trả xe ở mức pin <strong>&ge; 20%</strong>; nếu thấp hơn mức giao ban đầu, phần chênh lệch điện năng được quy đổi đúng theo <strong>đơn giá trạm sạc công khai</strong> (VD: 3.858đ/kWh), không thu phụ phí ẩn.</li>
                                <li><strong>Ưu đãi đi kèm:</strong> Miễn phí dẫn đường trạm sạc toàn quốc và hỗ trợ kỹ thuật pin 24/7.</li>
                            </ul>
                        </div>
                    </div>

                    <!-- CỘT 2: ĐẶT XE ĐIỆN CÓ TÀI XẾ -->
                    <div class="col-md-6">
                        <div class="ev-box h-100">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="badge text-white px-2 py-1 rounded-pill" style="background: var(--eco-dark);"><i class="ri-taxi-wifi-line me-1"></i>Đặt xe điện có tài xế</span>
                                <strong class="text-success fs-5">Giảm 10% – 15%</strong>
                            </div>
                            <ul class="policy-list mb-0">
                                <li><strong>Chuyến một chiều (nội thành / sân bay):</strong> Giảm trực tiếp <strong>10% giá cước</strong> (tối đa 150.000đ/chuyến) khi chọn hạng xe điện.</li>
                                <li><strong>Chuyến khứ hồi / liên tỉnh:</strong> Giảm <strong>15% tổng giá cước</strong> (tối đa 400.000đ/chuyến) khi đặt trước tối thiểu 4 giờ.</li>
                                <li><strong>Khách hàng mới lần đầu đặt xe điện:</strong> Tặng thêm mã giảm <strong>50.000đ</strong> cho chuyến đầu tiên sau khi xác thực OTP thành công.</li>
                                <li><strong>Cam kết 0% tăng giá giờ cao điểm ảo:</strong> Giá chốt cố định theo quãng đường hiển thị trên hệ thống trước khi khách bấm xác nhận, không nhân hệ số bất hợp lý khi trời mưa hay lễ Tết ngoài bảng phụ thu đã niêm yết công khai.</li>
                            </ul>
                        </div>
                    </div>
                </div>

                <!-- NGUYÊN TẮC MINH BẠCH KHUYẾN MÃI ĐÚNG LUẬT -->
                <div class="sub-box">
                    <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">
                        <i class="ri-checkbox-multiple-line text-success me-1"></i>Nguyên tắc minh bạch khuyến mãi theo Luật Thương mại Việt Nam
                    </h3>
                    <div class="row g-2 small text-secondary">
                        <div class="col-md-4"><strong>1. Không giảm giá ảo:</strong> Giá gốc niêm yết là giá giao dịch thực tế ổn định, không tự ý nâng giá trước khi áp dụng ưu đãi 15%.</div>
                        <div class="col-md-4"><strong>2. Trần khuyến mãi hợp pháp:</strong> Tổng mức giảm giá cộng dồn (nếu có nhiều ưu đãi) tuân thủ hạn mức tối đa <strong>50%</strong> theo Nghị định 81/2018/NĐ-CP.</div>
                        <div class="col-md-4"><strong>3. Không quy đổi tiền mặt:</strong> Mã khuyến mãi chỉ áp dụng khấu trừ trực tiếp vào đơn hàng hợp lệ trên XanhDi; nếu hủy đơn hợp lệ trước 24h, mã còn hạn sẽ được hoàn lại ví ưu đãi.</div>
                    </div>
                </div>
            </section>

            <!-- MỤC 5: CHÍNH SÁCH BẢO MẬT & DỮ LIỆU CÁ NHÂN -->
            <section id="privacy-ekyc" class="policy-card">
                <div class="policy-card-head">
                    <span class="policy-step">05</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Chính sách Bảo mật &amp; Bảo vệ Dữ liệu cá nhân (eKYC)</h2>
                        <div class="small text-secondary">Tuân thủ Nghị định 13/2023/NĐ-CP &amp; Luật Bảo vệ dữ liệu cá nhân</div>
                    </div>
                </div>

                <div class="row g-3 small mb-3">
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">Dữ liệu thu thập &amp; Mục đích</h3>
                            <ul class="policy-list mb-0">
                                <li><strong>Thông tin định danh (eKYC):</strong> Họ tên, Số điện thoại (xác thực OTP), Số CCCD 12 số, Số &amp; Hạng GPLX — chỉ dùng để xác minh tư cách lái xe hợp pháp và lập hợp đồng điện tử.</li>
                                <li><strong>Thông tin giao dịch &amp; lịch trình:</strong> Điểm đón/trả, thời gian thuê, ảnh biên bản giao nhận xe — phục vụ điều phối chuyến đi, bảo hiểm và đối chiếu tranh chấp.</li>
                                <li><strong>Cam kết không mua bán dữ liệu:</strong> XanhDi tuyệt đối không bán, cho thuê hoặc chia sẻ dữ liệu cá nhân cho bên thứ ba vì mục đích quảng cáo trái phép.</li>
                            </ul>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">Biện pháp bảo vệ &amp; Quyền của bạn</h3>
                            <ul class="policy-list mb-0">
                                <li><strong>Kỹ thuật bảo mật:</strong> Mật khẩu băm một chiều chuẩn SHA-256 kèm salt, phiên xác thực OTP có giới hạn số lần thử (tối đa 5 lần) và thời gian hết hạn 2 phút; kết nối truyền tải mã hóa HTTPS/TLS.</li>
                                <li><strong>Quyền của Chủ thể dữ liệu:</strong> Bạn có quyền được biết, truy cập, chỉnh sửa thông tin, rút lại sự đồng ý hoặc yêu cầu xóa dữ liệu cá nhân bất cứ lúc nào (trừ dữ liệu bắt buộc lưu trữ theo luật kế toán/thuế hoặc đang giải quyết tranh chấp/phạt nguội).</li>
                                <li><strong>Cung cấp cho cơ quan chức năng:</strong> Chỉ thực hiện khi có yêu cầu hợp pháp bằng văn bản từ Cơ quan Nhà nước có thẩm quyền.</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </section>

            <!-- MỤC 6: BẢO HIỂM & GIẢI QUYẾT KHIẾU NẠI -->
            <section id="insurance-dispute" class="policy-card">
                <div class="policy-card-head">
                    <span class="policy-step">06</span>
                    <div>
                        <h2 class="h5 fw-bold mb-0">Chính sách Bảo hiểm &amp; Giải quyết Khiếu nại</h2>
                        <div class="small text-secondary">Đồng hành xử lý sự cố minh bạch, ưu tiên thương lượng trên cơ sở pháp luật</div>
                    </div>
                </div>

                <div class="row g-3 small mb-3">
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">Bảo hiểm đi kèm chuyến đi</h3>
                            <ul class="policy-list mb-0">
                                <li>100% xe tham gia hệ thống phải có <strong>Bảo hiểm bắt buộc TNDS của chủ xe cơ giới</strong> còn hiệu lực (theo Nghị định 67/2023/NĐ-CP).</li>
                                <li>Khách thuê có quyền tùy chọn gói <strong>Bảo hiểm vật chất chuyến đi</strong> (giới hạn mức khấu trừ tối đa 2.000.000đ/vụ đối với sự cố va chạm ngoài ý muốn, không áp dụng cho lỗi cố ý hoặc có nồng độ cồn).</li>
                            </ul>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="sub-box h-100">
                            <h3 class="h6 fw-bold mb-2" style="color: var(--eco-dark);">Quy trình tiếp nhận khiếu nại (3 bước)</h3>
                            <ul class="policy-list mb-0">
                                <li><strong>Bước 1 — Tiếp nhận (24/7):</strong> Gửi qua khung Chat hỗ trợ, Email <code>hotro@xanhdi.vn</code> hoặc Hotline <strong>1900 8868</strong>.</li>
                                <li><strong>Bước 2 — Xác minh (trong 48 giờ):</strong> Đối chiếu hợp đồng điện tử, ảnh giao nhận xe và phản hồi hai bên.</li>
                                <li><strong>Bước 3 — Giải quyết (tối đa 07 ngày làm việc):</strong> Thương lượng hoàn tiền/bồi thường. Nếu không đạt thỏa thuận, tranh chấp được giải quyết tại Tòa án nhân dân có thẩm quyền tại Việt Nam.</li>
                            </ul>
                        </div>
                    </div>
                </div>

                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 pt-3 border-top" style="border-color: var(--border-soft) !important;">
                    <div class="small text-secondary">
                        Bắt đầu trải nghiệm hành trình xanh minh bạch ngay hôm nay:
                    </div>
                    <div class="d-flex flex-wrap gap-2">
                        <a href="${ctx}/cars?fuel=ELECTRIC" class="btn btn-eco btn-sm">
                            <i class="ri-flashlight-fill me-1"></i>Xem xe điện giảm 15%
                        </a>
                        <a href="${ctx}/register" class="btn btn-eco-outline btn-sm">Đăng ký tài khoản</a>
                    </div>
                </div>
            </section>

        </div>
    </div>
</main>

<script>
    (function initPolicyPage() {
        // 1. Highlight mục lục bên trái khi cuộn trang
        const navLinks = document.querySelectorAll('#policyNav .policy-nav-link');
        const sections = document.querySelectorAll('.policy-card');

        navLinks.forEach(link => {
            link.addEventListener('click', () => {
                navLinks.forEach(l => l.classList.remove('active'));
                link.classList.add('active');
            });
        });

        window.addEventListener('scroll', () => {
            let currentId = '';
            sections.forEach(sec => {
                const top = sec.getBoundingClientRect().top;
                if (top <= 140) currentId = sec.id;
            });
            if (currentId) {
                navLinks.forEach(l => {
                    l.classList.toggle('active', l.getAttribute('href') === '#' + currentId);
                });
            }
        }, { passive: true });

        // 2. Tra cứu nhanh điều khoản ngay trên trang
        const searchInput = document.getElementById('policySearch');
        const searchCount = document.getElementById('searchCount');

        searchInput.addEventListener('input', () => {
            const kw = searchInput.value.trim().toLowerCase();
            let matched = 0;

            sections.forEach(sec => {
                const text = sec.textContent.toLowerCase();
                const isMatch = !kw || text.includes(kw);
                sec.classList.toggle('d-none', !isMatch);
                if (isMatch) matched++;
            });

            if (!kw) {
                searchCount.textContent = sections.length + ' mục chính sách';
            } else {
                searchCount.textContent = matched > 0
                    ? 'Tìm thấy ' + matched + ' mục phù hợp'
                    : 'Không tìm thấy điều khoản khớp từ khóa';
            }
        });
    })();
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />