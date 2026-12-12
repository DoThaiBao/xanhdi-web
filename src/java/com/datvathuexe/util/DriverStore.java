package com.datvathuexe.util;

import com.datvathuexe.dao.DriverProfileDAO;
import com.datvathuexe.model.DriverProfile;
import java.util.List;

public class DriverStore {

    private static final DriverProfileDAO DRIVER_DAO = new DriverProfileDAO();

    public static List<DriverProfile> getAll() {
        return DRIVER_DAO.findAll();
    }

    public static DriverProfile findById(int driverId) {
        return DRIVER_DAO.findById(driverId);
    }

    public static boolean insertProfile(DriverProfile profile) {
        return DRIVER_DAO.insertProfile(profile);
    }

    public static void adjustDiligence(int driverId, int delta) {
        DRIVER_DAO.adjustDiligence(driverId, delta);
    }

    public static void recordCompletedTrip(int driverId) {
        DRIVER_DAO.recordCompletedTrip(driverId);
    }

    public static void addRating(int driverId, int stars) {
        DRIVER_DAO.addRating(driverId, stars);
    }
}