package com.datvathuexe.controller;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "RolePortalServlet", urlPatterns = {"/driver/waiting-rides", "/owner/dashboard", "/logout"})
public class RolePortalServlet extends HttpServlet {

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
            DriverProfile profile = DriverStore.findById(currentUser.getId());
            List<RideBooking> allDriverRides = RideStore.findByDriverId(currentUser.getId());
            List<RideBooking> pendingRequests = new ArrayList<>();
            List<RideBooking> scheduledRides = new ArrayList<>();

            for (RideBooking r : allDriverRides) {
                if ("PENDING_DRIVER".equals(r.getStatus())) pendingRequests.add(r);
                else scheduledRides.add(r);
            }

            request.setAttribute("driverProfile", profile);
            request.setAttribute("pendingRequests", pendingRequests);
            request.setAttribute("myRides", scheduledRides);
            request.getRequestDispatcher("/WEB-INF/views/driver/waiting-rides.jsp").forward(request, response);
            return;
        }

        if ("/owner/dashboard".equals(path)) {
            if (currentUser == null || !"OWNER".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/register/owner");
                return;
            }
            List<RentalOrder> ownerOrders = RentalStore.findByOwnerId(currentUser.getId());
            if (ownerOrders.isEmpty()) {
                ownerOrders = RentalStore.getAllOrders();
            }
            request.setAttribute("ownerOrders", ownerOrders);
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

        if ("/driver/waiting-rides".equals(path)) {
            if (currentUser == null || !"DRIVER".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/login/driver");
                return;
            }
            if (!"APPROVED".equals(currentUser.getApprovalStatus())) {
                response.sendRedirect(ctx + "/driver/waiting-rides?pending=1");
                return;
            }

            String action = request.getParameter("action");
            String rideCode = request.getParameter("rideCode");

            if ("accept".equals(action)) {
                RideStore.driverAcceptRide(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?msg=accepted");
                return;
            } else if ("reject".equals(action)) {
                RideStore.driverRejectRide(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?msg=rejected");
                return;
            } else if ("start".equals(action)) {
                RideStore.driverStartTrip(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?msg=started");
                return;
            } else if ("complete".equals(action)) {
                RideStore.driverCompleteTrip(rideCode, currentUser.getId());
                response.sendRedirect(ctx + "/driver/waiting-rides?msg=completed");
                return;
            } else if ("driverCancel".equals(action)) {
                String reasonCode = request.getParameter("reasonCode");
                String cancelNote = request.getParameter("cancelNote");
                RideStore.driverCancelRide(rideCode, currentUser.getId(), reasonCode, cancelNote);
                response.sendRedirect(ctx + "/driver/waiting-rides?msg=cancelled");
                return;
            }
            response.sendRedirect(ctx + "/driver/waiting-rides");
            return;
        }

        if (currentUser == null || !"OWNER".equals(currentUser.getRole())) {
            response.sendRedirect(ctx + "/login/owner");
            return;
        }
        if (!"APPROVED".equals(currentUser.getApprovalStatus())) {
            response.sendRedirect(ctx + "/owner/dashboard?pending=1");
            return;
        }

        String action = request.getParameter("action");
        String orderCode = request.getParameter("orderCode");
        RentalOrder target = RentalStore.findByCode(orderCode);

        if (target != null) {
            if ("approve".equals(action)) {
                RentalStore.ownerApproveOrder(orderCode);
                NotificationStore.push(
                        target.getCustomerId(),
                        "Chủ xe đã duyệt đơn #" + orderCode,
                        "Đơn thuê " + target.getCarName() + " đã được chủ xe xác nhận lịch.",
                        "/customer/rentals"
                );
            } else if ("reject".equals(action)) {
                RentalStore.ownerRejectOrder(orderCode);
                NotificationStore.push(
                        target.getCustomerId(),
                        "Đơn #" + orderCode + " bị từ chối",
                        "Chủ xe chưa thể nhận lịch cho " + target.getCarName() + ". Bạn vui lòng chọn xe khác nhé.",
                        "/cars"
                );
            } else if ("ownerCancel".equals(action)) {
                String reasonCode = request.getParameter("reasonCode");
                String cancelNote = request.getParameter("cancelNote");
                RentalStore.ownerCancelOrder(orderCode, reasonCode, cancelNote);
                response.sendRedirect(ctx + "/owner/dashboard?cancelled=1");
                return;
            } else if ("confirmPickupPay".equals(action)) {
                RentalStore.payRemainingOnPickup(orderCode, "CASH_AT_PICKUP");
                NotificationStore.push(
                        target.getCustomerId(),
                        "Đã nhận xe & chốt thanh toán #" + orderCode,
                        "Chủ xe đã xác nhận thu đủ tiền và bàn giao xe " + target.getCarName() + ". Chúc bạn thượng lộ bình an!",
                        "/customer/rentals"
                );
            } else if ("completeTrip".equals(action)) {
                RentalStore.completeOrder(orderCode);
                NotificationStore.push(
                        target.getCustomerId(),
                        "Hoàn thành chuyến thuê #" + orderCode,
                        "Chuyến thuê xe " + target.getCarName() + " đã hoàn tất. Cảm ơn bạn đã đồng hành cùng XanhDi!",
                        "/customer/rentals"
                );
            }
        }

        response.sendRedirect(ctx + "/owner/dashboard?updated=1");
    }
}