package com.datvathuexe.controller;

import com.datvathuexe.dao.CarDAO;
import com.datvathuexe.dao.DriverDutyDAO;
import com.datvathuexe.dao.DriverStatsDAO;
import com.datvathuexe.dao.DriverVehiclePhotoDAO;
import com.datvathuexe.dao.OwnerAnalyticsDAO;
import com.datvathuexe.model.Car;
import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.ImageStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@WebServlet(name = "RolePortalServlet", urlPatterns = {"/driver/waiting-rides", "/owner/dashboard", "/logout"})
public class RolePortalServlet extends HttpServlet {

    private final CarDAO carDAO = new CarDAO();
    private final OwnerAnalyticsDAO analyticsDAO = new OwnerAnalyticsDAO();
    private final DriverDutyDAO driverDutyDAO = new DriverDutyDAO();
    private final DriverStatsDAO driverStatsDAO = new DriverStatsDAO();
    private final DriverVehiclePhotoDAO driverVehiclePhotoDAO = new DriverVehiclePhotoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        if ("/logout".equals(path)) {
            HttpSession s = request.getSession(false);
            if (s != null) s.invalidate();
            response.sendRedirect(ctx + "/home");
            return;
        }

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if ("/driver/waiting-rides".equals(path)) {
            if (currentUser == null || !"DRIVER".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/register/driver");
                return;
            }

            DriverDutyDAO.MarketState marketState = driverDutyDAO.getMarketState(currentUser.getId());
            DriverProfile driverProfile = DriverStore.findById(currentUser.getId());

            List<RideBooking> allDriverRides = RideStore.findByDriverId(currentUser.getId());
            List<RideBooking> waitingRides = new ArrayList<>();
            List<RideBooking> activeRides = new ArrayList<>();
            List<RideBooking> historyRides = new ArrayList<>();

            for (RideBooking r : allDriverRides) {
                if ("PENDING_DRIVER".equals(r.getStatus())) {
                    waitingRides.add(r);
                } else if ("IN_PROGRESS".equals(r.getStatus()) || "ACCEPTED".equals(r.getStatus())) {
                    activeRides.add(r);
                } else {
                    historyRides.add(r);
                }
            }

            List<RideBooking> myRides = new ArrayList<>();
            myRides.addAll(activeRides);
            myRides.addAll(historyRides);

            request.setAttribute("driverOnline", marketState.isOnline());
            request.setAttribute("driverUpdatedAt", marketState.getUpdatedAtText());
            request.setAttribute("driverProfile", driverProfile);
            request.setAttribute("driverStats", driverStatsDAO.getStatsByDriverId(currentUser.getId()));
            request.setAttribute("walletBalance", WalletStore.getAvailableBalance(currentUser.getId()));
            request.setAttribute("waitingRides", waitingRides);
            request.setAttribute("myRides", myRides);

            String[] photoSlots = driverVehiclePhotoDAO.getPhotoSlots(currentUser.getId());
            request.setAttribute("vehiclePhoto1", photoSlots[0]);
            request.setAttribute("vehiclePhoto2", photoSlots[1]);
            request.setAttribute("vehiclePhoto3", photoSlots[2]);

            request.getRequestDispatcher("/WEB-INF/views/driver/waiting-rides.jsp").forward(request, response);
            return;
        }

        if ("/owner/dashboard".equals(path)) {
            if (currentUser == null || !"OWNER".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/register/owner");
                return;
            }

            String tab = request.getParameter("tab");
            if (tab == null || (!"stats".equals(tab) && !"orders".equals(tab) && !"cars".equals(tab))) {
                tab = "overview";
            }

            String period = request.getParameter("period");
            if (period == null || (!"week".equals(period) && !"quarter".equals(period))) {
                period = "month";
            }

            // Chỉ lấy đúng đơn hàng thuộc về chủ xe hiện tại (không fallback toàn bộ sàn)
            List<RentalOrder> ownerOrders = RentalStore.findByOwnerId(currentUser.getId());
            List<Car> ownerCars = carDAO.findByOwnerId(currentUser.getId());

            request.setAttribute("activeTab", tab);
            request.setAttribute("activePeriod", period);
            request.setAttribute("ownerOrders", ownerOrders);
            request.setAttribute("ownerCars", ownerCars);

            if ("stats".equals(tab)) {
                request.setAttribute("accountingReport", analyticsDAO.getReport(currentUser.getId(), period));
            }

            request.getRequestDispatcher("/WEB-INF/views/owner/dashboard.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        // =====================================================
        // NHÁNH 1: KÊNH TÀI XẾ (/driver/waiting-rides)
        // =====================================================
        if ("/driver/waiting-rides".equals(path)) {
            if (currentUser == null || !"DRIVER".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/login");
                return;
            }

            String driverAction = request.getParameter("action");
            String rideCode = request.getParameter("rideCode");
            if (rideCode == null || rideCode.trim().isEmpty()) {
                rideCode = request.getParameter("bookingCode");
            }
            if (rideCode != null) {
                rideCode = rideCode.trim();
            }

            if ("toggleMarket".equals(driverAction)) {
                boolean turnOn = "1".equals(request.getParameter("online"));
                driverDutyDAO.setMarketOnline(currentUser.getId(), turnOn);
                response.sendRedirect(ctx + "/driver/waiting-rides?market=" + (turnOn ? "on" : "off"));
                return;
            }

            if ("saveVehiclePhotos".equals(driverAction)) {
                String p1 = request.getParameter("photo1");
                String p2 = request.getParameter("photo2");
                String p3 = request.getParameter("photo3");
                driverVehiclePhotoDAO.savePhotoSlots(currentUser.getId(), p1, p2, p3);
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=vehicle&photoSaved=1");
                return;
            }

            if ("acceptRide".equals(driverAction)) {
                boolean ok = RideStore.driverAcceptRide(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=myRides&" + (ok ? "accepted=1" : "actionError=1"));
                return;
            }

            if ("rejectRide".equals(driverAction)) {
                boolean ok = RideStore.driverRejectRide(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=myRides&" + (ok ? "rejected=1" : "actionError=1"));
                return;
            }

            if ("startTrip".equals(driverAction)) {
                boolean ok = RideStore.driverStartTrip(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=myRides&" + (ok ? "started=1" : "actionError=1"));
                return;
            }

            if ("completeRide".equals(driverAction)) {
                boolean ok = RideStore.driverCompleteTrip(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=myRides&" + (ok ? "completed=1" : "actionError=1"));
                return;
            }

            if ("cancelRide".equals(driverAction)) {
                String reasonCode = request.getParameter("reasonCode");
                String customNote = request.getParameter("customNote");
                boolean ok = RideStore.driverCancelRide(rideCode, currentUser.getId(), reasonCode, customNote);
                response.sendRedirect(ctx + "/driver/waiting-rides?tab=myRides&" + (ok ? "cancelled=1" : "actionError=1"));
                return;
            }

            response.sendRedirect(ctx + "/driver/waiting-rides");
            return;
        }

        // =====================================================
        // NHÁNH 2: KÊNH CHỦ XE (/owner/dashboard)
        // =====================================================
        if (currentUser == null || !"OWNER".equals(currentUser.getRole())) {
            response.sendRedirect(ctx + "/login/owner");
            return;
        }

        if (!"APPROVED".equals(currentUser.getApprovalStatus())) {
            response.sendRedirect(ctx + "/owner/dashboard?pending=1");
            return;
        }

        String action = request.getParameter("action");

        if ("toggleCarStatus".equals(action)) {
            try {
                int carId = Integer.parseInt(request.getParameter("carId"));
                boolean putOnline = "1".equals(request.getParameter("putOnline"));
                boolean ok = carDAO.updateCarListingStatus(carId, currentUser.getId(), putOnline);
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&" + (ok ? "carStatusUpdated=1" : "carError=db"));
            } catch (Exception e) {
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
            }
            return;
        }

        if ("updateCarImage".equals(action)) {
            try {
                int carId = Integer.parseInt(request.getParameter("carId"));
                String imageUrl = request.getParameter("imageUrl");
                if (imageUrl == null || imageUrl.trim().isEmpty()) {
                    response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
                    return;
                }
                boolean ok = carDAO.updateCarImage(carId, currentUser.getId(), imageUrl.trim());
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&" + (ok ? "carUpdated=1" : "carError=db"));
            } catch (Exception e) {
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
            }
            return;
        }

        if ("addCar".equals(action)) {
            String name = request.getParameter("name");
            String licensePlate = request.getParameter("licensePlate");
            String fuelType = request.getParameter("fuelType");
            String transmission = request.getParameter("transmission");
            String provinceName = request.getParameter("provinceName");
            String districtName = request.getParameter("districtName");
            String description = request.getParameter("description");
            String imageUrl = request.getParameter("imageUrl");

            int seats = 5;
            int batteryPercent = 95;
            long pricePerDay = 0L;
            try { seats = Integer.parseInt(request.getParameter("seats")); } catch (Exception ignored) {}
            try { batteryPercent = Integer.parseInt(request.getParameter("batteryOrFuelPercent")); } catch (Exception ignored) {}
            try {
                String rawPrice = request.getParameter("pricePerDay");
                if (rawPrice != null) {
                    pricePerDay = Long.parseLong(rawPrice.replaceAll("[^0-9]", ""));
                }
            } catch (Exception ignored) {}

            if (name == null || name.trim().isEmpty()
                    || licensePlate == null || licensePlate.trim().isEmpty()
                    || pricePerDay <= 0) {
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
                return;
            }

            String normalizedPlate = licensePlate.trim().toUpperCase();
            if (carDAO.isLicensePlateExists(normalizedPlate)) {
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=duplicate");
                return;
            }

            String resolvedProvince = (provinceName != null && !provinceName.trim().isEmpty())
                    ? provinceName.trim() : "TP. Huế";
            int resolvedProvinceId = resolveProvinceId(resolvedProvince);

            Car newCar = new Car();
            newCar.setOwnerId(currentUser.getId());
            newCar.setOwnerName(currentUser.getFullName());
            newCar.setOwnerPhone(currentUser.getPhone());
            newCar.setName(name.trim());
            newCar.setLicensePlate(normalizedPlate);
            newCar.setFuelType((fuelType != null && !fuelType.trim().isEmpty()) ? fuelType.trim() : "ELECTRIC");
            newCar.setTransmission((transmission != null && !transmission.trim().isEmpty()) ? transmission.trim() : "Số tự động");
            newCar.setSeats(Math.max(2, Math.min(16, seats)));
            newCar.setProvinceId(resolvedProvinceId);
            newCar.setProvinceName(resolvedProvince);
            newCar.setDistrictName(districtName != null ? districtName.trim() : "");
            newCar.setPricePerDay(pricePerDay);
            newCar.setAvgRating(5.0);
            newCar.setTripCount(0);
            newCar.setBatteryOrFuelPercent(Math.min(100, Math.max(10, batteryPercent)));
            newCar.setDescription(description != null ? description.trim() : "");
            String resolvedImg = (imageUrl != null && !imageUrl.trim().isEmpty())
                    ? imageUrl.trim()
                    : "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80";
            newCar.setImageUrl(resolvedImg);
            newCar.setThumbnail(resolvedImg);
            newCar.setStatus("AVAILABLE");
            newCar.setActive(1);

            int newCarId = carDAO.insertOwnerCarReturnId(newCar);
            if (newCarId > 0) {
                for (int slot = 1; slot <= 3; slot++) {
                    try {
                        String rawImgId = request.getParameter("photo" + slot + "Id");
                        if (rawImgId != null && !rawImgId.trim().isEmpty()) {
                            long imgId = Long.parseLong(rawImgId.trim());
                            if (imgId > 0) {
                                ImageStore.bindTarget(imgId, currentUser.getId(), "OWNER_CAR_" + slot, newCarId);
                            }
                        }
                    } catch (Exception ignored) {}
                }
            }
            response.sendRedirect(ctx + "/owner/dashboard?tab=cars&" + (newCarId > 0 ? "carAdded=1" : "carError=db"));
            return;
        }

        if ("updateCar".equals(action)) {
            try {
                int carId = Integer.parseInt(request.getParameter("carId"));
                String name = request.getParameter("name");
                String fuelType = request.getParameter("fuelType");
                String transmission = request.getParameter("transmission");
                String provinceName = request.getParameter("provinceName");
                String districtName = request.getParameter("districtName");
                String description = request.getParameter("description");
                String imageUrl = request.getParameter("imageUrl");

                int seats = 5;
                int batteryPercent = 95;
                long pricePerDay = 0L;
                try { seats = Integer.parseInt(request.getParameter("seats")); } catch (Exception ignored) {}
                try { batteryPercent = Integer.parseInt(request.getParameter("batteryOrFuelPercent")); } catch (Exception ignored) {}
                try {
                    String rawPrice = request.getParameter("pricePerDay");
                    if (rawPrice != null) {
                        pricePerDay = Long.parseLong(rawPrice.replaceAll("[^0-9]", ""));
                    }
                } catch (Exception ignored) {}

                if (carId <= 0 || name == null || name.trim().isEmpty() || pricePerDay <= 0) {
                    response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
                    return;
                }

                String resolvedProvince = (provinceName != null && !provinceName.trim().isEmpty())
                        ? provinceName.trim() : "TP. Huế";

                Car editCar = new Car();
                editCar.setId(carId);
                editCar.setName(name.trim());
                editCar.setFuelType((fuelType != null && !fuelType.trim().isEmpty()) ? fuelType.trim() : "ELECTRIC");
                editCar.setTransmission((transmission != null && !transmission.trim().isEmpty()) ? transmission.trim() : "Số tự động");
                editCar.setSeats(Math.max(2, Math.min(16, seats)));
                editCar.setProvinceId(resolveProvinceId(resolvedProvince));
                editCar.setProvinceName(resolvedProvince);
                editCar.setDistrictName(districtName != null ? districtName.trim() : "");
                editCar.setPricePerDay(pricePerDay);
                editCar.setBatteryOrFuelPercent(Math.min(100, Math.max(10, batteryPercent)));
                editCar.setDescription(description != null ? description.trim() : "");
                if (imageUrl != null && !imageUrl.trim().isEmpty()) {
                    editCar.setImageUrl(imageUrl.trim());
                }

                boolean updated = carDAO.updateOwnerCar(editCar, currentUser.getId());
                if (updated) {
                    if ("1".equals(request.getParameter("clearPhoto2"))) {
                        ImageStore.deleteByTarget(currentUser.getId(), "OWNER_CAR_2", carId);
                    }
                    if ("1".equals(request.getParameter("clearPhoto3"))) {
                        ImageStore.deleteByTarget(currentUser.getId(), "OWNER_CAR_3", carId);
                    }
                }
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&" + (updated ? "carUpdated=1" : "carError=db"));
            } catch (Exception e) {
                response.sendRedirect(ctx + "/owner/dashboard?tab=cars&carError=invalid");
            }
            return;
        }

        String orderCode = request.getParameter("orderCode");
        String trimmedOrderCode = (orderCode != null) ? orderCode.trim() : "";
        RentalOrder target = trimmedOrderCode.isEmpty() ? null : RentalStore.findByCode(trimmedOrderCode);

        boolean actionSucceeded = false;
        // Xác thực chủ sở hữu đơn hàng (chống IDOR) và chỉ đẩy thông báo khi DB cập nhật thành công
        if (target != null && target.getOwnerId() == currentUser.getId()) {
            if ("approve".equals(action)) {
                actionSucceeded = RentalStore.ownerApproveOrder(trimmedOrderCode);
                if (actionSucceeded) {
                    NotificationStore.push(
                            target.getCustomerId(),
                            "Chủ xe đã duyệt đơn #" + trimmedOrderCode,
                            "Đơn thuê " + target.getCarName() + " đã được chủ xe xác nhận lịch.",
                            "/customer/rentals"
                    );
                }
            } else if ("reject".equals(action)) {
                actionSucceeded = RentalStore.ownerRejectOrder(trimmedOrderCode);
                if (actionSucceeded) {
                    NotificationStore.push(
                            target.getCustomerId(),
                            "Đơn #" + trimmedOrderCode + " bị từ chối",
                            "Chủ xe chưa thể nhận lịch cho " + target.getCarName() + ". Bạn vui lòng chọn xe khác nhé.",
                            "/cars"
                    );
                }
            } else if ("confirmPickupPay".equals(action)) {
                actionSucceeded = RentalStore.payRemainingOnPickup(trimmedOrderCode, "CASH_AT_PICKUP");
                if (actionSucceeded) {
                    NotificationStore.push(
                            target.getCustomerId(),
                            "Đã nhận xe & chốt thanh toán #" + trimmedOrderCode,
                            "Chủ xe đã xác nhận thu đủ tiền và bàn giao xe " + target.getCarName() + ". Chúc bạn thượng lộ bình an!",
                            "/customer/rentals"
                    );
                }
            } else if ("completeTrip".equals(action)) {
                actionSucceeded = RentalStore.completeOrder(trimmedOrderCode);
                if (actionSucceeded) {
                    NotificationStore.push(
                            target.getCustomerId(),
                            "Hoàn thành chuyến thuê #" + trimmedOrderCode,
                            "Chuyến thuê xe " + target.getCarName() + " đã hoàn tất. Cảm ơn bạn đã đồng hành cùng XanhDi!",
                            "/customer/rentals"
                    );
                }
            }
        }

        String returnTab = request.getParameter("returnTab");
        String tabQuery = ("orders".equals(returnTab)) ? "tab=orders&" : "";
        response.sendRedirect(ctx + "/owner/dashboard?" + tabQuery + (actionSucceeded ? "updated=1" : "actionError=1"));
    }

    private int resolveProvinceId(String provinceName) {
        if (provinceName == null) return 1;
        Map<Integer, String> provinces = CarStore.getProvinces();
        for (Map.Entry<Integer, String> entry : provinces.entrySet()) {
            if (entry.getValue() != null && entry.getValue().trim().equalsIgnoreCase(provinceName.trim())) {
                return entry.getKey();
            }
        }
        return 1;
    }
}